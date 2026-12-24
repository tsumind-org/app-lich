package com.tsumind.tsulich

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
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
 * này tải và đệm bản kê, xuất tệp và mở liên kết. Cách đưa bản mới tới máy khác
 * nhau theo kênh phân phối nên nằm ở [PhanPhoi], mỗi biến thể một lớp.
 */
class KenhCapNhat(private val activity: Activity, private val kenh: MethodChannel) {
    private val luongChinh = Handler(Looper.getMainLooper())

    /** Tách khỏi luồng của sổ tay: tải 25 MB không được chặn lượt lưu ghi chú. */
    private val luongMang = Executors.newSingleThreadExecutor()

    private val phanPhoi = PhanPhoi(activity, kenh, ::nen)

    private var choXuat: Pair<ByteArray, MethodChannel.Result>? = null

    init {
        kenh.setMethodCallHandler(::xuLy)
    }

    fun dong() {
        phanPhoi.dong()
        kenh.setMethodCallHandler(null)
        luongMang.shutdown()
    }

    private fun xuLy(goi: MethodCall, traLoi: MethodChannel.Result) {
        when (goi.method) {
            "banChinhThuc" -> nen(traLoi) { ChungThu.banChinhThuc(activity) }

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

            "xuatDuLieu" -> xuat(goi, traLoi)

            "xuongNen" -> traLoi.success(activity.moveTaskToBack(true))

            "moLienKet" -> traLoi.success(moLienKet(goi.arguments as String))

            else -> if (!phanPhoi.xuLy(goi, traLoi)) traLoi.notImplemented()
        }
    }

    /** Người dùng tự chọn nơi lưu qua bộ chọn tệp của hệ; app không xin quyền tệp nào. */
    private fun xuat(goi: MethodCall, traLoi: MethodChannel.Result) {
        if (choXuat != null) {
            traLoi.error(MaLoi.BAN, null, null)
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
            traLoi.error(MaLoi.KHAC, null, null)
        }
    }

    /** Trả `true` khi mã yêu cầu thuộc về lớp này. */
    fun ketQuaActivity(ma: Int, ketQua: Int, duLieu: Intent?): Boolean {
        when (ma) {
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

            else -> return phanPhoi.ketQuaActivity(ma)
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
                MaLoi.HUY to null
            } catch (_: SaiGoiException) {
                MaLoi.SAI_GOI to null
            } catch (_: HetBoNhoException) {
                MaLoi.BO_NHO to null
            } catch (_: IOException) {
                MaLoi.MANG to null
            } catch (_: RuntimeException) {
                MaLoi.KHAC to null
            }
            luongChinh.post {
                if (ma == null) traLoi.success(ketQua) else traLoi.error(ma, null, null)
            }
        }
    }

    companion object {
        /** Phải khớp `lib/services/cau_cap_nhat.dart`. */
        const val TEN = "com.tsumind.tsulich/cap_nhat"

        private const val MA_XUAT = 202

        // Lõi Rust kiểm lại các giới hạn này; ở đây để không đọc vô hạn vào bộ nhớ.
        private const val TOI_DA_BAN_KE = 256 * 1024
        private const val TOI_DA_CHU_KY = 1024
    }
}
