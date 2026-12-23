/// Màn sổ tay: danh sách ghi chú người dùng tự tạo.
///
/// Mở bằng nút ở thanh trên của màn Hôm nay và màn Lịch tháng, không chiếm một
/// tab: thanh dưới đã có năm tab, mà Material 3 khuyến nghị 3 tới 5.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../models/ghi_chu.dart';
import '../../services/calendar_service.dart';
import '../../services/nhac_viec.dart';
import '../../services/so_tay.dart';
import '../../settings/reminder_settings.dart';
import '../../theme/design_tokens.dart';
import 'ghi_chu_sua_view.dart';

/// Màn hình sổ tay.
class SoTayView extends StatefulWidget {
  /// Tạo màn sổ tay.
  const SoTayView({
    required this.soTay,
    required this.service,
    required this.reminders,
    this.ngayMoMan,
    super.key,
  });

  /// Nguồn ghi chú.
  final SoTay soTay;

  /// Lõi lịch, dùng để tra ngày âm cho ngày neo lúc thêm hoặc sửa.
  final CalendarService service;

  /// Cài đặt nhắc việc của P6.
  ///
  /// Cần ở đây vì phép tính lại mốc ghi đè **cả** danh sách: tính lại mà chỉ
  /// đưa ghi chú vào thì lời nhắc mùng 1, rằm và ngày lễ của người dùng bị xoá
  /// sạch ngay lần đầu họ lưu một ghi chú.
  final ReminderSettings reminders;

  /// Ngày gợi ý khi thêm ghi chú mới. Mặc định là hôm nay.
  final DateTime? ngayMoMan;

  @override
  State<SoTayView> createState() => _SoTayViewState();
}

class _SoTayViewState extends State<SoTayView> {
  @override
  void initState() {
    super.initState();
    widget.soTay.addListener(_veLai);
    if (!widget.soTay.daNap) {
      widget.soTay.nap();
    }
  }

  @override
  void dispose() {
    widget.soTay.removeListener(_veLai);
    super.dispose();
  }

  void _veLai() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _them() async {
    // Màn sửa luôn trả `KetQuaSua`, kể cả ở luồng thêm mới. Khai `push<GhiChu>`
    // ở đây thì giá trị pop không khớp kiểu và bị bỏ im lặng - ghi chú vừa gõ
    // biến mất mà không có một dòng lỗi nào.
    final KetQuaSua? ketQua = await Navigator.of(context).push<KetQuaSua>(
      MaterialPageRoute<KetQuaSua>(
        builder: (BuildContext context) => GhiChuSuaView(
          service: widget.service,
          soTay: widget.soTay,
          ngayGoiY: widget.ngayMoMan ?? DateTime.now(),
        ),
      ),
    );
    final GhiChu? moi = ketQua?.ghiChu;
    if (moi != null) {
      await widget.soTay.them(moi);
      await _sauKhiDoi(moi.nhac);
    }
  }

  Future<void> _sua(GhiChu ghiChu) async {
    final KetQuaSua? ketQua = await Navigator.of(context).push<KetQuaSua>(
      MaterialPageRoute<KetQuaSua>(
        builder: (BuildContext context) => GhiChuSuaView(
          service: widget.service,
          soTay: widget.soTay,
          dangSua: ghiChu,
        ),
      ),
    );
    if (ketQua == null) {
      return;
    }
    if (ketQua.xoa) {
      await widget.soTay.xoa(ghiChu.id);
      await _sauKhiDoi(false);
    } else if (ketQua.ghiChu != null) {
      await widget.soTay.capNhat(ketQua.ghiChu!);
      await _sauKhiDoi(ketQua.ghiChu!.nhac);
    }
  }

  /// Xin quyền thông báo nếu cần, rồi tính lại toàn bộ mốc nhắc.
  ///
  /// Tính lại ở đây chứ không đợi lần mở app sau: người dùng vừa đặt lời nhắc
  /// thì nó phải nổ được ngay, kể cả khi họ không mở lại app lần nào nữa.
  Future<void> _sauKhiDoi(bool canQuyen) async {
    if (canQuyen) {
      final bool duocPhep = await xinQuyenThongBao();
      if (!duocPhep && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ChuoiTsuLich.of(context).soTayThieuQuyen)),
        );
      }
    }

    await capNhatNhacViec(
      widget.service,
      loai: widget.reminders.loaiDangBat,
      baoTruoc: widget.reminders.baoTruoc,
      gio: widget.reminders.gio,
      phut: widget.reminders.phut,
      bayGio: DateTime.now(),
      ghiChu: widget.soTay.danhSach,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final String? loi = widget.soTay.loi;
    final List<GhiChu> danhSach = widget.soTay.danhSach;

    return Scaffold(
      appBar: AppBar(title: Text(strings.soTayTieuDe)),
      floatingActionButton: FloatingActionButton(
        onPressed: _them,
        tooltip: strings.soTayThem,
        child: const Icon(Icons.add),
      ),
      body: ListView(
        // `MediaQuery.viewPaddingOf(...).bottom` chứ không phải `Spacing` cố
        // định: hai màn này không có thanh điều hướng của app ở đáy, nên
        // `Scaffold` không tự chừa chỗ và nút Lưu nằm lọt dưới thanh điều
        // hướng của hệ. Thấy trên giả lập Android 36, thanh ba nút.
        padding: EdgeInsets.fromLTRB(
          Spacing.x4,
          Spacing.x4,
          Spacing.x4,
          Spacing.x4 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: <Widget>[
          if (loi != null) ...<Widget>[
            _KhoHongCard(loi: loi, onBatDauLai: widget.soTay.batDauLai),
            const SizedBox(height: Spacing.x4),
          ],
          if (danhSach.isEmpty && loi == null)
            _SoTayTrong(strings: strings)
          else
            for (final GhiChu g in danhSach) ...<Widget>[
              _GhiChuTile(ghiChu: g, onTap: () => _sua(g)),
              const SizedBox(height: Spacing.x2),
            ],
        ],
      ),
    );
  }
}

/// Khối báo kho hỏng.
///
/// `MUST` nói thẳng là dữ liệu cũ mất rồi. Hiện một sổ tay trống trơn ở ca này
/// là để người dùng tự nghĩ rằng họ chưa từng ghi gì - sai lệch nặng hơn nhiều
/// so với một dòng báo lỗi khó nghe.
class _KhoHongCard extends StatelessWidget {
  const _KhoHongCard({required this.loi, required this.onBatDauLai});

  final String loi;
  final Future<void> Function() onBatDauLai;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.lock_outline, color: theme.colorScheme.error),
                const SizedBox(width: Spacing.x2),
                Expanded(
                  child: Text(
                    strings.soTayKhoHongTieuDe,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.x2),
            Text(strings.soTayKhoHongGiaiThich, style: theme.textTheme.bodyMedium),
            const SizedBox(height: Spacing.x2),
            Text(loi, style: theme.textTheme.bodySmall),
            const SizedBox(height: Spacing.x3),
            OutlinedButton(
              onPressed: onBatDauLai,
              child: Text(strings.soTayBatDauLai),
            ),
          ],
        ),
      ),
    );
  }
}

/// Màn trống: nói rõ làm gì tiếp, và nói luôn ghi chú nằm ở đâu.
class _SoTayTrong extends StatelessWidget {
  const _SoTayTrong({required this.strings});

  final ChuoiTsuLich strings;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.x8),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.menu_book_outlined,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: Spacing.x3),
          Text(strings.soTayTrong, style: theme.textTheme.titleMedium),
          const SizedBox(height: Spacing.x2),
          Text(
            strings.soTayTrongGoiY,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Một dòng ghi chú trong danh sách.
class _GhiChuTile extends StatelessWidget {
  const _GhiChuTile({required this.ghiChu, required this.onTap});

  final GhiChu ghiChu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);

    final String ngay =
        '${ghiChu.ngayDuong}/${ghiChu.thangDuong}/${ghiChu.namDuong}';
    final String am = strings.soTayAmLich(ghiChu.ngayAm, ghiChu.thangAm);
    final String lap = switch (ghiChu.kieuLap) {
      KieuLap.khongLap => '',
      KieuLap.hangNamAm => ' - ${strings.soTayLapAm}',
      KieuLap.hangNamDuong => ' - ${strings.soTayLapDuong}',
    };

    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(ghiChu.tieuDe, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '$ngay ($am)$lap',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall,
        ),
        trailing: ghiChu.nhac
            ? Icon(
                Icons.notifications_active_outlined,
                color: theme.colorScheme.primary,
              )
            : null,
      ),
    );
  }
}
