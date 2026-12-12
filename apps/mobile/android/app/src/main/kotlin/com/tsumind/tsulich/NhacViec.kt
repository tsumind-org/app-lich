package com.tsumind.tsulich

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

/**
 * Nhắc việc tại chỗ: báo trước ngày rằm, mùng 1 và ngày lễ Việt Nam.
 *
 * Toàn bộ chạy trong thiết bị, không một yêu cầu mạng nào (ADR-0008).
 *
 * Cách làm: app tính sẵn một danh sách mốc nhắc (lõi Rust tính, phía Kotlin
 * KHÔNG có một dòng lịch nào) rồi ghi vào kho riêng. Mỗi lần chỉ đặt **một**
 * báo thức cho mốc gần nhất; khi nó nổ thì receiver hiện thông báo rồi đặt tiếp
 * mốc sau. Nhờ vậy không chạm giới hạn số báo thức của hệ, và danh sách dài bao
 * nhiêu cũng được.
 *
 * Báo thức dùng [AlarmManager.setWindow] - **không chính xác tuyệt đối**. Lời
 * nhắc mức ngày lệch vài phút không ai thấy, đổi lại app không phải xin quyền
 * `SCHEDULE_EXACT_ALARM` (quyền đó phải khai riêng với Google Play và hệ gỡ nó
 * khỏi app không có lý do chính đáng).
 */
object NhacViec {

    /** Kho riêng của phần nhắc việc. */
    const val KHO = "tsulich_nhac_viec"

    /** Danh sách mốc nhắc, JSON mảng các `{khi, tieuDe, noiDung}`. */
    const val KHOA_MOC = "moc_json"

    /** Kênh thông báo. Đổi id là người dùng mất cài đặt kênh cũ, nên giữ nguyên. */
    const val KENH_ID = "tsulich_nhac_viec"

    /** Mã yêu cầu của `PendingIntent`; một mã duy nhất vì chỉ đặt một báo thức. */
    private const val MA_BAO_THUC = 1

    /** Cửa sổ nổ của báo thức: mười lăm phút. */
    private const val CUA_SO_MS = 15L * 60L * 1000L

    /** Tín hiệu báo thức nổ. */
    const val ACTION_NHAC = "com.tsumind.tsulich.NHAC_VIEC"

    /**
     * Ghi danh sách mốc mới rồi đặt lại báo thức.
     *
     * [json] là mảng JSON đã sắp theo thời gian tăng dần, mỗi phần tử có `khi`
     * (mili giây từ mốc Unix), `tieuDe` và `noiDung`.
     */
    fun datLai(context: Context, json: String) {
        context.getSharedPreferences(KHO, Context.MODE_PRIVATE)
            .edit()
            .putString(KHOA_MOC, json)
            .apply()
        datMocKeTiep(context)
    }

    /** Huỷ báo thức và xoá danh sách (người dùng tắt nhắc việc). */
    fun huy(context: Context) {
        context.getSharedPreferences(KHO, Context.MODE_PRIVATE)
            .edit()
            .remove(KHOA_MOC)
            .apply()
        quanLyBaoThuc(context).cancel(pendingIntent(context))
    }

    /**
     * Đặt báo thức cho mốc gần nhất còn ở tương lai.
     *
     * Gọi được nhiều lần: lần sau ghi đè lần trước vì cùng một `PendingIntent`.
     */
    fun datMocKeTiep(context: Context) {
        val quanLy = quanLyBaoThuc(context)
        val ke_tiep = mocKeTiep(context)

        if (ke_tiep == null) {
            quanLy.cancel(pendingIntent(context))
            return
        }

        quanLy.setWindow(
            AlarmManager.RTC_WAKEUP,
            ke_tiep.getLong("khi"),
            CUA_SO_MS,
            pendingIntent(context),
        )
    }

    /** Mốc gần nhất còn ở tương lai, hoặc `null` khi danh sách đã dùng hết. */
    fun mocKeTiep(context: Context): JSONObject? {
        val json = context.getSharedPreferences(KHO, Context.MODE_PRIVATE)
            .getString(KHOA_MOC, null) ?: return null

        val bay_gio = System.currentTimeMillis()
        return try {
            val mang = JSONArray(json)
            for (i in 0 until mang.length()) {
                val moc = mang.optJSONObject(i) ?: continue
                if (moc.optLong("khi") > bay_gio) {
                    return moc
                }
            }
            null
        } catch (loi: JSONException) {
            null
        }
    }

    /** Tạo kênh thông báo. Gọi được nhiều lần, lần sau không làm gì. */
    fun taoKenh(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return
        }
        val kenh = NotificationChannel(
            KENH_ID,
            context.getString(R.string.nhac_viec_kenh_ten),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = context.getString(R.string.nhac_viec_kenh_mo_ta)
            setShowBadge(false)
        }
        context.getSystemService(NotificationManager::class.java).createNotificationChannel(kenh)
    }

    /** Hiện một thông báo nhắc việc. */
    fun hien(context: Context, tieuDe: String, noiDung: String) {
        taoKenh(context)

        val moApp = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val thong_bao: Notification = NotificationCompat.Builder(context, KENH_ID)
            .setSmallIcon(R.mipmap.ic_launcher_monochrome)
            .setContentTitle(tieuDe)
            .setContentText(noiDung)
            .setStyle(NotificationCompat.BigTextStyle().bigText(noiDung))
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setAutoCancel(true)
            .setContentIntent(moApp)
            .build()

        // Android 13+ cần quyền POST_NOTIFICATIONS. Người dùng từ chối thì
        // `notify` lặng lẽ không làm gì - không sập, và cũng không có gì để
        // báo lại vì chính người dùng đã chọn vậy.
        if (NotificationManagerCompat.from(context).areNotificationsEnabled()) {
            try {
                NotificationManagerCompat.from(context).notify(tieuDe.hashCode(), thong_bao)
            } catch (loi: SecurityException) {
                // Quyền bị thu hồi giữa chừng: bỏ qua, lần nhắc sau sẽ thử lại.
            }
        }
    }

    private fun quanLyBaoThuc(context: Context): AlarmManager =
        context.getSystemService(AlarmManager::class.java)

    private fun pendingIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        MA_BAO_THUC,
        Intent(context, NhacViecReceiver::class.java).setAction(ACTION_NHAC),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}

/**
 * Nhận báo thức và tín hiệu khởi động lại máy.
 *
 * Báo thức của [AlarmManager] **mất hết khi máy tắt nguồn**, nên
 * `BOOT_COMPLETED` là chỗ duy nhất đặt lại chúng mà không cần người dùng mở app.
 */
class NhacViecReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            NhacViec.ACTION_NHAC -> {
                val moc = NhacViec.mocKeTiep(context)
                if (moc != null) {
                    NhacViec.hien(
                        context,
                        moc.optString("tieuDe"),
                        moc.optString("noiDung"),
                    )
                }
                // Mốc vừa nhắc đã thành quá khứ, nên lần đặt này lấy mốc sau nó.
                NhacViec.datMocKeTiep(context)
            }

            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            -> NhacViec.datMocKeTiep(context)
        }
    }
}
