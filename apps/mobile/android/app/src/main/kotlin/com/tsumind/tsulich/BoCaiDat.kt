package com.tsumind.tsulich

import android.app.Activity
import android.app.ActivityOptions
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInstaller
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import java.io.File
import java.io.IOException
import java.security.MessageDigest

/**
 * Cài bản cập nhật bằng phiên `PackageInstaller` (`APP_INTEGRITY.md` mục 2.7).
 *
 * Gói tới đây đã qua chữ ký mô tả gói và SHA-256. Lớp này kiểm thêm đúng tên
 * gói, không hạ cấp, đúng chứng thư, rồi băm LẠI trên chính luồng ghi vào phiên:
 * tệp bị tráo giữa lúc kiểm và lúc ghi thì phiên bị huỷ.
 *
 * Trạng thái chỉ đọc và ghi trên luồng chính. Một đối tượng cho cả tiến trình:
 * activity dựng lại không được mở hai lượt cài song song.
 *
 * Theo mẫu lotus-share `UpdateInstaller.kt` và tsutmylink `UpdateBridge.kt`.
 */
object BoCaiDat {
    // Mã lỗi là hợp đồng với `lib/services/cau_cap_nhat.dart`.
    const val LOI_BAN = "BAN"
    const val LOI_SAI_GOI = "SAI_GOI"
    const val LOI_HUY = "HUY"
    const val LOI_BO_NHO = "BO_NHO"
    const val LOI_KHAC = "LOI_CAI"

    /** Một lượt cài. [traLoi] nhận `null` khi hệ báo đã cài, ngược lại là mã lỗi. */
    private class Luot(val context: Context, val traLoi: (String?) -> Unit) {
        /** Có giá trị sau khi phiên đã `commit`. */
        var phien: Int? = null

        /**
         * Phiên đã ghi đủ nhưng app đang ở nền: `commit` lúc này thì Android
         * chặn im lặng màn xác nhận ⇒ chờ tới khi app quay lại.
         */
        var choQuayLai: Pair<Int, Long>? = null
    }

    private val luongChinh = Handler(Looper.getMainLooper())
    private val hetGio = Runnable { boPhienKet() }
    private var luot: Luot? = null
    private var dangHien = false

    fun thuMucGoi(context: Context): File = File(context.cacheDir, "cap_nhat")

    fun khiHien() {
        dangHien = true
        val dang = luot ?: return
        val cho = dang.choQuayLai
        if (cho != null) {
            dang.choQuayLai = null
            commit(dang, cho.first, cho.second)
        } else if (dang.phien != null) {
            henGio()
        }
    }

    /** Màn xác nhận của Android che app cũng gọi vào đây: không đếm giờ lúc đó. */
    fun khiAn() {
        dangHien = false
        luongChinh.removeCallbacks(hetGio)
    }

    /** Lúc mở app: phiên của tiến trình trước không còn ai chờ ⇒ bỏ, trả dung lượng. */
    fun donPhienCu(context: Context) {
        if (luot != null) return
        boMoiPhien(context)
        thuMucGoi(context).deleteRecursively()
    }

    fun cai(context: Context, tep: File, sha256: String, traLoi: (String?) -> Unit) {
        luot?.let { cu ->
            if (cu.phien == null && cu.choQuayLai == null) {
                traLoi(LOI_BAN)
                return
            }
            // Màn xác nhận bị bỏ dở: bấm lại phải thay được phiên đang chờ.
            // Tệp gói lúc này đã là của lượt mới, không được xoá.
            xong(cu, LOI_HUY, xoaGoi = false)
        }
        val moi = Luot(context.applicationContext, traLoi)
        luot = moi
        Thread {
            val loi = try {
                boMoiPhien(moi.context)
                val ma = ChungThu.maGoiDuocNhan(moi.context, tep)
                if (ma == null) LOI_SAI_GOI else ghiPhien(moi, tep, sha256, ma)
            } catch (_: IOException) {
                LOI_BO_NHO
            } catch (_: RuntimeException) {
                LOI_KHAC
            }
            if (loi != null) luongChinh.post { xong(moi, loi) }
        }.start()
    }

    /** Chép gói vào phiên mới. Trả mã lỗi, hoặc `null` khi đã giao cho [commit]. */
    private fun ghiPhien(luot: Luot, tep: File, sha256: String, ma: Long): String? {
        val boCai = luot.context.packageManager.packageInstaller
        val thamSo = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        thamSo.setAppPackageName(luot.context.packageName)
        thamSo.setSize(tep.length())
        val phien = boCai.createSession(thamSo)
        var dung = false
        try {
            boCai.openSession(phien).use { s ->
                val bam = MessageDigest.getInstance("SHA-256")
                tep.inputStream().use { vao ->
                    s.openWrite("base.apk", 0, tep.length()).use { ra ->
                        val dem = ByteArray(64 * 1024)
                        while (true) {
                            val n = vao.read(dem)
                            if (n < 0) break
                            bam.update(dem, 0, n)
                            ra.write(dem, 0, n)
                        }
                        s.fsync(ra)
                    }
                }
                dung = LuatCapNhat.hex(bam.digest()) == sha256
            }
        } finally {
            if (!dung) runCatching { boCai.abandonSession(phien) }
        }
        if (!dung) return LOI_SAI_GOI
        luongChinh.post {
            if (this.luot === luot && !dangHien) {
                luot.choQuayLai = phien to ma
            } else {
                commit(luot, phien, ma)
            }
        }
        return null
    }

    private fun commit(luot: Luot, phien: Int, ma: Long) {
        val context = luot.context
        val boCai = context.packageManager.packageInstaller
        if (this.luot !== luot) {
            runCatching { boCai.abandonSession(phien) }
            return
        }
        try {
            MoLai.choDoi(context, ma)
            // Hệ điền thêm extra vào intent nên phải "mutable"; intent chỉ đích
            // danh activity không xuất ra ngoài của chính app.
            var co = PendingIntent.FLAG_UPDATE_CURRENT
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) co = co or PendingIntent.FLAG_MUTABLE
            val nhan = PendingIntent.getActivity(
                context,
                phien,
                Intent(context, KetQuaCaiActivity::class.java),
                co,
                choPhepMoTuNen(),
            )
            luot.phien = phien
            boCai.openSession(phien).use { it.commit(nhan.intentSender) }
            if (dangHien) henGio()
        } catch (_: Exception) {
            boPhien(luot)
            xong(luot, LOI_KHAC)
        }
    }

    /**
     * App nhắm Android 15 trở lên `MUST` cho phép rõ ràng, nếu không màn xác
     * nhận cài bị chặn im lặng kể cả khi app đang mở (LO-0041).
     */
    private fun choPhepMoTuNen(): Bundle? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return null
        @Suppress("DEPRECATION")
        return ActivityOptions.makeBasic()
            .setPendingIntentCreatorBackgroundActivityStartMode(
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED,
            )
            .toBundle()
    }

    /** Kết quả phiên cài, do [KetQuaCaiActivity] chuyển tới. */
    fun ketQua(activity: Context, intent: Intent) {
        val phien = intent.getIntExtra(PackageInstaller.EXTRA_SESSION_ID, -1)
        val trangThai =
            intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        val dang = luot
        if (dang == null || dang.phien != phien) {
            // Tiến trình của bản MỚI: không còn lượt nào đang chờ.
            if (trangThai == PackageInstaller.STATUS_SUCCESS) MoLai.moNeuVuaCapNhat(activity)
            return
        }
        when (trangThai) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> hoiNguoiDung(activity, dang, intent)
            PackageInstaller.STATUS_SUCCESS -> xong(dang, null)
            PackageInstaller.STATUS_FAILURE_ABORTED -> xong(dang, LOI_HUY)
            PackageInstaller.STATUS_FAILURE_STORAGE -> xong(dang, LOI_BO_NHO)
            else -> xong(dang, LOI_KHAC)
        }
    }

    /** Chỉ mở màn xác nhận của ứng dụng hệ thống, bỏ mọi cờ cấp quyền URI. */
    private fun hoiNguoiDung(activity: Context, dang: Luot, ketQua: Intent) {
        @Suppress("DEPRECATION")
        val hoi = ketQua.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)
        val dich = hoi?.let { activity.packageManager.resolveActivity(it, 0)?.activityInfo }
        val cuaHe = dich != null && dich.applicationInfo.flags and ApplicationInfo.FLAG_SYSTEM != 0
        if (hoi == null || dich == null || !cuaHe) {
            boPhien(dang)
            xong(dang, LOI_KHAC)
            return
        }
        hoi.component = ComponentName(dich.packageName, dich.name)
        hoi.flags = Intent.FLAG_ACTIVITY_NEW_TASK
        try {
            activity.startActivity(hoi)
        } catch (_: RuntimeException) {
            boPhien(dang)
            xong(dang, LOI_KHAC)
        }
    }

    private fun henGio() {
        luongChinh.removeCallbacks(hetGio)
        luongChinh.postDelayed(hetGio, LuatCapNhat.HAN_PHIEN_KET_MS)
    }

    /** Màn xác nhận bị bỏ (phím Home) thì Android không báo gì ⇒ tự trả modal về. */
    private fun boPhienKet() {
        val dang = luot ?: return
        val phien = dang.phien ?: return
        val tienDo = runCatching {
            dang.context.packageManager.packageInstaller.getSessionInfo(phien)?.progress
        }.getOrNull()
        // Trên 0,8 là hệ đang cài thật ⇒ chờ tiếp, không huỷ ngang.
        if (tienDo != null && tienDo > 0.8f) {
            henGio()
            return
        }
        boPhien(dang)
        xong(dang, LOI_HUY)
    }

    private fun boPhien(dang: Luot) {
        val phien = dang.phien ?: return
        // Vài bản Android ném lỗi khi bỏ phiên đã `commit`.
        runCatching { dang.context.packageManager.packageInstaller.abandonSession(phien) }
    }

    private fun boMoiPhien(context: Context) {
        val boCai = context.packageManager.packageInstaller
        for (phien in boCai.mySessions) {
            runCatching { boCai.abandonSession(phien.sessionId) }
        }
    }

    /** Kết quả của lượt đã bị thay không được rơi vào lượt mới. */
    private fun xong(dang: Luot, loi: String?, xoaGoi: Boolean = true) {
        if (luot !== dang) return
        luot = null
        luongChinh.removeCallbacks(hetGio)
        if (loi != null) {
            MoLai.thoiCho(dang.context)
            if (xoaGoi) thuMucGoi(dang.context).deleteRecursively()
        }
        dang.traLoi(loi)
    }
}

/**
 * Activity trung chuyển trong suốt nhận kết quả phiên cài.
 *
 * Phải là activity chứ không phải receiver: Android 10 trở lên chặn im lặng mọi
 * lệnh mở màn hình từ receiver.
 */
class KetQuaCaiActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) BoCaiDat.ketQua(this, intent)
        finish()
    }
}
