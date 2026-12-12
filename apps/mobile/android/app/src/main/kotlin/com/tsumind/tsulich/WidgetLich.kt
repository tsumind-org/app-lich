package com.tsumind.tsulich

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale

/**
 * Widget màn hình chính: hôm nay là ngày âm nào.
 *
 * Widget chạy trong tiến trình của launcher chứ không phải trong app, nên nó
 * KHÔNG gọi được lõi lịch Rust (lõi đi qua cầu nối của Flutter, mà Flutter
 * engine chỉ sống khi app mở). Vì vậy app ghi sẵn dữ liệu của một quãng ngày
 * vào kho riêng của widget mỗi lần mở, còn widget chỉ việc tra ngày hôm nay.
 *
 * Hệ quả cần biết: widget đúng tới ngày cuối cùng mà app đã ghi. Hết quãng đó
 * thì widget hiện lời nhắc mở app, chứ KHÔNG tự đoán - sai một ngày là người
 * dùng mất Tết (`AGENTS.md` mục B.5).
 */
class WidgetLich : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val giaoDien = dungGiaoDien(context)
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, giaoDien)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        // `DATE_CHANGED` là cách rẻ nhất để biết đã sang ngày mới: hệ thống tự
        // gửi, không tốn một báo thức nào và không cần quyền nào.
        when (intent.action) {
            Intent.ACTION_DATE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            ACTION_CAP_NHAT,
            -> veLai(context)
        }
    }

    companion object {
        /** Tín hiệu app gửi sau khi ghi dữ liệu mới. */
        const val ACTION_CAP_NHAT = "com.tsumind.tsulich.CAP_NHAT_WIDGET"

        /** Kho riêng của widget. Không dùng chung kho của `shared_preferences`. */
        const val KHO = "tsulich_widget"

        /** Khoá chứa dữ liệu ngày, dạng JSON `{"YYYY-MM-DD": {...}}`. */
        const val KHOA_NGAY = "ngay_json"

        /** Vẽ lại mọi widget đang đặt trên màn hình chính. */
        fun veLai(context: Context) {
            val quanLy = AppWidgetManager.getInstance(context)
            val ids = quanLy.getAppWidgetIds(ComponentName(context, WidgetLich::class.java))
            if (ids.isEmpty()) {
                return
            }
            val giaoDien = dungGiaoDien(context)
            for (id in ids) {
                quanLy.updateAppWidget(id, giaoDien)
            }
        }

        /** Khoá tra cứu của hôm nay, dạng `YYYY-MM-DD` theo đồng hồ thiết bị. */
        private fun khoaHomNay(): String {
            val lich = Calendar.getInstance()
            return String.format(
                Locale.US,
                "%04d-%02d-%02d",
                lich.get(Calendar.YEAR),
                lich.get(Calendar.MONTH) + 1,
                lich.get(Calendar.DAY_OF_MONTH),
            )
        }

        private fun dungGiaoDien(context: Context): RemoteViews {
            val giaoDien = RemoteViews(context.packageName, R.layout.widget_lich)

            val kho = context.getSharedPreferences(KHO, Context.MODE_PRIVATE)
            val ngay = doc(kho.getString(KHOA_NGAY, null), khoaHomNay())

            if (ngay == null) {
                giaoDien.setTextViewText(R.id.widget_ngay_duong, "–")
                giaoDien.setTextViewText(R.id.widget_thu, context.getString(R.string.widget_chua_co_du_lieu))
                giaoDien.setTextViewText(R.id.widget_am_lich, context.getString(R.string.widget_mo_app))
                giaoDien.setTextViewText(R.id.widget_can_chi, "")
                giaoDien.setViewVisibility(R.id.widget_ngay_le, View.GONE)
            } else {
                giaoDien.setTextViewText(R.id.widget_ngay_duong, ngay.optString("ngayDuong"))
                giaoDien.setTextViewText(R.id.widget_thu, ngay.optString("thu"))
                giaoDien.setTextViewText(R.id.widget_am_lich, ngay.optString("amLich"))
                giaoDien.setTextViewText(R.id.widget_can_chi, ngay.optString("canChi"))

                val le = ngay.optString("ngayLe")
                if (le.isEmpty()) {
                    giaoDien.setViewVisibility(R.id.widget_ngay_le, View.GONE)
                } else {
                    giaoDien.setViewVisibility(R.id.widget_ngay_le, View.VISIBLE)
                    giaoDien.setTextViewText(R.id.widget_ngay_le, le)
                }
            }

            // Bấm vào widget thì mở app.
            val moApp = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            giaoDien.setOnClickPendingIntent(
                R.id.widget_goc,
                PendingIntent.getActivity(
                    context,
                    0,
                    moApp,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )

            return giaoDien
        }

        /**
         * Tra một ngày trong chuỗi JSON đã lưu.
         *
         * Trả `null` khi chưa có dữ liệu, dữ liệu hỏng, hoặc hôm nay nằm ngoài
         * quãng ngày mà app đã ghi. Cả ba trường hợp đều hiện lời nhắc mở app -
         * widget không bao giờ đoán.
         */
        private fun doc(json: String?, khoa: String): JSONObject? {
            if (json.isNullOrEmpty()) {
                return null
            }
            return try {
                JSONObject(json).optJSONObject(khoa)
            } catch (loi: org.json.JSONException) {
                null
            }
        }
    }
}
