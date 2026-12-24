package com.tsumind.tsulich

import java.io.File
import java.io.IOException
import java.net.URL
import java.security.MessageDigest
import javax.net.ssl.HttpsURLConnection

/**
 * Tải mô tả gói và gói cập nhật. Chỉ có ở biến thể `tructiep`: Google Play cấm
 * app tự cập nhật ngoài cơ chế của Play.
 *
 * Như [TaiVe], lớp này không quyết định gì về độ tin cậy.
 */
object TaiGoi {
    private val MAY_CHU_GOI = setOf(
        "github.com",
        "release-assets.githubusercontent.com",
        "objects.githubusercontent.com",
    )
    private val MA_CHUYEN_HUONG = setOf(301, 302, 303, 307, 308)

    private const val HAN_GOI_MS = 20_000
    private const val TOI_DA_CHUYEN_HUONG = 3

    /** Tải một tệp nhỏ của bản phát hành (mô tả gói, chữ ký). */
    fun tepNho(diaChi: String, phienBan: String, toiDa: Int, kiemHuy: () -> Unit): ByteArray {
        val noi = theoChuyenHuong(diaChi, phienBan)
        try {
            return TaiVe.docHet(noi, toiDa, kiemHuy)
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
            val noi = TaiVe.mo(hienTai, MAY_CHU_GOI, HAN_GOI_MS, phienBan)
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
}
