package com.tsumind.tsulich

import android.content.Context
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.os.Build
import java.io.File

/** Đọc tên gói, mã phiên bản và chứng thư ký của app đang chạy hoặc một tệp APK. */
object ChungThu {
    /** `true` khi bản đang chạy ký đúng chứng thư phát hành đã ghim. */
    fun banChinhThuc(context: Context): Boolean {
        // Bản debug ký bằng khoá của máy lập trình; khoá nó lại thì không ai
        // chạy thử được. Bản phát hành không bao giờ có cờ này.
        if (BuildConfig.DEBUG) return true
        val chungThu = runCatching { chungThu(dangChay(context)) }.getOrDefault(emptyList())
        return LuatCapNhat.chinhThuc(chungThu, BuildConfig.VAN_TAY_CHUNG_THU)
    }

    /** Mã phiên bản của [apk] nếu được phép cài đè, `null` là từ chối. */
    fun maGoiDuocNhan(context: Context, apk: File): Long? {
        val goi = context.packageManager.getPackageArchiveInfo(apk.path, co()) ?: return null
        val nhan = LuatCapNhat.nhanGoi(
            tenGoi = goi.packageName,
            maPhienBan = maPhienBan(goi),
            tenGoiDangChay = context.packageName,
            maDangChay = maPhienBan(dangChay(context)),
            dungChungThu = LuatCapNhat.chinhThuc(chungThu(goi), BuildConfig.VAN_TAY_CHUNG_THU),
        )
        return if (nhan) maPhienBan(goi) else null
    }

    fun dangChay(context: Context): PackageInfo =
        context.packageManager.getPackageInfo(context.packageName, co())

    @Suppress("DEPRECATION")
    fun maPhienBan(goi: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) goi.longVersionCode else goi.versionCode.toLong()

    @Suppress("DEPRECATION")
    private fun co(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES or PackageManager.GET_SIGNATURES
        } else {
            PackageManager.GET_SIGNATURES
        }

    /** Vài bản Android trả `signingInfo` rỗng cho tệp APK chưa cài ⇒ đọc `signatures`. */
    @Suppress("DEPRECATION")
    private fun chungThu(goi: PackageInfo): List<ByteArray> {
        val moi = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            goi.signingInfo?.apkContentsSigners
        } else {
            null
        }
        return (moi?.takeIf { it.isNotEmpty() } ?: goi.signatures).orEmpty().map { it.toByteArray() }
    }
}
