/// Khối cài đặt nhắc việc trong màn Cài đặt.
///
/// Tách thành tệp riêng vì nó là khối duy nhất có luồng xin quyền hệ điều hành;
/// để chung sẽ làm `settings_view.dart` lẫn hai việc khác nhau.
library;

import 'package:material_ui/material_ui.dart';

import '../../services/calendar_service.dart';
import '../../services/nhac_viec.dart';
import '../../services/so_tay.dart';
import '../../settings/reminder_settings.dart';
import '../../theme/design_tokens.dart';

/// Khối "Nhắc việc" của màn Cài đặt.
class ReminderSection extends StatelessWidget {
  /// Tạo khối cài đặt nhắc việc.
  const ReminderSection({
    required this.settings,
    required this.service,
    required this.soTay,
    super.key,
  });

  /// Cài đặt nhắc việc.
  final ReminderSettings settings;

  /// Nguồn số liệu lịch, dùng để tính lại mốc nhắc sau mỗi thay đổi.
  final CalendarService service;

  /// Sổ tay ghi chú - nguồn mốc thứ hai.
  ///
  /// `MUST` truyền vào mọi lượt tính lại: hàm tính ghi đè **cả** danh sách
  /// mốc, nên quên nó ở đây là mỗi lần người dùng gạt một công tắc trong Cài
  /// đặt thì toàn bộ lời nhắc giỗ của họ biến mất.
  final SoTay soTay;

  /// Bật một loại nhắc: xin quyền trước, chỉ bật khi được đồng ý.
  Future<void> _bat(
    BuildContext context,
    Future<void> Function(bool) dat,
    bool value,
  ) async {
    if (value && !settings.coBat) {
      // Lần bật đầu tiên mới xin quyền. Xin lúc khởi động là làm phiền người
      // chưa cần tới tính năng này (`DESIGN_SYSTEM.md` mục 3).
      final bool duocPhep = await xinQuyenThongBao();
      if (!duocPhep) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Chưa bật được lời nhắc: hệ điều hành đang chặn thông báo của '
                'TsuLich. Vào Cài đặt của máy, mục Thông báo, để bật lại.',
              ),
            ),
          );
        }
        return;
      }
    }

    await dat(value);
    await _tinhLai();
  }

  /// Tính lại toàn bộ mốc nhắc và đẩy sang hệ điều hành.
  Future<void> _tinhLai() => capNhatNhacViec(
    service,
    loai: settings.loaiDangBat,
    baoTruoc: settings.baoTruoc,
    gio: settings.gio,
    phut: settings.phut,
    bayGio: DateTime.now(),
    ghiChu: soTay.danhSach,
  );

  String _nhanBaoTruoc(int ngay) => switch (ngay) {
    0 => 'Đúng hôm đó',
    1 => 'Trước một ngày',
    _ => 'Trước $ngay ngày',
  };

  String _nhanGio(int gio, int phut) =>
      '${gio.toString().padLeft(2, '0')}:${phut.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return ListenableBuilder(
      listenable: settings,
      builder: (BuildContext context, Widget? child) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SwitchListTile(
            value: settings.mungMot,
            onChanged: (bool v) => _bat(context, settings.setMungMot, v),
            title: const Text('Nhắc ngày mùng 1'),
          ),
          SwitchListTile(
            value: settings.ram,
            onChanged: (bool v) => _bat(context, settings.setRam, v),
            title: const Text('Nhắc ngày rằm'),
          ),
          SwitchListTile(
            value: settings.ngayLe,
            onChanged: (bool v) => _bat(context, settings.setNgayLe, v),
            title: const Text('Nhắc ngày lễ Việt Nam'),
          ),
          ListTile(
            enabled: settings.coBat,
            title: const Text('Báo trước'),
            subtitle: Text(_nhanBaoTruoc(settings.baoTruoc)),
            trailing: DropdownButton<int>(
              value: settings.baoTruoc,
              onChanged: settings.coBat
                  ? (int? chon) async {
                      if (chon == null) {
                        return;
                      }
                      await settings.setBaoTruoc(chon);
                      await _tinhLai();
                    }
                  : null,
              items: soNgayBaoTruocChonDuoc
                  .map(
                    (int ngay) => DropdownMenuItem<int>(
                      value: ngay,
                      child: Text(_nhanBaoTruoc(ngay)),
                    ),
                  )
                  .toList(),
            ),
          ),
          ListTile(
            enabled: settings.coBat,
            title: const Text('Giờ nhắc'),
            subtitle: Text(_nhanGio(settings.gio, settings.phut)),
            onTap: settings.coBat
                ? () async {
                    final TimeOfDay? chon = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: settings.gio,
                        minute: settings.phut,
                      ),
                    );
                    if (chon == null) {
                      return;
                    }
                    await settings.setGioPhut(chon.hour, chon.minute);
                    await _tinhLai();
                  }
                : null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.x4,
              Spacing.x1,
              Spacing.x4,
              Spacing.x2,
            ),
            child: Text(
              'Lời nhắc tính trong máy bạn và hiện bằng thông báo của hệ điều '
              'hành. Không có tài khoản, không gửi gì ra ngoài.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
