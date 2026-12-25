/// Màn cài đặt: hiển thị, và thông tin về ứng dụng.
///
/// Không có mục đổi giao diện: giao diện đi theo hệ điều hành
/// (`PRODUCT_POLICY.md` mục 1). Không có mục tài khoản: sản phẩm không có tài
/// khoản (ADR-0008).
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../services/calendar_service.dart';
import '../../services/cong_phien_ban.dart';
import '../../services/so_tay.dart';
import '../../settings/display_settings.dart';
import '../../settings/reminder_settings.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/leave_app_dialog.dart';
import '../update/huy_hieu_cap_nhat.dart';
import 'reminder_section.dart';

/// Màn hình cài đặt.
class SettingsView extends StatelessWidget {
  /// Tạo màn cài đặt.
  const SettingsView({
    required this.settings,
    required this.reminders,
    required this.soTay,
    required this.service,
    required this.cong,
    super.key,
  });

  /// Cài đặt hiển thị của người dùng.
  final DisplaySettings settings;

  /// Cài đặt nhắc việc.
  final ReminderSettings reminders;

  /// Sổ tay ghi chú - nguồn mốc nhắc thứ hai.
  final SoTay soTay;

  /// Nguồn số liệu lịch, để tính lại mốc nhắc khi cài đặt đổi.
  final CalendarService service;

  /// Cổng phiên bản: phiên bản đang chạy và huy hiệu ở mục "Về ứng dụng".
  final CongPhienBan cong;

  Future<void> _moTrang(BuildContext context, String address) async {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (!await showLeaveAppDialog(context, address: address)) {
      return;
    }
    if (!await cong.cau.moLienKet('https://$address')) {
      messenger.showSnackBar(SnackBar(content: Text(strings.moLienKetLoi)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(strings.tabSettings)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (BuildContext context, Widget? child) => ListView(
          children: <Widget>[
            _GroupHeader(title: strings.settingsGroupDisplay),
            SwitchListTile(
              value: settings.showLunarDay,
              onChanged: settings.setShowLunarDay,
              title: Text(strings.settingsShowLunarDay),
            ),
            SwitchListTile(
              value: settings.showHolidayName,
              onChanged: settings.setShowHolidayName,
              title: Text(strings.settingsShowHolidayName),
            ),
            ListTile(
              title: Text(strings.settingsWeekStart),
              subtitle: Text(
                settings.weekStartsOnMonday
                    ? strings.weekdayMonday
                    : strings.weekdaySunday,
              ),
              trailing: SegmentedButton<bool>(
                segments: <ButtonSegment<bool>>[
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(strings.weekdayMonday),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text(strings.weekdaySunday),
                  ),
                ],
                selected: <bool>{settings.weekStartsOnMonday},
                onSelectionChanged: (Set<bool> chosen) =>
                    settings.setWeekStartsOnMonday(chosen.first),
                showSelectedIcon: false,
              ),
            ),
            const Divider(),
            const _GroupHeader(title: 'Nhắc việc'),
            ReminderSection(
              settings: reminders,
              service: service,
              soTay: soTay,
            ),
            const Divider(),
            _GroupHeader(title: strings.settingsGroupAbout),
            ListenableBuilder(
              listenable: cong,
              builder: (BuildContext context, Widget? _) => ListTile(
                title: Text(strings.settingsVersion),
                subtitle: Text(cong.phienBan),
                trailing: HuyHieuCapNhat(soBanCham: cong.soBanCham),
              ),
            ),
            ListTile(
              title: Text(strings.settingsPrivacy),
              subtitle: Text(strings.settingsPrivacySubtitle),
              trailing: const Icon(Icons.open_in_new, size: 18),
              // Trang của website sản phẩm có menu dẫn tới trang tải APK.
              onTap: () => _moTrang(
                context,
                cong.quaCuaHang ? 'tsumind.com/privacy/tsulich' : 'lich.tsumind.com/privacy',
              ),
            ),
            // Trang chủ có nút tải APK: bản Google Play không được dẫn tới đó.
            if (!cong.quaCuaHang)
              ListTile(
                title: Text(strings.settingsWebsite),
                subtitle: const Text('lich.tsumind.com'),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => _moTrang(context, 'lich.tsumind.com'),
              ),
            ListTile(
              title: Text(strings.settingsLicenses),
              subtitle: Text(strings.settingsLicensesSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'TsuLich',
                applicationVersion: cong.phienBan,
                applicationLegalese: '© 2026 TsuMIND',
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Spacing.x4),
              child: Text(
                'Thuộc hệ sinh thái TsuMIND. Không quảng cáo, không tài khoản, '
                'không thu thập dữ liệu.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiêu đề một nhóm cài đặt.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.x4,
        Spacing.x4,
        Spacing.x4,
        Spacing.x1,
      ),
      // KHÔNG viết hoa toàn bộ: dấu tiếng Việt bị cắt ở một số phông và trình
      // đọc màn hình đọc từng chữ cái (`ACCESSIBILITY.md` mục 6).
      child: Text(
        title,
        style: theme.textTheme.labelSmall?.copyWith(
          letterSpacing: 0.4,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
