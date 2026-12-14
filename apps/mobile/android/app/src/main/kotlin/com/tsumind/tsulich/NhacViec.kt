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

    /**
     * Kho cũ của phần nhắc việc, chỉ còn để DỌN.
     *
     * Trước P11 danh sách mốc nằm ở đây, không mã hoá, và khi đó là đủ: mốc
     * chỉ có mùng 1, rằm và ngày lễ. Từ P11 mốc mang chữ người dùng gõ nên nó
     * chuyển sang [KhoAnToan]; hằng số này còn lại để xoá kho cũ đúng một lần.
     */
    const val KHO_CU = "tsulich_nhac_viec"

    /** Khoá trong kho cũ. */
    const val KHOA_MOC = "moc_json"

    /** Kênh thông báo. Đổi id là người dùng mất cài đặt kênh cũ, nên giữ nguyên. */
    const val KENH_ID = "tsulich_nhac_viec"

    /** Tín hiệu báo thức nổ. */
    const val ACTION_NHAC = "com.tsumind.tsulich.NHAC_VIEC"

    /** Mã yêu cầu của `PendingIntent`; một mã duy nhất vì chỉ đặt một báo thức. */
    private const val MA_BAO_THUC = 1

    /** Cửa sổ nổ của báo thức: mười lăm phút. */
    private const val CUA_SO_MS = 15L * 60L * 1000L

    /**
     * Mốc đã qua bao lâu thì thôi không nhắc nữa: mười hai giờ.
     *
     * Máy tắt nguồn vài ngày rồi bật lại sẽ làm một loạt mốc thành quá khứ.
     * Nhắc "rằm tháng trước" lúc đó là vô nghĩa và gây khó chịu.
     */
    private const val QUA_HAN_MS = 12L * 60L * 60L * 1000L

    /**
     * Ghi danh sách mốc mới rồi đặt lại báo thức.
     *
     * [json] là mảng JSON đã sắp theo thời gian tăng dần, mỗi phần tử có `khi`
     * (mili giây từ mốc Unix), `tieuDe`, `noiDung` và `riengTu`.
     */
    fun datLai(context: Context, json: String) {
        KhoAnToan.ghi(context, KhoAnToan.TEP_MOC_NHAC, json)
        donKhoCu(context)
        datMocKeTiep(context)
    }

    /** Huỷ báo thức và xoá danh sách (người dùng tắt nhắc việc). */
    fun huy(context: Context) {
        KhoAnToan.xoa(context, KhoAnToan.TEP_MOC_NHAC)
        donKhoCu(context)
        quanLyBaoThuc(context).cancel(pendingIntent(context))
    }

    /**
     * Xoá kho cũ không mã hoá, nếu máy còn sót lại từ bản trước P11.
     *
     * Nâng cấp app mà để lại kho cũ thì mốc nhắc của bản cũ nằm nguyên ở đó,
     * không khoá, mãi mãi. Gọi được nhiều lần; lần sau không làm gì.
     */
    private fun donKhoCu(context: Context) {
        val kho = context.getSharedPreferences(KHO_CU, Context.MODE_PRIVATE)
        if (kho.contains(KHOA_MOC)) {
            kho.edit().clear().apply()
        }
    }

    /**
     * Đặt báo thức cho mốc gần nhất còn ở tương lai.
     *
     * Gọi được nhiều lần: lần sau ghi đè lần trước vì cùng một `PendingIntent`.
     */
    fun datMocKeTiep(context: Context) {
        val quanLy = quanLyBaoThuc(context)
        val keTiep = mocKeTiep(context)

        if (keTiep == null) {
            quanLy.cancel(pendingIntent(context))
            return
        }

        quanLy.setWindow(
            AlarmManager.RTC_WAKEUP,
            keTiep.getLong("khi"),
            CUA_SO_MS,
            pendingIntent(context),
        )
    }

    /** Mốc gần nhất còn ở tương lai, hoặc `null` khi danh sách đã dùng hết. */
    fun mocKeTiep(context: Context): JSONObject? =
        chonMocKeTiep(doc(context), System.currentTimeMillis())

    /**
     * Mốc **vừa đến hạn**: muộn nhất trong những mốc đã qua, và chưa quá hạn.
     *
     * Đây là thứ receiver phải hiện khi báo thức nổ, KHÔNG phải [mocKeTiep].
     */
    fun mocDenHan(context: Context): JSONObject? =
        chonMocDenHan(doc(context), System.currentTimeMillis())

    /**
     * Mốc dùng để **đặt** báo thức: mốc đầu tiên còn ở tương lai.
     *
     * Hàm thuần, không chạm hệ điều hành - đó là lý do nó tách khỏi
     * [mocKeTiep] và test được trên JVM
     * (`test/.../NhacViecChonMocTest.kt`).
     */
    fun chonMocKeTiep(danhSach: List<JSONObject>, bayGio: Long): JSONObject? =
        danhSach.firstOrNull { it.optLong("khi") > bayGio }

    /**
     * Mốc dùng để **hiện** thông báo: mốc muộn nhất đã tới hạn và chưa quá hạn.
     *
     * Lúc báo thức nổ, `bayGio` đã bằng hoặc muộn hơn `khi` của chính mốc đó,
     * nên [chonMocKeTiep] bỏ qua nó và trả mốc SAU - người dùng sẽ đọc "rằm
     * tháng 12" vào đúng hôm trước rằm tháng 11. Đây là lỗi đã gặp thật ngày
     * 13/12/2026, xem `logs/STATE.md`.
     */
    fun chonMocDenHan(danhSach: List<JSONObject>, bayGio: Long): JSONObject? =
        danhSach.lastOrNull { moc ->
            val khi = moc.optLong("khi")
            khi <= bayGio && bayGio - khi <= QUA_HAN_MS
        }

    /** Bóc danh sách mốc từ chuỗi JSON; rỗng khi dữ liệu hỏng. */
    fun boc(json: String?): List<JSONObject> {
        if (json.isNullOrEmpty()) {
            return emptyList()
        }
        return try {
            val mang = JSONArray(json)
            (0 until mang.length()).mapNotNull { mang.optJSONObject(it) }
        } catch (loi: JSONException) {
            emptyList()
        }
    }

    /** Đọc danh sách mốc đã lưu; rỗng khi chưa có hoặc dữ liệu hỏng. */
    private fun doc(context: Context): List<JSONObject> = boc(
        try {
            KhoAnToan.doc(context, KhoAnToan.TEP_MOC_NHAC)
        } catch (loi: KhoHongException) {
            // Kho hỏng ở đây KHÔNG được làm sập receiver báo thức: mất lời nhắc
            // đã đủ tệ, sập thêm thì app tự tắt ngay lúc người dùng không mở
            // nó. Sổ tay là nơi báo chuyện kho hỏng cho người dùng.
            null
        },
    )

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

    /**
     * Hiện một thông báo nhắc việc.
     *
     * [riengTu] đúng với mốc sinh từ ghi chú người dùng. Khi đó thông báo đặt
     * `VISIBILITY_PRIVATE`, nên màn hình khoá chỉ hiện tên app chứ không phơi
     * "Giỗ ông nội" cho người cầm máy lên đọc. Mốc mùng 1, rằm và ngày lễ thì
     * không cần: chúng là dữ liệu lịch công khai.
     */
    fun hien(context: Context, tieuDe: String, noiDung: String, riengTu: Boolean = false) {
        taoKenh(context)

        val moApp = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val thongBao: Notification = NotificationCompat.Builder(context, KENH_ID)
            .setSmallIcon(R.mipmap.ic_launcher_monochrome)
            .setContentTitle(tieuDe)
            .setContentText(noiDung)
            .setStyle(NotificationCompat.BigTextStyle().bigText(noiDung))
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setVisibility(
                if (riengTu) {
                    NotificationCompat.VISIBILITY_PRIVATE
                } else {
                    NotificationCompat.VISIBILITY_PUBLIC
                },
            )
            .setAutoCancel(true)
            .setContentIntent(moApp)
            .build()

        // Android 13+ cần quyền POST_NOTIFICATIONS. Người dùng từ chối thì
        // `notify` lặng lẽ không làm gì - không sập, và cũng không có gì để
        // báo lại vì chính người dùng đã chọn vậy.
        if (NotificationManagerCompat.from(context).areNotificationsEnabled()) {
            try {
                NotificationManagerCompat.from(context).notify(tieuDe.hashCode(), thongBao)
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
                // `mocDenHan`, KHÔNG phải `mocKeTiep`: lúc báo thức nổ thì mốc
                // của chính nó đã thành quá khứ (bằng hoặc sớm hơn `now`), nên
                // `mocKeTiep` sẽ trả mốc SAU và hiện sai lời nhắc.
                val moc = NhacViec.mocDenHan(context)
                if (moc != null) {
                    NhacViec.hien(
                        context,
                        moc.optString("tieuDe"),
                        moc.optString("noiDung"),
                        moc.optBoolean("riengTu"),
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
