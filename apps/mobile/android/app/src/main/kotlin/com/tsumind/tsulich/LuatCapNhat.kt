package com.tsumind.tsulich

import java.net.URI
import java.security.MessageDigest

/**
 * Luật thuần của cổng phiên bản và luồng cài, tách riêng để test trên JVM.
 *
 * Không lớp `android.*` nào ở đây. Phần chạm hệ điều hành nằm ở [TaiVe],
 * [BoCaiDat], [MoLai], [ChungThu].
 */
object LuatCapNhat {
    /** Phiên đã `commit` mà không có kết quả sau chừng này ⇒ coi như kẹt. */
    const val HAN_PHIEN_KET_MS = 60_000L

    /** Sau khi cài xong, app chỉ còn được tự mở lại trong khoảng này. */
    const val HAN_MO_LAI_MS = 5 * 60_000L

    /** Biến thể APK cho tiến trình đang chạy; tên khớp `Arch` của lõi Rust. */
    fun kienTruc(abi: List<String>, tienTrinh64Bit: Boolean): String =
        if (tienTrinh64Bit && abi.firstOrNull() == "arm64-v8a") "arm64" else "universal"

    /**
     * Địa chỉ có được phép tải không: `https`, cổng mặc định, không kèm thông
     * tin đăng nhập, và đúng một trong các [mayChu] (so nguyên tên, không so
     * hậu tố).
     */
    fun duocTai(diaChi: String, mayChu: Set<String>): Boolean {
        val ten = mayChuHttps(diaChi) ?: return false
        return ten in mayChu
    }

    /** Liên kết app được mở ra trình duyệt: chỉ trang của hệ TsuMIND. */
    fun duocMo(diaChi: String): Boolean {
        val ten = mayChuHttps(diaChi) ?: return false
        return ten == "tsumind.com" || ten.endsWith(".tsumind.com")
    }

    private fun mayChuHttps(diaChi: String): String? {
        val uri = runCatching { URI(diaChi) }.getOrNull() ?: return null
        val sach = uri.scheme == "https" && uri.port == -1 && uri.rawUserInfo == null
        return if (sach) uri.host?.lowercase() else null
    }

    fun sha256Hex(byte: ByteArray): String = hex(MessageDigest.getInstance("SHA-256").digest(byte))

    fun hex(byte: ByteArray): String = byte.joinToString("") { "%02x".format(it) }

    /**
     * Mọi chứng thư ký đều đúng [vanTay] đã ghim.
     *
     * Đóng an toàn: không đọc được chứng thư nào cũng là "không chính thức"
     * (`APP_INTEGRITY.md` mục 2.3).
     */
    fun chinhThuc(chungThu: List<ByteArray>, vanTay: String): Boolean =
        chungThu.isNotEmpty() && chungThu.all { sha256Hex(it) == vanTay }

    /** Gói tải về được phép cài: đúng tên gói, không hạ cấp, đúng chứng thư. */
    fun nhanGoi(
        tenGoi: String,
        maPhienBan: Long,
        tenGoiDangChay: String,
        maDangChay: Long,
        dungChungThu: Boolean,
    ): Boolean = tenGoi == tenGoiDangChay && maPhienBan > maDangChay && dungChungThu

    /**
     * Có mở lại app sau cập nhật không: chỉ khi chính app vừa gây ra đúng lần
     * cập nhật này, và chưa mở lần nào cho nó (`APP_INTEGRITY.md` mục 2.7.2).
     */
    fun nenMoLai(
        benCai: String?,
        tenGoi: String,
        maPhienBan: Long,
        maChoDoi: Long,
        capNhatLuc: Long,
        bayGio: Long,
        daMoCho: Long,
    ): Boolean = benCai == tenGoi &&
        maChoDoi > 0 && maPhienBan == maChoDoi &&
        capNhatLuc > 0 && bayGio - capNhatLuc in 0..HAN_MO_LAI_MS &&
        daMoCho != capNhatLuc
}
