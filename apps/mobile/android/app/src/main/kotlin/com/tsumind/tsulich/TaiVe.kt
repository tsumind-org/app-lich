package com.tsumind.tsulich

import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import java.net.URL
import java.security.MessageDigest
import javax.net.ssl.HttpsURLConnection

/** Lượt tải bị người dùng huỷ. */
class DaHuyException : IOException("đã huỷ")

/** Máy không đủ chỗ cho gói cập nhật. */
class HetBoNhoException : IOException("không đủ dung lượng")

/** Tệp tải về không khớp mô tả gói đã ký. */
class SaiGoiException : IOException("tệp tải về không khớp mô tả gói")

/**
 * Đường mạng DUY NHẤT của app (`network-egress.json`, `docs/ARCHITECTURE.md`
 * mục 12): đọc bản kê phiên bản và tải gói cập nhật. Chỉ `GET`, không gửi gì
 * của người dùng.
 *
 * Tải ở Kotlin chứ không ở Rust để dùng kho chứng chỉ, proxy và VPN của hệ, và
 * để APK không phải mang thêm một bộ TLS. Lớp này KHÔNG quyết định gì về độ tin
 * cậy: chữ ký do lõi Rust kiểm trên đúng các byte trả về ở đây.
 */
object TaiVe {
    // TMNC-EXCEPTION: đường dẫn `/.well-known/tsudev/` giữ tên cũ theo XD-0062.
    const val BAN_KE = "https://tsumind.com/.well-known/tsudev/versions.json"

    private val MAY_CHU_BAN_KE = setOf("tsumind.com")
    private val MAY_CHU_GOI = setOf(
        "github.com",
        "release-assets.githubusercontent.com",
        "objects.githubusercontent.com",
    )
    private val MA_CHUYEN_HUONG = setOf(301, 302, 303, 307, 308)

    private const val HAN_BAN_KE_MS = 5_000
    private const val HAN_GOI_MS = 20_000
    private const val TOI_DA_CHUYEN_HUONG = 3

    /** Hạn chót chung cho cả bản kê lẫn chữ ký của một lượt kiểm. */
    fun hanBanKe(): Long = System.nanoTime() + HAN_BAN_KE_MS * 1_000_000L

    /**
     * Tải một tệp của bản kê, không theo chuyển hướng. Quá [han] là dừng; một
     * lần đọc đang chờ chỉ kéo thêm được tối đa phần thời gian còn lại lúc mở.
     */
    fun banKe(diaChi: String, phienBan: String, toiDa: Int, han: Long): ByteArray {
        val conLai = ((han - System.nanoTime()) / 1_000_000L).toInt()
        if (conLai <= 0) throw IOException("quá hạn")
        val noi = mo(diaChi, MAY_CHU_BAN_KE, conLai, phienBan)
        try {
            noi.setRequestProperty("X-Tsu-App", "tsulich/$phienBan/github/android")
            noi.useCaches = false
            if (noi.responseCode != 200) throw IOException("mã ${noi.responseCode}")
            return docHet(noi, toiDa) {
                if (System.nanoTime() - han > 0) throw IOException("quá hạn")
            }
        } finally {
            noi.disconnect()
        }
    }

    /** Tải một tệp nhỏ của bản phát hành (mô tả gói, chữ ký). */
    fun tepNho(diaChi: String, phienBan: String, toiDa: Int, kiemHuy: () -> Unit): ByteArray {
        val noi = theoChuyenHuong(diaChi, phienBan)
        try {
            return docHet(noi, toiDa, kiemHuy)
        } finally {
            noi.disconnect()
        }
    }

    /**
     * Tải gói vào [dich], dừng ngay khi vượt [kichThuoc], rồi so kích thước và
     * SHA-256. Lỗi hay huỷ ở bất kỳ đâu ⇒ xoá tệp.
     */
    fun goi(
        diaChi: String,
        phienBan: String,
        dich: File,
        kichThuoc: Long,
        sha256: String,
        kiemHuy: () -> Unit,
        tienTrinh: (Long) -> Unit,
    ) {
        var xong = false
        try {
            val noi = theoChuyenHuong(diaChi, phienBan)
            try {
                noi.inputStream.use { vao ->
                    chepCoKiem(vao, dich, kichThuoc, sha256, kiemHuy, tienTrinh)
                }
                xong = true
            } finally {
                noi.disconnect()
            }
        } finally {
            if (!xong) dich.delete()
        }
    }

    /** Tách khỏi phần mạng để test được trên JVM. */
    internal fun chepCoKiem(
        vao: java.io.InputStream,
        dich: File,
        kichThuoc: Long,
        sha256: String,
        kiemHuy: () -> Unit,
        tienTrinh: (Long) -> Unit,
    ) {
        val bam = MessageDigest.getInstance("SHA-256")
        var daNhan = 0L
        dich.outputStream().use { ra ->
            val dem = ByteArray(64 * 1024)
            while (true) {
                kiemHuy()
                val n = vao.read(dem)
                if (n < 0) break
                daNhan += n
                if (daNhan > kichThuoc) throw SaiGoiException()
                bam.update(dem, 0, n)
                try {
                    ra.write(dem, 0, n)
                } catch (_: IOException) {
                    throw HetBoNhoException()
                }
                tienTrinh(daNhan)
            }
        }
        if (daNhan != kichThuoc || LuatCapNhat.hex(bam.digest()) != sha256) throw SaiGoiException()
    }

    /** Tự theo chuyển hướng để kiểm máy chủ ở TỪNG chặng. */
    private fun theoChuyenHuong(diaChi: String, phienBan: String): HttpsURLConnection {
        var hienTai = diaChi
        repeat(TOI_DA_CHUYEN_HUONG + 1) {
            val noi = mo(hienTai, MAY_CHU_GOI, HAN_GOI_MS, phienBan)
            val ma = try {
                noi.responseCode
            } catch (loi: IOException) {
                noi.disconnect()
                throw loi
            }
            if (ma == 200) return noi
            val tiep = noi.getHeaderField("Location")
            noi.disconnect()
            if (ma !in MA_CHUYEN_HUONG || tiep == null) throw IOException("mã $ma")
            hienTai = URL(URL(hienTai), tiep).toString()
        }
        throw IOException("chuyển hướng quá nhiều lần")
    }

    private fun mo(diaChi: String, mayChu: Set<String>, han: Int, phienBan: String): HttpsURLConnection {
        if (!LuatCapNhat.duocTai(diaChi, mayChu)) throw IOException("địa chỉ ngoài danh sách")
        val noi = URL(diaChi).openConnection() as HttpsURLConnection
        noi.instanceFollowRedirects = false
        noi.connectTimeout = han
        noi.readTimeout = han
        // Mặc định của Android ghi cả đời máy và bản Android vào User-Agent.
        noi.setRequestProperty("User-Agent", "tsulich/$phienBan")
        // Không cho hệ tự nén: số byte và SHA-256 phải tính trên đúng tệp gốc.
        noi.setRequestProperty("Accept-Encoding", "identity")
        return noi
    }

    private fun docHet(noi: HttpsURLConnection, toiDa: Int, kiem: () -> Unit): ByteArray {
        val ra = ByteArrayOutputStream()
        noi.inputStream.use { vao ->
            val dem = ByteArray(16 * 1024)
            while (true) {
                kiem()
                val n = vao.read(dem)
                if (n < 0) return ra.toByteArray()
                if (ra.size() + n > toiDa) throw IOException("tệp quá lớn")
                ra.write(dem, 0, n)
            }
        }
    }
}
