package com.tsumind.tsulich

import android.annotation.SuppressLint
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * Mở lại app đúng một lần sau cập nhật một chạm (`APP_INTEGRITY.md` mục 2.7.2).
 *
 * [KetQuaCaiActivity] thử mở thẳng bản mới, nhưng hệ chặn khi tiến trình mới
 * chưa có cửa sổ nào: đã đo trên Android 13 (Galaxy M32) và Android 16. Khi đó
 * [DaThayGoiReceiver] hiện thông báo để người dùng chạm một cái; quyền thông
 * báo xin ngay trước khi cài.
 *
 * Theo mẫu lotus-share `Relaunch.kt`.
 */
object MoLai {
    private const val THE = "TsuLichCapNhat"
    private const val KHO = "cap_nhat"
    private const val KHOA_CHO_DOI = "ma_cho_doi"
    private const val KHOA_DA_MO = "da_mo_cho"
    private const val KENH = "cap_nhat"
    private const val MA_THONG_BAO = 53421

    /** Ghi đồng bộ: cài đè chính app dừng tiến trình ngay sau đó. */
    @SuppressLint("ApplySharedPref")
    fun choDoi(context: Context, maPhienBan: Long) {
        kho(context).edit().putLong(KHOA_CHO_DOI, maPhienBan).commit()
    }

    fun thoiCho(context: Context) {
        kho(context).edit().remove(KHOA_CHO_DOI).apply()
    }

    /** Chỉ gọi từ một activity đang ở trên cùng, KHÔNG từ `BroadcastReceiver`. */
    fun moNeuVuaCapNhat(activity: Context) {
        if (!vuaCapNhat(activity)) return
        // Không đánh dấu "đã mở" ở đây: lệnh mở có thể bị chặn im lặng, khi đó
        // thông báo dự phòng vẫn phải còn. `MainActivity` mở thật mới đánh dấu.
        try {
            activity.startActivity(
                Intent(activity, MainActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            )
        } catch (loi: RuntimeException) {
            Log.w(THE, "không mở lại được: ${loi.javaClass.simpleName}")
        }
    }

    fun baoNeuVuaCapNhat(context: Context) {
        val quanLy = NotificationManagerCompat.from(context)
        if (!vuaCapNhat(context) || !quanLy.areNotificationsEnabled()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(
                    KENH,
                    context.getString(R.string.cap_nhat_kenh_ten),
                    NotificationManager.IMPORTANCE_HIGH,
                ),
            )
        }
        val mo = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val thongBao = NotificationCompat.Builder(context, KENH)
            .setSmallIcon(R.mipmap.ic_launcher_monochrome)
            .setContentTitle(context.getString(R.string.cap_nhat_xong_tieu_de))
            .setContentText(context.getString(R.string.cap_nhat_xong_noi_dung))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setContentIntent(mo)
            .setAutoCancel(true)
            .build()
        try {
            quanLy.notify(MA_THONG_BAO, thongBao)
        } catch (loi: SecurityException) {
            Log.w(THE, "không hiện được thông báo: ${loi.javaClass.simpleName}")
        }
    }

    /** `MainActivity` đã mở thật: gỡ thông báo, không mở lại lần nữa. */
    fun daMo(context: Context) {
        NotificationManagerCompat.from(context).cancel(MA_THONG_BAO)
        kho(context).edit()
            .putLong(KHOA_DA_MO, ChungThu.dangChay(context).lastUpdateTime)
            .apply()
    }

    private fun vuaCapNhat(context: Context): Boolean = try {
        val goi = ChungThu.dangChay(context)
        val kho = kho(context)
        LuatCapNhat.nenMoLai(
            benCai = benCai(context),
            tenGoi = context.packageName,
            maPhienBan = ChungThu.maPhienBan(goi),
            maChoDoi = kho.getLong(KHOA_CHO_DOI, 0),
            capNhatLuc = goi.lastUpdateTime,
            bayGio = System.currentTimeMillis(),
            daMoCho = kho.getLong(KHOA_DA_MO, 0),
        )
    } catch (loi: Exception) {
        Log.w(THE, "không đọc được trạng thái cài: ${loi.javaClass.simpleName}")
        false
    }

    @Suppress("DEPRECATION")
    private fun benCai(context: Context): String? {
        val pm = context.packageManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            pm.getInstallSourceInfo(context.packageName).installingPackageName
        } else {
            pm.getInstallerPackageName(context.packageName)
        }
    }

    private fun kho(context: Context) = context.getSharedPreferences(KHO, Context.MODE_PRIVATE)
}

/** Hệ báo app vừa được thay bằng bản mới. `MUST NOT` mở màn hình từ đây. */
class DaThayGoiReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) MoLai.baoNeuVuaCapNhat(context)
    }
}
