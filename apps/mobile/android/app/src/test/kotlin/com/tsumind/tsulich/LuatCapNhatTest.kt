package com.tsumind.tsulich

import java.io.File
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

class LuatCapNhatTest {
    private val goi = "com.tsumind.tsulich"
    private val chungThu = "chứng thư thử".toByteArray()
    private val khac = "chứng thư khác".toByteArray()
    private val vanTay = LuatCapNhat.sha256Hex(chungThu)

    @Test
    fun `chon dung bien the theo kien truc dang chay`() {
        assertEquals("arm64", LuatCapNhat.kienTruc(listOf("arm64-v8a", "armeabi-v7a"), true))
        assertEquals("universal", LuatCapNhat.kienTruc(listOf("arm64-v8a", "armeabi-v7a"), false))
        assertEquals("universal", LuatCapNhat.kienTruc(listOf("x86_64", "arm64-v8a"), true))
        assertEquals("universal", LuatCapNhat.kienTruc(listOf("armeabi-v7a"), false))
        assertEquals("universal", LuatCapNhat.kienTruc(emptyList(), true))
    }

    @Test
    fun `chi tai tu dung may chu qua https`() {
        val mayChu = setOf("github.com")
        assertTrue(LuatCapNhat.duocTai("https://github.com/a/b", mayChu))
        for (xau in listOf(
            "http://github.com/a",
            "https://github.com:8443/a",
            "https://github.com@evil.example/a",
            "https://a@github.com/a",
            "https://github.com.evil.example/a",
            "https://evilgithub.com/a",
            "https://api.github.com/a",
            "file:///sdcard/a",
            "",
        )) {
            assertFalse(xau, LuatCapNhat.duocTai(xau, mayChu))
        }
    }

    @Test
    fun `chi mo lien ket cua he TsuMIND`() {
        assertTrue(LuatCapNhat.duocMo("https://lich.tsumind.com/"))
        assertTrue(LuatCapNhat.duocMo("https://tsumind.com"))
        for (xau in listOf(
            "http://lich.tsumind.com/",
            "https://eviltsumind.com/",
            "https://tsumind.com.evil.example/",
            "https://github.com/tsumind-org",
            "intent://x#Intent;end",
        )) {
            assertFalse(xau, LuatCapNhat.duocMo(xau))
        }
    }

    @Test
    fun `chung thu khop thi chinh thuc, khac hoac khong doc duoc thi khong`() {
        assertTrue(LuatCapNhat.chinhThuc(listOf(chungThu), vanTay))
        assertFalse(LuatCapNhat.chinhThuc(listOf(khac), vanTay))
        assertFalse(LuatCapNhat.chinhThuc(listOf(chungThu, khac), vanTay))
        assertFalse(LuatCapNhat.chinhThuc(emptyList(), vanTay))
        assertFalse(LuatCapNhat.chinhThuc(listOf(chungThu), ""))
    }

    @Test
    fun `van tay ghim trong ban dung dung khuon`() {
        assertTrue(Regex("[0-9a-f]{64}").matches(BuildConfig.VAN_TAY_CHUNG_THU))
    }

    @Test
    fun `chi nhan goi cua chinh app, moi hon, dung chung thu`() {
        assertTrue(LuatCapNhat.nhanGoi(goi, 2, goi, 1, true))
        assertFalse(LuatCapNhat.nhanGoi("com.khac", 2, goi, 1, true))
        assertFalse(LuatCapNhat.nhanGoi(goi, 1, goi, 1, true))
        assertFalse(LuatCapNhat.nhanGoi(goi, 0, goi, 1, true))
        assertFalse(LuatCapNhat.nhanGoi(goi, 2, goi, 1, false))
    }

    @Test
    fun `chi mo lai khi chinh app vua cap nhat va chi mot lan`() {
        fun hoi(
            benCai: String? = goi,
            ma: Long = 5,
            cho: Long = 5,
            bayGio: Long = 2_000,
            daMo: Long = 0,
        ) = LuatCapNhat.nenMoLai(benCai, goi, ma, cho, 1_000, bayGio, daMo)

        assertTrue(hoi())
        assertFalse("cài qua adb", hoi(benCai = null))
        assertFalse("cửa hàng cài", hoi(benCai = "com.android.vending"))
        assertFalse("không phải bản đang chờ", hoi(ma = 6))
        assertFalse("không có lượt nào đang chờ", hoi(ma = 0, cho = 0))
        assertFalse("quá lâu", hoi(bayGio = 1_001 + LuatCapNhat.HAN_MO_LAI_MS))
        assertFalse("đồng hồ lùi", hoi(bayGio = 500))
        assertFalse("đã mở rồi", hoi(daMo = 1_000))
    }

    @Test
    fun `tep tai ve phai dung kich thuoc va dung SHA-256`() {
        val noiDung = ByteArray(200_000) { (it % 251).toByte() }
        val bam = LuatCapNhat.sha256Hex(noiDung)
        val dich = File.createTempFile("goi", ".apk")
        try {
            fun chep(kichThuoc: Long, sha256: String, kiemHuy: () -> Unit = {}) =
                TaiVe.chepCoKiem(noiDung.inputStream(), dich, kichThuoc, sha256, kiemHuy) {}

            chep(200_000, bam)
            assertArrayEquals(noiDung, dich.readBytes())
            assertThrows(SaiGoiException::class.java) { chep(200_000, "0".repeat(64)) }
            assertThrows(SaiGoiException::class.java) { chep(199_999, bam) }
            assertThrows(SaiGoiException::class.java) { chep(200_001, bam) }
            assertThrows(DaHuyException::class.java) { chep(200_000, bam) { throw DaHuyException() } }
        } finally {
            dich.delete()
        }
    }
}
