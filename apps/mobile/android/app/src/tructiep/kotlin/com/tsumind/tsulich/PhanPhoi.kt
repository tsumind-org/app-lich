package com.tsumind.tsulich

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Đưa bản mới tới máy ở biến thể `tructiep`: tải gói đã ký rồi giao cho [BoCaiDat].
 *
 * Biến thể `play` có lớp cùng tên, cùng các hàm công khai.
 */
class PhanPhoi(
    private val activity: Activity,
    private val kenh: MethodChannel,
    private val nen: (MethodChannel.Result, () -> Any?) -> Unit,
) {
    private val luongChinh = Handler(Looper.getMainLooper())

    /**
     * Tăng một mỗi lần huỷ. Lượt tải giữ số lúc nó bắt đầu, lệch là dừng. Cờ
     * đúng/sai không đủ: lượt tải lại sẽ gỡ cờ và làm lượt cũ sống dậy.
     */
    @Volatile
    private var soLanHuy = 0

    private var choQuyenCai: (() -> Unit)? = null

    @Volatile
    private var tepGoi: File? = null

    fun dong() {
        soLanHuy++
    }

    /** Trả `false` khi không phải việc của lớp này. */
    fun xuLy(goi: MethodCall, traLoi: MethodChannel.Result): Boolean {
        when (goi.method) {
            "kienTruc" -> traLoi.success(
                LuatCapNhat.kienTruc(Build.SUPPORTED_ABIS.toList(), Process.is64Bit()),
            )

            "taiMoTa" -> {
                val kiemHuy = kiemHuyTuLucNay()
                nen(traLoi) {
                    val phienBan = goi.argument<String>("phienBan")!!
                    listOf(
                        TaiGoi.tepNho(goi.argument<String>("moTa")!!, phienBan, TOI_DA_MO_TA, kiemHuy),
                        TaiGoi.tepNho(goi.argument<String>("chuKy")!!, phienBan, TOI_DA_CHU_KY, kiemHuy),
                    )
                }
            }

            "taiGoi" -> {
                val kiemHuy = kiemHuyTuLucNay()
                nen(traLoi) {
                    taiGoi(goi, kiemHuy)
                    null
                }
            }

            "huyTai" -> {
                soLanHuy++
                traLoi.success(null)
            }

            "caiGoi" -> xinQuyenRoiCai(goi.argument<String>("sha256")!!, traLoi)

            else -> return false
        }
        return true
    }

    /** Trả `true` khi mã yêu cầu thuộc về lớp này. */
    fun ketQuaActivity(ma: Int): Boolean {
        if (ma != MA_QUYEN_CAI) return false
        val tiepTuc = choQuyenCai
        choQuyenCai = null
        tiepTuc?.invoke()
        return true
    }

    private fun kiemHuyTuLucNay(): () -> Unit {
        val luc = soLanHuy
        return { if (soLanHuy != luc) throw DaHuyException() }
    }

    /** Mỗi lượt tải một tên: lượt cũ dọn dẹp muộn không xoá nhầm gói lượt mới. */
    private fun tepMoi() = File(BoCaiDat.thuMucGoi(activity), "goi-${System.nanoTime()}.apk")

    private fun taiGoi(goi: MethodCall, kiemHuy: () -> Unit) {
        val kichThuoc = goi.argument<Number>("kichThuoc")!!.toLong()
        tepGoi?.delete()
        val dich = tepMoi()
        tepGoi = dich
        dich.parentFile!!.mkdirs()
        // Gói nằm hai lần trên máy lúc cài: tệp tải về và bản chép trong phiên.
        if (activity.cacheDir.usableSpace < 2 * kichThuoc) throw HetBoNhoException()
        var phanTramCu = -1L
        TaiGoi.goi(
            diaChi = goi.argument<String>("diaChi")!!,
            phienBan = goi.argument<String>("phienBan")!!,
            dich = dich,
            kichThuoc = kichThuoc,
            sha256 = goi.argument<String>("sha256")!!,
            kiemHuy = kiemHuy,
        ) { daNhan ->
            val phanTram = daNhan * 100 / kichThuoc
            if (phanTram != phanTramCu) {
                phanTramCu = phanTram
                luongChinh.post { kenh.invokeMethod("tienTrinh", daNhan) }
            }
        }
    }

    /**
     * Android 8 trở lên đòi người dùng cho phép app này cài ứng dụng, một lần.
     * Quay lại từ màn cài đặt của hệ thì cài tiếp, hoặc báo chưa được phép.
     */
    private fun xinQuyenRoiCai(sha256: String, traLoi: MethodChannel.Result) {
        val tep = tepGoi ?: return traLoi.error(MaLoi.KHAC, null, null)
        val tiepTuc = {
            if (duocCai()) {
                BoCaiDat.cai(activity, tep, sha256) { loi ->
                    if (loi == null) traLoi.success(null) else traLoi.error(loi, null, null)
                }
            } else {
                tep.delete()
                traLoi.error(MaLoi.CHUA_CHO_PHEP, null, null)
            }
        }
        if (duocCai()) {
            tiepTuc()
            return
        }
        if (choQuyenCai != null) {
            traLoi.error(MaLoi.BAN, null, null)
            return
        }
        choQuyenCai = tiepTuc
        try {
            activity.startActivityForResult(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:${activity.packageName}"),
                ),
                MA_QUYEN_CAI,
            )
        } catch (_: RuntimeException) {
            choQuyenCai = null
            traLoi.error(MaLoi.CHUA_CHO_PHEP, null, null)
        }
    }

    private fun duocCai(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O || activity.packageManager.canRequestPackageInstalls()

    companion object {
        /** Tên kênh trong bản kê phiên bản; khớp `Channel` của lõi Rust. */
        const val KENH_BAN_KE = "github"

        private const val MA_QUYEN_CAI = 201
        private const val TOI_DA_MO_TA = 4 * 1024
        private const val TOI_DA_CHU_KY = 1024

        fun khiMo(activity: Activity) {
            MoLai.daMo(activity)
            BoCaiDat.donPhienCu(activity)
        }

        fun khiHien() = BoCaiDat.khiHien()

        fun khiAn() = BoCaiDat.khiAn()
    }
}
