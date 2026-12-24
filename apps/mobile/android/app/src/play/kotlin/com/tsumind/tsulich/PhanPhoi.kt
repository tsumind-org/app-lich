package com.tsumind.tsulich

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Đưa bản mới tới máy ở biến thể `play`: mở trang của app trong Google Play.
 *
 * Không tải, không cài, không có quyền cài gói. Lý do không dùng thư viện
 * In-App Updates: `docs/ARCHITECTURE.md` mục 13.
 */
@Suppress("UNUSED_PARAMETER")
class PhanPhoi(
    private val activity: Activity,
    kenh: MethodChannel,
    nen: (MethodChannel.Result, () -> Any?) -> Unit,
) {
    fun dong() = Unit

    /** Trả `false` khi không phải việc của lớp này. */
    fun xuLy(goi: MethodCall, traLoi: MethodChannel.Result): Boolean {
        if (goi.method != "moCuaHang") return false
        traLoi.success(moCuaHang())
        return true
    }

    fun ketQuaActivity(ma: Int): Boolean = false

    private fun moCuaHang(): Boolean = try {
        activity.startActivity(
            // Chỉ đích danh Google Play: app khác cũng nhận được `market:`.
            Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=${activity.packageName}"))
                .setPackage("com.android.vending"),
        )
        true
    } catch (_: RuntimeException) {
        false
    }

    companion object {
        /** Tên kênh trong bản kê phiên bản; khớp `Channel` của lõi Rust. */
        const val KENH_BAN_KE = "play"

        fun khiMo(activity: Activity) = Unit

        fun khiHien() = Unit

        fun khiAn() = Unit
    }
}
