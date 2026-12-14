package com.tsumind.tsulich

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.io.IOException
import java.security.GeneralSecurityException
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Kho mã hoá cho dữ liệu **D2** của người dùng (sổ tay ghi chú, lời nhắc tự đặt).
 *
 * `docs/ARCHITECTURE.md` mục 6 bắt buộc: ghi chú người dùng tự tạo `MUST` được
 * mã hoá khi lưu bằng **kho khoá của hệ điều hành**, không để ở
 * `SharedPreferences` thường.
 *
 * ## Vì sao tự bọc Keystore, không dùng `androidx.security:security-crypto`
 *
 * `EncryptedSharedPreferences` của gói đó cũng đạt yêu cầu, nhưng nó kéo theo
 * Tink - một phụ thuộc lớn so với ngân sách APK 25 MB mỗi ABI
 * (`LANGUAGE_SELECTION.md` mục 5.1) - và chính Google đã ngừng phát triển nó.
 * Phần việc cần ở đây nhỏ và đứng yên: một khoá AES-256, một tệp. Tự bọc thì
 * không thêm phụ thuộc nào phải ghim phiên bản và rà bản quyền, mà vẫn đúng
 * yêu cầu "khoá nằm trong kho khoá của hệ".
 *
 * ## Khuôn tệp
 *
 * `[1 byte phiên bản][12 byte IV][bản mã, đã gồm thẻ xác thực 16 byte]`
 *
 * IV do chính `Cipher` sinh: `setRandomizedEncryptionRequired(true)` là mặc
 * định của Keystore và nó **cấm** truyền IV vào lúc mã hoá, nên không có chỗ
 * nào trong tệp này tự chế số ngẫu nhiên.
 *
 * ## Những điều cố ý KHÔNG làm
 *
 * - **Không** `setUserAuthenticationRequired`: lời nhắc phải nổ được khi màn
 *   hình đang khoá, mà receiver lúc đó cần đọc được tiêu đề lời nhắc.
 * - **Không** sao lưu: `res/xml/data_extraction_rules.xml` đã loại trừ toàn bộ
 *   (ADR-0008 mục 2.2). Khoá Keystore vốn không rời thiết bị, nên hai điều này
 *   nhất quán chứ không phải một lỗ hổng: dữ liệu không đi đâu cả.
 */
object KhoAnToan {

    /** Tên khoá trong `AndroidKeyStore`. Đổi tên là người dùng mất sạch dữ liệu. */
    const val ALIAS = "tsulich_so_tay_v1"

    /** Tệp sổ tay ghi chú. */
    const val TEP_SO_TAY = "so_tay.bin"

    /**
     * Tệp danh sách mốc nhắc.
     *
     * Trước P11 danh sách này nằm ở `SharedPreferences` thường, và khi đó đúng
     * là đủ: mốc nhắc chỉ có mùng 1, rằm và ngày lễ - thứ lõi lịch tính ra,
     * công khai hết. Từ khi ghi chú người dùng thành một nguồn mốc thì mỗi mốc
     * mang `tieuDe` và `noiDung` do người dùng gõ, tức **D2**, nên nó `MUST`
     * đi qua đúng lớp mã hoá này. Bỏ sót chỗ đó là mã hoá sổ tay rất cẩn thận
     * rồi chép nguyên văn sang một kho không khoá ngay bên cạnh.
     */
    const val TEP_MOC_NHAC = "moc_nhac.bin"

    /** Byte đầu tệp: để sau này đổi thuật toán mà vẫn đọc được tệp cũ. */
    private const val PHIEN_BAN: Byte = 1

    /** Độ dài IV của GCM, tính bằng byte. 12 là cỡ khuyến nghị của NIST. */
    private const val IV_BYTE = 12

    /** Độ dài thẻ xác thực GCM, tính bằng **bit**. */
    private const val THE_BIT = 128

    private const val KHO_KHOA = "AndroidKeyStore"
    private const val PHEP = "AES/GCM/NoPadding"

    /**
     * Đọc nội dung đã lưu, hoặc `null` khi chưa có gì.
     *
     * Ném [KhoHongException] khi có tệp nhưng không giải mã được. Ca này
     * `MUST NOT` bị nuốt im lặng: nó nghĩa là khoá trong Keystore đã mất (gỡ
     * app rồi cài lại, khôi phục dữ liệu từ máy khác, hoặc người dùng bỏ khoá
     * màn hình trên vài dòng máy), nên dữ liệu cũ đã không cứu được - và người
     * dùng xứng đáng được biết, thay vì thấy sổ tay trống trơn rồi tưởng app
     * ăn mất ghi chú.
     */
    fun doc(context: Context, ten: String): String? {
        val tep = tep(context, ten)
        if (!tep.exists()) {
            return null
        }

        val tho = try {
            tep.readBytes()
        } catch (loi: IOException) {
            throw KhoHongException("Không đọc được tệp sổ tay", loi)
        }

        // Tệp ngắn hơn phần đầu bắt buộc thì chắc chắn hỏng; cứ thử giải mã sẽ
        // ném một ngoại lệ khó hiểu hơn nhiều.
        if (tho.size <= 1 + IV_BYTE) {
            throw KhoHongException("Tệp sổ tay ngắn bất thường (${tho.size} byte)")
        }
        if (tho[0] != PHIEN_BAN) {
            throw KhoHongException(
                "Tệp sổ tay mang phiên bản ${tho[0]}, bản này chỉ đọc được $PHIEN_BAN",
            )
        }

        return try {
            val cipher = Cipher.getInstance(PHEP)
            cipher.init(
                Cipher.DECRYPT_MODE,
                khoa(),
                GCMParameterSpec(THE_BIT, tho, 1, IV_BYTE),
            )
            String(cipher.doFinal(tho, 1 + IV_BYTE, tho.size - 1 - IV_BYTE), Charsets.UTF_8)
        } catch (loi: GeneralSecurityException) {
            throw KhoHongException("Không giải mã được tệp sổ tay", loi)
        }
    }

    /**
     * Ghi đè toàn bộ nội dung.
     *
     * Ghi ra tệp tạm rồi đổi tên: cắt nguồn giữa chừng thì tệp cũ còn nguyên,
     * thay vì để lại một tệp nửa vời mà lần đọc sau coi là hỏng.
     */
    fun ghi(context: Context, ten: String, noiDung: String) {
        val cipher = try {
            Cipher.getInstance(PHEP).apply { init(Cipher.ENCRYPT_MODE, khoa()) }
        } catch (loi: GeneralSecurityException) {
            throw KhoHongException("Không mã hoá được sổ tay", loi)
        }

        val iv = cipher.iv
        if (iv.size != IV_BYTE) {
            throw KhoHongException(
                "Keystore trả IV dài ${iv.size} byte, khuôn tệp cần $IV_BYTE",
            )
        }

        val than = try {
            cipher.doFinal(noiDung.toByteArray(Charsets.UTF_8))
        } catch (loi: GeneralSecurityException) {
            throw KhoHongException("Không mã hoá được sổ tay", loi)
        }

        val tam = File(context.filesDir, "$ten.tam")
        try {
            tam.outputStream().use { ra ->
                ra.write(byteArrayOf(PHIEN_BAN))
                ra.write(iv)
                ra.write(than)
                ra.fd.sync()
            }
            if (!tam.renameTo(tep(context, ten))) {
                throw KhoHongException("Không đổi tên được tệp tạm của sổ tay")
            }
        } catch (loi: IOException) {
            tam.delete()
            throw KhoHongException("Không ghi được tệp sổ tay", loi)
        }
    }

    /** Xoá sạch: dùng khi người dùng chọn bắt đầu lại sau khi kho hỏng. */
    fun xoa(context: Context, ten: String) {
        tep(context, ten).delete()
        File(context.filesDir, "$ten.tam").delete()
    }

    private fun tep(context: Context, ten: String): File = File(context.filesDir, ten)

    /**
     * Khoá AES-256 trong `AndroidKeyStore`; tạo ở lần gọi đầu tiên.
     *
     * Khoá **không bao giờ** rời kho: `Cipher` làm việc với một tham chiếu, mã
     * Kotlin ở đây không nhìn thấy một byte nào của nó.
     */
    private fun khoa(): SecretKey {
        val kho = KeyStore.getInstance(KHO_KHOA).apply { load(null) }
        (kho.getEntry(ALIAS, null) as? KeyStore.SecretKeyEntry)?.let { return it.secretKey }

        val sinh = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KHO_KHOA)
        sinh.init(
            KeyGenParameterSpec.Builder(
                ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return sinh.generateKey()
    }
}

/** Kho không đọc hay ghi được. Thông báo đủ rõ để hiện thẳng cho người dùng. */
class KhoHongException(message: String, cause: Throwable? = null) :
    GeneralSecurityException(message, cause)
