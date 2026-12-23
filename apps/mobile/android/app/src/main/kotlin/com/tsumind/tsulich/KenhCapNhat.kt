package com.tsumind.tsulich

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.DocumentsContract
import android.provider.Settings
import android.util.AtomicFile
import android.widget.Toast
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.concurrent.Executors

/**
 * Kênh `/cap_nhat`: tay chân của cổng phiên bản, không có quyết định nào.
 *
 * Dart (`lib/services/cau_cap_nhat.dart`) điều phối, lõi Rust kiểm chữ ký, lớp
 * này tải byte, đệm bản kê, giao gói cho [BoCaiDat], xuất tệp và mở liên kết.
 */
class KenhCapNhat(private val activity: Activity, private val kenh: MethodChannel) {
    private val luongChinh = Handler(Looper.getMainLooper())

    /** Tách khỏi luồng của sổ tay: tải 25 MB không được chặn lượt lưu ghi chú. */
    private val luongMang = Executors.newSingleThreadExecutor()

    /**
     * Tăng một mỗi lần huỷ. Lượt tải giữ số lúc nó bắt đầu, lệch là dừng. Cờ
     * đúng/sai không đủ: lượt tải lại sẽ gỡ cờ và làm lượt cũ sống dậy.
     */
    @Volatile
    private var soLanHuy = 0

    private var choQuyenCai: (() -> Unit)? = null

    @Volatile
    private var tepGoi: File? = null

    private var choXuat: Pair<ByteArray, MethodChannel.Result>? = null

    init {
        kenh.setMethodCallHandler(::xuLy)
    }

    fun dong() {
        soLanHuy++
        kenh.setMethodCallHandler(null)
        luongMang.shutdown()
    }

    private fun xuLy(goi: MethodCall, traLoi: MethodChannel.Result) {
        when (goi.method) {
            "banChinhThuc" -> nen(traLoi) { ChungThu.banChinhThuc(activity) }

            "kienTruc" -> traLoi.success(
                LuatCapNhat.kienTruc(Build.SUPPORTED_ABIS.toList(), Process.is64Bit()),
            )

            "taiBanKe" -> nen(traLoi) {
                val phienBan = goi.argument<String>("phienBan")!!
                val han = TaiVe.hanBanKe()
                listOf(
                    TaiVe.banKe(TaiVe.BAN_KE, phienBan, TOI_DA_BAN_KE, han),
                    TaiVe.banKe("${TaiVe.BAN_KE}.sig", phienBan, TOI_DA_CHU_KY, han),
                )
            }

            "docDem" -> nen(traLoi) { docDem() }

            "luuDem" -> nen(traLoi) {
                luuDem(goi.argument<ByteArray>("banKe")!!, goi.argument<ByteArray>("chuKy")!!)
                null
            }

            "taiMoTa" -> {
                val kiemHuy = kiemHuyTuLucNay()
                nen(traLoi) {
                    val phienBan = goi.argument<String>("phienBan")!!
                    listOf(
                        TaiVe.tepNho(goi.argument<String>("moTa")!!, phienBan, TOI_DA_MO_TA, kiemHuy),
                        TaiVe.tepNho(goi.argument<String>("chuKy")!!, phienBan, TOI_DA_CHU_KY, kiemHuy),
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

            "xuatDuLieu" -> xuat(goi, traLoi)

            "xuongNen" -> traLoi.success(activity.moveTaskToBack(true))

            "moLienKet" -> traLoi.success(moLienKet(goi.arguments as String))

            else -> traLoi.notImplemented()
        }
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
        TaiVe.goi(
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
        val tep = tepGoi ?: return traLoi.error(BoCaiDat.LOI_KHAC, null, null)
        val tiepTuc = {
            if (duocCai()) {
                BoCaiDat.cai(activity, tep, sha256) { loi ->
                    if (loi == null) traLoi.success(null) else traLoi.error(loi, null, null)
                }
            } else {
                tep.delete()
                traLoi.error(LOI_CHUA_CHO_PHEP, null, null)
            }
        }
        if (duocCai()) {
            tiepTuc()
            return
        }
        if (choQuyenCai != null) {
            traLoi.error(BoCaiDat.LOI_BAN, null, null)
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
            traLoi.error(LOI_CHUA_CHO_PHEP, null, null)
        }
    }

    private fun duocCai(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O || activity.packageManager.canRequestPackageInstalls()

    /** Người dùng tự chọn nơi lưu qua bộ chọn tệp của hệ; app không xin quyền tệp nào. */
    private fun xuat(goi: MethodCall, traLoi: MethodChannel.Result) {
        if (choXuat != null) {
            traLoi.error(BoCaiDat.LOI_BAN, null, null)
            return
        }
        choXuat = goi.argument<String>("noiDung")!!.toByteArray() to traLoi
        try {
            activity.startActivityForResult(
                Intent(Intent.ACTION_CREATE_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("application/json")
                    .putExtra(Intent.EXTRA_TITLE, goi.argument<String>("tenTep")!!),
                MA_XUAT,
            )
        } catch (_: RuntimeException) {
            choXuat = null
            traLoi.error(BoCaiDat.LOI_KHAC, null, null)
        }
    }

    /** Trả `true` khi mã yêu cầu thuộc về lớp này. */
    fun ketQuaActivity(ma: Int, ketQua: Int, duLieu: Intent?): Boolean {
        when (ma) {
            MA_QUYEN_CAI -> {
                val tiepTuc = choQuyenCai
                choQuyenCai = null
                tiepTuc?.invoke()
            }

            MA_XUAT -> {
                val dich = duLieu?.data
                val cho = choXuat
                if (cho == null) {
                    // Hệ huỷ tiến trình lúc bộ chọn tệp đang mở: tệp vừa tạo còn
                    // rỗng. Để lại thì người dùng tưởng đã sao lưu xong.
                    if (ketQua == Activity.RESULT_OK && dich != null) boTepRong(dich)
                    return true
                }
                val (noiDung, traLoi) = cho
                choXuat = null
                if (ketQua != Activity.RESULT_OK || dich == null) {
                    traLoi.success(false)
                } else {
                    nen(traLoi) {
                        val ra = activity.contentResolver.openOutputStream(dich, "wt")
                            ?: throw IOException("không mở được tệp")
                        ra.use { it.write(noiDung) }
                        true
                    }
                }
            }

            else -> return false
        }
        return true
    }

    private fun boTepRong(dich: Uri) {
        luongMang.execute {
            runCatching {
                val kho = activity.contentResolver
                // Bộ chọn cho chọn đè một tệp có sẵn mà không cắt nội dung: đó có thể
                // là bản sao lưu tốt duy nhất. Chỉ xoá khi đọc được và thật sự rỗng.
                val rong = kho.openInputStream(dich)?.use { it.read() == -1 } ?: false
                if (rong) DocumentsContract.deleteDocument(kho, dich)
            }
        }
        Toast.makeText(activity, R.string.xuat_do_dang, Toast.LENGTH_LONG).show()
    }

    private fun moLienKet(diaChi: String): Boolean {
        if (!LuatCapNhat.duocMo(diaChi)) return false
        return try {
            activity.startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse(diaChi)).addCategory(Intent.CATEGORY_BROWSABLE),
            )
            true
        } catch (_: RuntimeException) {
            false
        }
    }

    // Bản đệm là một tệp duy nhất để bản kê và chữ ký không bao giờ lệch nhau:
    // dòng đầu là chữ ký, phần còn lại là bản kê nguyên byte.

    private fun tepDem() = AtomicFile(File(activity.noBackupFilesDir, "ban_ke_phien_ban"))

    private fun docDem(): List<ByteArray>? {
        val tho = try {
            tepDem().readFully()
        } catch (_: IOException) {
            return null
        }
        val cat = tho.indexOf('\n'.code.toByte())
        if (cat < 0) return null
        return listOf(tho.copyOfRange(cat + 1, tho.size), tho.copyOfRange(0, cat))
    }

    private fun luuDem(banKe: ByteArray, chuKy: ByteArray) {
        val tep = tepDem()
        val ra = tep.startWrite()
        try {
            ra.write(String(chuKy, Charsets.UTF_8).trim().toByteArray())
            ra.write('\n'.code)
            ra.write(banKe)
            tep.finishWrite(ra)
        } catch (loi: IOException) {
            tep.failWrite(ra)
            throw loi
        }
    }

    private fun nen(traLoi: MethodChannel.Result, viec: () -> Any?) {
        luongMang.execute {
            val (ma, ketQua) = try {
                null to viec()
            } catch (_: DaHuyException) {
                BoCaiDat.LOI_HUY to null
            } catch (_: SaiGoiException) {
                BoCaiDat.LOI_SAI_GOI to null
            } catch (_: HetBoNhoException) {
                BoCaiDat.LOI_BO_NHO to null
            } catch (_: IOException) {
                LOI_MANG to null
            } catch (_: RuntimeException) {
                BoCaiDat.LOI_KHAC to null
            }
            luongChinh.post {
                if (ma == null) traLoi.success(ketQua) else traLoi.error(ma, null, null)
            }
        }
    }

    companion object {
        /** Phải khớp `lib/services/cau_cap_nhat.dart`. */
        const val TEN = "com.tsumind.tsulich/cap_nhat"

        private const val LOI_MANG = "MANG"
        private const val LOI_CHUA_CHO_PHEP = "CHUA_CHO_PHEP"

        private const val MA_QUYEN_CAI = 201
        private const val MA_XUAT = 202

        // Lõi Rust kiểm lại các giới hạn này; ở đây để không đọc vô hạn vào bộ nhớ.
        private const val TOI_DA_BAN_KE = 256 * 1024
        private const val TOI_DA_MO_TA = 4 * 1024
        private const val TOI_DA_CHU_KY = 1024
    }
}
