package com.tsumind.tsulich

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/**
 * Chọn mốc nhắc: hai câu hỏi khác nhau, dễ dùng nhầm một hàm cho cả hai.
 *
 * Ngày 13/12/2026 receiver dùng `chonMocKeTiep` để **hiện** thông báo, nên lúc
 * báo thức nổ nó bỏ qua chính mốc vừa đến hạn và hiện lời nhắc của lần sau -
 * người dùng đọc "Rằm tháng 12" vào đúng hôm trước rằm tháng 11. Test này chốt
 * lại ranh giới giữa hai hàm để lỗi đó không quay lại.
 */
class NhacViecChonMocTest {

    private val gio = 60L * 60L * 1000L

    /** Ba mốc cách nhau một giờ: 1000, 1000 + 1h, 1000 + 2h. */
    private fun danhSach(): List<JSONObject> = listOf(
        moc(1000L, "Rằm tháng 11"),
        moc(1000L + gio, "Rằm tháng 12"),
        moc(1000L + 2 * gio, "Rằm tháng Giêng"),
    )

    private fun moc(khi: Long, tieuDe: String): JSONObject =
        JSONObject().put("khi", khi).put("tieuDe", tieuDe).put("noiDung", "...")

    @Test
    fun `dat bao thuc lay moc dau tien con o tuong lai`() {
        val chon = NhacViec.chonMocKeTiep(danhSach(), 999L)
        assertEquals("Rằm tháng 11", chon?.optString("tieuDe"))
    }

    @Test
    fun `dat bao thuc bo qua moc dung bang bay gio`() {
        // Mốc có `khi == bayGio` đã tới hạn, không còn là "kế tiếp".
        val chon = NhacViec.chonMocKeTiep(danhSach(), 1000L)
        assertEquals("Rằm tháng 12", chon?.optString("tieuDe"))
    }

    @Test
    fun `dat bao thuc tra null khi danh sach da dung het`() {
        assertNull(NhacViec.chonMocKeTiep(danhSach(), 1000L + 3 * gio))
    }

    @Test
    fun `hien thong bao lay dung moc vua den han`() {
        // Đây là ca của lỗi 13/12/2026: báo thức nổ đúng giờ của mốc đầu tiên.
        val chon = NhacViec.chonMocDenHan(danhSach(), 1000L)
        assertEquals("Rằm tháng 11", chon?.optString("tieuDe"))
    }

    @Test
    fun `hien thong bao chiu duoc bao thuc no muon trong cua so`() {
        // `setWindow` cho phép lệch tới 15 phút.
        val chon = NhacViec.chonMocDenHan(danhSach(), 1000L + 15L * 60L * 1000L)
        assertEquals("Rằm tháng 11", chon?.optString("tieuDe"))
    }

    @Test
    fun `hien thong bao lay moc muon nhat khi nhieu moc cung qua han`() {
        val chon = NhacViec.chonMocDenHan(danhSach(), 1000L + gio + 60_000L)
        assertEquals("Rằm tháng 12", chon?.optString("tieuDe"))
    }

    @Test
    fun `hien thong bao tra null khi chua moc nao den han`() {
        assertNull(NhacViec.chonMocDenHan(danhSach(), 999L))
    }

    @Test
    fun `hien thong bao tra null khi moc da qua hon muoi hai gio`() {
        // Máy tắt nguồn vài ngày rồi bật lại: nhắc rằm tháng trước là vô nghĩa.
        assertNull(NhacViec.chonMocDenHan(listOf(moc(1000L, "Rằm tháng 11")), 1000L + 13 * gio))
    }

    @Test
    fun `boc tra danh sach rong khi du lieu hong hoac chua co`() {
        assertEquals(0, NhacViec.boc(null).size)
        assertEquals(0, NhacViec.boc("").size)
        assertEquals(0, NhacViec.boc("{khong phai JSON}").size)
    }

    @Test
    fun `boc doc dung so moc va giu thu tu`() {
        val danhSach = NhacViec.boc(
            """[{"khi":1,"tieuDe":"a"},{"khi":2,"tieuDe":"b"},{"khi":3,"tieuDe":"c"}]""",
        )
        assertEquals(3, danhSach.size)
        assertEquals("a", danhSach.first().optString("tieuDe"))
        assertEquals("c", danhSach.last().optString("tieuDe"))
    }
}
