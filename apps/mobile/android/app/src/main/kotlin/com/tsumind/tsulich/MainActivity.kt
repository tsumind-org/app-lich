package com.tsumind.tsulich

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import java.util.concurrent.Executors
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
 *
 * Mọi việc chạm [KhoAnToan] đều đi qua [chayNen]: mã hoá và ghi tệp trên luồng
 * giao diện là đường thẳng tới ANR trên máy yếu.
 */
class MainActivity : FlutterActivity() {

    /** Chờ kết quả hộp thoại xin quyền thông báo để trả về cho Dart. */
    private var choQuyenThongBao: MethodChannel.Result? = null

    /**
     * Luồng chạy phần mã hoá và ghi tệp.
     *
     * Keystore và `fd.sync()` đều có thể chờ hàng trăm mili giây, và máy yếu
     * thì lâu hơn nhiều - đo được một lượt ANR trên giả lập đúng lúc dịch vụ
     * `com.android.keychain` của hệ cũng đang nghẽn. Chạy trên luồng giao diện
     * là đổi lấy một app đứng hình ở đúng lúc khởi động.
     *
     * Một luồng duy nhất, không phải nhóm luồng: hai lượt ghi cùng lúc vào một
     * tệp là hỏng tệp, nên xếp hàng mới là thứ cần ở đây.
     */
    private val luongKho = Executors.newSingleThreadExecutor()

    private val luongChinh = Handler(Looper.getMainLooper())

    private var capNhat: KenhCapNhat? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        MoLai.daMo(this)
        BoCaiDat.donPhienCu(this)
    }

    override fun onResume() {
        super.onResume()
        BoCaiDat.khiHien()
    }

    override fun onPause() {
        BoCaiDat.khiAn()
        super.onPause()
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (capNhat?.ketQuaActivity(requestCode, resultCode, data) != true) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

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
                            chayNen(tra_loi) { NhacViec.datLai(this, json); null }
                        }
                    }

                    "huyNhacViec" -> chayNen(tra_loi) { NhacViec.huy(this); null }

                    "xinQuyenThongBao" -> xinQuyenThongBao(tra_loi)

                    else -> tra_loi.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KENH_SO_TAY)
            .setMethodCallHandler { goi, tra_loi -> soTay(goi.method, goi.arguments, tra_loi) }

        capNhat = KenhCapNhat(
            this,
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KenhCapNhat.TEN),
        )
    }

    /**
     * Kênh sổ tay: dữ liệu **D2**, mọi lượt đọc ghi đều đi qua [KhoAnToan].
     *
     * Tách khỏi kênh widget có chủ đích. Kênh kia chuyển dữ liệu lịch công
     * khai và ghi thẳng vào `SharedPreferences` thường; kênh này chuyển chữ
     * người dùng gõ và `MUST` không bao giờ chạm tới kho đó.
     */
    private fun soTay(phuongThuc: String, thamSo: Any?, tra_loi: MethodChannel.Result) {
        when (phuongThuc) {
            "docSoTay" -> chayNen(tra_loi) { KhoAnToan.doc(this, KhoAnToan.TEP_SO_TAY) }

            "ghiSoTay" -> {
                val json = thamSo as? String
                if (json == null) {
                    tra_loi.error("THIEU_DU_LIEU", "ghiSoTay cần một chuỗi JSON", null)
                } else {
                    chayNen(tra_loi) { KhoAnToan.ghi(this, KhoAnToan.TEP_SO_TAY, json); null }
                }
            }

            "xoaSoTay" -> chayNen(tra_loi) { KhoAnToan.xoa(this, KhoAnToan.TEP_SO_TAY); null }

            else -> tra_loi.notImplemented()
        }
    }

    /**
     * Chạy [viec] trên [luongKho] rồi trả lời Dart trên luồng chính.
     *
     * `MethodChannel.Result` `MUST` được gọi trên luồng chính, nên kết quả
     * phải quay về qua [luongChinh]; gọi thẳng từ luồng nền là lỗi lúc chạy mà
     * chỉ lộ ra trên một số bản Flutter.
     */
    private fun chayNen(tra_loi: MethodChannel.Result, viec: () -> Any?) {
        luongKho.execute {
            try {
                val ketQua = viec()
                luongChinh.post { tra_loi.success(ketQua) }
            } catch (loi: KhoHongException) {
                // Mã lỗi này là hợp đồng với `lib/services/kho_ghi_chu.dart`:
                // phía Dart dựa vào nó để phân biệt "kho hỏng, dữ liệu cũ mất
                // rồi" với mọi lỗi khác. Thông báo hiện thẳng cho người dùng.
                luongChinh.post { tra_loi.error(MA_KHO_HONG, loi.message, null) }
            }
        }
    }

    override fun onDestroy() {
        luongKho.shutdown()
        capNhat?.dong()
        super.onDestroy()
    }

    /**
     * Xin quyền hiện thông báo của Android 13 trở lên.
     *
     * Bản Android cũ hơn không có quyền này nên trả `true` ngay. Bị từ
     * chối hai lần thì hệ thôi hiện hộp thoại và trả ngay kết quả cũ, nên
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

        // Lời gọi trước còn treo thì trả lời luôn, nếu không bên gọi chờ mãi.
        choQuyenThongBao?.success(false)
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

        /** Tên kênh sổ tay, phải khớp `lib/services/kho_ghi_chu.dart`. */
        const val KENH_SO_TAY = "com.tsumind.tsulich/so_tay"

        /** Mã lỗi "kho hỏng", phải khớp `KhoGhiChuKenh.maKhoHong` phía Dart. */
        const val MA_KHO_HONG = "KHO_HONG"

        private const val MA_XIN_QUYEN = 101
    }
}
