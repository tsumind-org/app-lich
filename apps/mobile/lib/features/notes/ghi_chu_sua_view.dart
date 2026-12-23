/// Màn thêm và sửa một ghi chú.
///
/// Ngày âm của ngày neo **không** tính ở đây: màn này hỏi lõi lịch
/// (`CalendarService.dayInfo`) rồi chép kết quả vào ghi chú. Tệp này
/// `MUST NOT` chứa một dòng tính lịch nào (`AGENTS.md` mục B.5).
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../models/calendar_day.dart';
import '../../models/ghi_chu.dart';
import '../../services/calendar_service.dart';
import '../../services/so_tay.dart';
import '../../settings/reminder_settings.dart';
import '../../theme/design_tokens.dart';

/// Kết quả màn sửa trả về: ghi chú mới, hoặc yêu cầu xoá.
class KetQuaSua {
  /// Người dùng bấm lưu.
  const KetQuaSua.luu(this.ghiChu) : xoa = false;

  /// Người dùng bấm xoá.
  const KetQuaSua.xoaDi() : ghiChu = null, xoa = true;

  /// Ghi chú sau khi sửa, hoặc `null` khi đây là yêu cầu xoá.
  final GhiChu? ghiChu;

  /// Có phải yêu cầu xoá không.
  final bool xoa;
}

/// Màn hình thêm hoặc sửa ghi chú.
class GhiChuSuaView extends StatefulWidget {
  /// Tạo màn thêm mới với ngày gợi ý, hoặc màn sửa [dangSua].
  const GhiChuSuaView({
    required this.service,
    this.soTay,
    this.dangSua,
    this.ngayGoiY,
    super.key,
  });

  /// Lõi lịch, dùng để tra ngày âm của ngày neo.
  final CalendarService service;

  /// Sổ tay nhận bản nháp khi app phải đóng giữa chừng để cập nhật.
  final SoTay? soTay;

  /// Ghi chú đang sửa; `null` nghĩa là thêm mới.
  final GhiChu? dangSua;

  /// Ngày gợi ý khi thêm mới.
  final DateTime? ngayGoiY;

  @override
  State<GhiChuSuaView> createState() => _GhiChuSuaViewState();
}

class _GhiChuSuaViewState extends State<GhiChuSuaView> {
  late final TextEditingController _tieuDe;
  late final TextEditingController _noiDung;

  late DateTime _ngay;
  late KieuLap _kieuLap;
  late bool _nhac;
  late int _baoTruoc;
  late int _gio;
  late int _phut;

  /// Ngày âm của ngày neo, do lõi trả về. `null` khi chưa tra xong.
  CalendarDay? _ngayAm;

  /// Lỗi của lõi khi tra ngày neo, ví dụ ngày ngoài dải 1900-2100.
  String? _loiLoi;

  bool _thieuTieuDe = false;

  /// Cố định cho cả lượt mở màn: lưu nháp rồi bấm Lưu không được ra hai ghi chú.
  late final String _id =
      widget.dangSua?.id ?? 'gc-${DateTime.now().microsecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();
    widget.soTay?.banNhap = _banNhap;
    final GhiChu? cu = widget.dangSua;
    _tieuDe = TextEditingController(text: cu?.tieuDe ?? '');
    _noiDung = TextEditingController(text: cu?.noiDung ?? '');
    _ngay = cu?.ngayNeo ?? _chiNgay(widget.ngayGoiY ?? DateTime.now());
    _kieuLap = cu?.kieuLap ?? KieuLap.khongLap;
    _nhac = cu?.nhac ?? false;
    _baoTruoc = cu?.baoTruoc ?? 0;
    _gio = cu?.gio ?? 7;
    _phut = cu?.phut ?? 0;
    _traNgayAm();
  }

  @override
  void dispose() {
    // Màn này có thể đóng sau khi màn sửa kế tiếp đã đặt hàm của nó.
    if (widget.soTay?.banNhap == _banNhap) {
      widget.soTay?.banNhap = null;
    }
    _tieuDe.dispose();
    _noiDung.dispose();
    super.dispose();
  }

  static DateTime _chiNgay(DateTime t) => DateTime(t.year, t.month, t.day);

  Future<void> _traNgayAm() async {
    try {
      final CalendarDay ngay = await widget.service.dayInfo(_ngay);
      if (!mounted) {
        return;
      }
      setState(() {
        _ngayAm = ngay;
        _loiLoi = null;
      });
    } on CalendarException catch (loi) {
      if (!mounted) {
        return;
      }
      setState(() {
        _ngayAm = null;
        _loiLoi = loi.message;
      });
    }
  }

  Future<void> _chonNgay() async {
    final DateTime? chon = await showDatePicker(
      context: context,
      initialDate: _ngay,
      // Dải của lõi lịch là 1900-2100; cho chọn ngoài dải chỉ để lõi ném lỗi
      // ngay sau đó là bắt người dùng đoán.
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (chon == null) {
      return;
    }
    setState(() => _ngay = _chiNgay(chon));
    await _traNgayAm();
  }

  Future<void> _chonGio() async {
    final TimeOfDay? chon = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _gio, minute: _phut),
    );
    if (chon == null) {
      return;
    }
    setState(() {
      _gio = chon.hour;
      _phut = chon.minute;
    });
  }

  void _luu() {
    final String tieuDe = _tieuDe.text.trim();
    if (tieuDe.isEmpty) {
      setState(() => _thieuTieuDe = true);
      return;
    }
    Navigator.of(context).pop<KetQuaSua>(KetQuaSua.luu(_dung(tieuDe)));
  }

  /// Bản nháp cho [SoTay.luuBanNhap]. Thiếu tiêu đề thì mượn dòng đầu nội dung.
  GhiChu? _banNhap() {
    final String tieuDe = _tieuDe.text.trim();
    final String noiDung = _noiDung.text.trim();
    if (tieuDe.isEmpty && noiDung.isEmpty) {
      return null;
    }
    return _dung(tieuDe.isEmpty ? noiDung.split('\n').first.trim() : tieuDe);
  }

  GhiChu _dung(String tieuDe) {
    final CalendarDay? am = _ngayAm;
    final GhiChu? cu = widget.dangSua;
    final DateTime bayGio = DateTime.now();

    return GhiChu(
      id: _id,
      tieuDe: tieuDe.length > GhiChu.toiDaTieuDe
          ? tieuDe.substring(0, GhiChu.toiDaTieuDe)
          : tieuDe,
      noiDung: _noiDung.text.length > GhiChu.toiDaNoiDung
          ? _noiDung.text.substring(0, GhiChu.toiDaNoiDung)
          : _noiDung.text,
      namDuong: _ngay.year,
      thangDuong: _ngay.month,
      ngayDuong: _ngay.day,
      // Lõi chưa trả lời được (ngoài dải, hoặc lỗi) thì giữ nguyên ngày âm cũ
      // nếu đang sửa. KHÔNG bịa một ngày âm mặc định: một ghi chú giỗ mang
      // ngày âm sai còn tệ hơn một ghi chú không lặp được.
      thangAm: am?.lunarMonth ?? cu?.thangAm ?? 1,
      ngayAm: am?.lunarDay ?? cu?.ngayAm ?? 1,
      amNhuan: am?.lunarLeap ?? cu?.amNhuan ?? false,
      kieuLap: _kieuLap,
      nhac: _nhac,
      baoTruoc: _baoTruoc,
      gio: _gio,
      phut: _phut,
      taoLuc: cu?.taoLuc ?? bayGio,
      suaLuc: bayGio,
    );
  }

  Future<void> _xoa() async {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final bool? dongY = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(strings.soTayXoa),
        content: Text(strings.soTayXoaHoi),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.soTayHuy),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.soTayXoa),
          ),
        ],
      ),
    );
    if (dongY == true && mounted) {
      Navigator.of(context).pop<KetQuaSua>(const KetQuaSua.xoaDi());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ThemeData theme = Theme.of(context);
    final CalendarDay? am = _ngayAm;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dangSua == null ? strings.soTayThem : strings.soTaySua),
        actions: <Widget>[
          if (widget.dangSua != null)
            IconButton(
              onPressed: _xoa,
              icon: const Icon(Icons.delete_outline),
              tooltip: strings.soTayXoa,
            ),
        ],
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
          TextField(
            controller: _tieuDe,
            maxLength: GhiChu.toiDaTieuDe,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: strings.soTayNhanTieuDe,
              errorText: _thieuTieuDe ? strings.soTayThieuTieuDe : null,
            ),
            onChanged: (String _) {
              if (_thieuTieuDe) {
                setState(() => _thieuTieuDe = false);
              }
            },
          ),
          const SizedBox(height: Spacing.x3),
          TextField(
            controller: _noiDung,
            maxLength: GhiChu.toiDaNoiDung,
            maxLines: 5,
            decoration: InputDecoration(labelText: strings.soTayNhanNoiDung),
          ),
          const SizedBox(height: Spacing.x4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: Text(strings.soTayNhanNgay),
            subtitle: Text(
              _loiLoi ??
                  (am == null
                      ? '${_ngay.day}/${_ngay.month}/${_ngay.year}'
                      : '${_ngay.day}/${_ngay.month}/${_ngay.year}'
                            ' (${strings.soTayAmLich(am.lunarDay, am.lunarMonth)})'),
              style: _loiLoi == null
                  ? null
                  : theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _chonNgay,
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.x2),
            child: Text(strings.soTayNhanLap, style: theme.textTheme.titleMedium),
          ),
          // `RadioGroup` thay cho `groupValue`/`onChanged` trên từng ô: hai
          // tham số đó đã ngừng dùng sau Flutter 3.32, mà cổng CI chạy
          // `analyze --fatal-infos` nên một cảnh báo ngừng dùng cũng làm đỏ.
          RadioGroup<KieuLap>(
            groupValue: _kieuLap,
            onChanged: (KieuLap? chon) {
              if (chon != null) {
                setState(() => _kieuLap = chon);
              }
            },
            child: Column(
              children: <Widget>[
                for (final KieuLap k in KieuLap.values)
                  RadioListTile<KieuLap>(
                    contentPadding: EdgeInsets.zero,
                    value: k,
                    title: Text(_nhanLap(strings, k)),
                  ),
              ],
            ),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _nhac,
            title: Text(strings.soTayNhac),
            onChanged: (bool bat) => setState(() => _nhac = bat),
          ),
          if (_nhac) ...<Widget>[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule_outlined),
              title: Text(strings.soTayGioNhac),
              subtitle: Text(
                '${_gio.toString().padLeft(2, '0')}:${_phut.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _chonGio,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.alarm_outlined),
              title: Text(strings.soTayBaoTruoc),
              trailing: DropdownButton<int>(
                value: _baoTruoc,
                onChanged: (int? chon) {
                  if (chon != null) {
                    setState(() => _baoTruoc = chon);
                  }
                },
                items: <DropdownMenuItem<int>>[
                  for (final int n in soNgayBaoTruocChonDuoc)
                    DropdownMenuItem<int>(
                      value: n,
                      child: Text(_nhanBaoTruoc(strings, n)),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Spacing.x6),
          FilledButton(onPressed: _luu, child: Text(strings.soTayLuu)),
        ],
      ),
    );
  }

  String _nhanBaoTruoc(ChuoiTsuLich strings, int ngay) =>
      ngay == 0 ? strings.soTayBaoTruocDung : strings.soTayBaoTruocNgay(ngay);

  String _nhanLap(ChuoiTsuLich strings, KieuLap kieuLap) => switch (kieuLap) {
    KieuLap.khongLap => strings.soTayLapKhong,
    KieuLap.hangNamAm => strings.soTayLapAm,
    KieuLap.hangNamDuong => strings.soTayLapDuong,
  };
}
