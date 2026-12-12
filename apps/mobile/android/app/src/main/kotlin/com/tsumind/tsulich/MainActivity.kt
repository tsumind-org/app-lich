package com.tsumind.tsulich

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Màn hình duy nhất của app, cộng một kênh nhỏ sang phần Android thuần.
 *
 * Kênh chỉ chuyển **dữ liệu đã tính sẵn** từ lõi lịch sang widget màn hình
 * chính và sang bộ nhắc việc. Không một dòng tính lịch nào ở phía Kotlin: lõi
 * Rust là nguồn chân lý duy nhất (`docs/ARCHITECTURE.md` mục 11).
 */
class MainActivity : FlutterActivity() {

    /** Chờ kết quả hộp thoại xin quyền thông báo để trả về cho Dart. */
    private var choQuyenThongBao: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KENH)
            .setMethodCallHandler { goi, tra_loi ->
                when (goi.method) {
                    "capNhatWidget" -> {
                        val json = goi.arguments as? String
                        if (json == null) {
                            tra_loi.error("THIEU_DU_LIEU", "capNhatWidget cần một chuỗi JSON", null)
                        } else {
                            getSharedPreferences(WidgetLich.KHO, MODE_PRIVATE)
                                .edit()
                                .putString(WidgetLich.KHOA_NGAY, json)
                                .apply()
                            WidgetLich.veLai(this)
                            tra_loi.success(null)
                        }
                    }

                    "datNhacViec" -> {
                        val json = goi.arguments as? String
                        if (json == null) {
                            tra_loi.error("THIEU_DU_LIEU", "datNhacViec cần một chuỗi JSON", null)
                        } else {
                            NhacViec.datLai(this, json)
                            tra_loi.success(null)
                        }
                    }

                    "huyNhacViec" -> {
                        NhacViec.huy(this)
                        tra_loi.success(null)
                    }

                    "xinQuyenThongBao" -> xinQuyenThongBao(tra_loi)

                    else -> tra_loi.notImplemented()
                }
            }
    }

    /**
     * Xin quyền hiện thông báo của Android 13 trở lên.
     *
     * Bản Android cũ hơn không có quyền này nên trả `true` ngay. Hệ chỉ hiện
     * hộp thoại **một lần**; từ lần sau nó trả kết quả cũ mà không hỏi lại, nên
     * giao diện `MUST` nói rõ người dùng vào Cài đặt của hệ để bật lại.
     */
    private fun xinQuyenThongBao(tra_loi: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            tra_loi.success(true)
            return
        }

        val quyen = Manifest.permission.POST_NOTIFICATIONS
        if (ContextCompat.checkSelfPermission(this, quyen) == PackageManager.PERMISSION_GRANTED) {
            tra_loi.success(true)
            return
        }

        choQuyenThongBao = tra_loi
        ActivityCompat.requestPermissions(this, arrayOf(quyen), MA_XIN_QUYEN)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != MA_XIN_QUYEN) {
            return
        }
        val dongY = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        choQuyenThongBao?.success(dongY)
        choQuyenThongBao = null
    }

    companion object {
        /** Tên kênh, phải khớp `lib/services/widget_lich.dart` và `nhac_viec.dart`. */
        const val KENH = "com.tsumind.tsulich/widget"

        private const val MA_XIN_QUYEN = 101
    }
}
