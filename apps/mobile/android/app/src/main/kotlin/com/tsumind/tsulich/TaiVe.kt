package com.tsumind.tsulich

import java.io.ByteArrayOutputStream
import java.io.IOException
import java.net.URL
import javax.net.ssl.HttpsURLConnection

/** Lượt tải bị người dùng huỷ. */
class DaHuyException : IOException("đã huỷ")

/** Máy không đủ chỗ cho gói cập nhật. */
class HetBoNhoException : IOException("không đủ dung lượng")

/** Tệp tải về không khớp mô tả gói đã ký. */
class SaiGoiException : IOException("tệp tải về không khớp mô tả gói")

/**
 * Đọc bản kê phiên bản (`network-egress.json`, `docs/ARCHITECTURE.md` mục 12).
 * Ở biến thể `play` đây là đường mạng duy nhất; biến thể `tructiep` có thêm
 * `TaiGoi` để tải gói cập nhật. Chỉ `GET`, không gửi gì của người dùng.
 *
 * Tải ở Kotlin chứ không ở Rust để dùng kho chứng chỉ, proxy và VPN của hệ, và
 * để APK không phải mang thêm một bộ TLS. Lớp này KHÔNG quyết định gì về độ tin
 * cậy: chữ ký do lõi Rust kiểm trên đúng các byte trả về ở đây.
 */
object TaiVe {
    // TMNC-EXCEPTION: đường dẫn `/.well-known/tsudev/` giữ tên cũ theo XD-0062.
    const val BAN_KE = "https://tsumind.com/.well-known/tsudev/versions.json"

    private val MAY_CHU_BAN_KE = setOf("tsumind.com")

    private const val HAN_BAN_KE_MS = 5_000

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
            noi.setRequestProperty("X-Tsu-App", "tsulich/$phienBan/${PhanPhoi.KENH_BAN_KE}/android")
            noi.useCaches = false
            if (noi.responseCode != 200) throw IOException("mã ${noi.responseCode}")
            return docHet(noi, toiDa) {
                if (System.nanoTime() - han > 0) throw IOException("quá hạn")
            }
        } finally {
            noi.disconnect()
        }
    }

    internal fun mo(diaChi: String, mayChu: Set<String>, han: Int, phienBan: String): HttpsURLConnection {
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

    internal fun docHet(noi: HttpsURLConnection, toiDa: Int, kiem: () -> Unit): ByteArray {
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
