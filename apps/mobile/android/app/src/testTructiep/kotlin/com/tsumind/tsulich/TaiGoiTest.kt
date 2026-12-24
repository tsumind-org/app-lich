package com.tsumind.tsulich

import java.io.File
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class TaiGoiTest {
    @Test
    fun `tep tai ve phai dung kich thuoc va dung SHA-256`() {
        val noiDung = ByteArray(200_000) { (it % 251).toByte() }
        val bam = LuatCapNhat.sha256Hex(noiDung)
        val dich = File.createTempFile("goi", ".apk")
        try {
            fun chep(kichThuoc: Long, sha256: String, kiemHuy: () -> Unit = {}) =
                TaiGoi.chepCoKiem(noiDung.inputStream(), dich, kichThuoc, sha256, kiemHuy) {}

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
