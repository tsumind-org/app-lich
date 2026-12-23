/// Khung ứng dụng: chủ đề, chuỗi hiển thị, và ba tab điều hướng.
library;

import 'package:material_ui/material_ui.dart';

import 'features/calendar/month_view.dart';
import 'features/convert/convert_view.dart';
import 'features/day/day_view.dart';
import 'features/settings/settings_view.dart';
import 'features/update/khoa_cap_nhat.dart';
import 'features/year/year_view.dart';
import 'l10n/generated/chuoi_tsulich.dart';
import 'services/calendar_service.dart';
import 'services/cong_phien_ban.dart';
import 'services/so_tay.dart';
import 'settings/display_settings.dart';
import 'settings/reminder_settings.dart';
import 'theme/app_theme.dart';

/// Ứng dụng TsuLich.
class TsuLichApp extends StatelessWidget {
  /// Tạo ứng dụng.
  const TsuLichApp({
    required this.service,
    required this.settings,
    required this.reminders,
    required this.soTay,
    required this.cong,
    this.tabDau = HomeShell.tabMacDinh,
    super.key,
  });

  /// Nguồn số liệu lịch.
  final CalendarService service;

  /// Cài đặt hiển thị của người dùng.
  final DisplaySettings settings;

  /// Cài đặt nhắc việc.
  final ReminderSettings reminders;

  /// Sổ tay ghi chú của người dùng.
  final SoTay soTay;

  /// Cổng phiên bản: modal khoá, huy hiệu, và phiên bản đang chạy.
  final CongPhienBan cong;

  /// Tab mở đầu; khác mặc định khi app vừa mở lại sau cập nhật.
  final int tabDau;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (BuildContext context) => ChuoiTsuLich.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Giao diện đi theo hệ điều hành; app không có nút đổi giao diện riêng
      // (`PRODUCT_POLICY.md` mục 1).
      themeMode: ThemeMode.system,
      // Một locale duy nhất: sản phẩm chỉ làm tiếng Việt và KHÔNG dò ngôn ngữ
      // hệ thống (ADR-0021).
      locale: const Locale('vi'),
      supportedLocales: ChuoiTsuLich.supportedLocales,
      // `GlobalMaterialLocalizations.delegates` của `material_ui` đã gồm cả ba
      // bộ chuỗi của Flutter; nhập thêm `flutter_localizations` sẽ trùng tên.
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        ChuoiTsuLich.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (BuildContext context, Widget? child) =>
          LopKhoaCapNhat(cong: cong, child: child!),
      home: HomeShell(
        service: service,
        settings: settings,
        reminders: reminders,
        soTay: soTay,
        cong: cong,
        tabDau: tabDau,
      ),
    );
  }
}

/// Khung năm tab: hôm nay, lịch tháng, năm, đổi ngày, cài đặt.
class HomeShell extends StatefulWidget {
  /// Tạo khung điều hướng.
  const HomeShell({
    required this.service,
    required this.settings,
    required this.reminders,
    required this.soTay,
    required this.cong,
    this.tabDau = tabMacDinh,
    super.key,
  });

  /// Mở app vào tab lịch tháng - màn người dùng mở nhiều nhất.
  static const int tabMacDinh = 1;

  /// Nguồn số liệu lịch.
  final CalendarService service;

  /// Cài đặt hiển thị.
  final DisplaySettings settings;

  /// Cài đặt nhắc việc.
  final ReminderSettings reminders;

  /// Sổ tay ghi chú.
  final SoTay soTay;

  /// Cổng phiên bản.
  final CongPhienBan cong;

  /// Tab mở đầu.
  final int tabDau;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const int _soTab = 5;

  late int _index = widget.tabDau.clamp(0, _soTab - 1);

  @override
  void initState() {
    super.initState();
    widget.cong.tabDangMo = _index;
  }

  /// Những tab người dùng đã từng mở.
  ///
  /// `IndexedStack` dựng **mọi** con của nó ngay lần đầu, nên nếu đưa cả năm màn
  /// vào thì cả năm cùng gọi lõi lịch lúc mở app - ngân sách khởi động nguội là
  /// 1,5 giây (`LANGUAGE_SELECTION.md` mục 5.1). Danh sách này giữ cho mỗi màn
  /// chỉ được dựng khi người dùng mở nó lần đầu, mà vẫn giữ trạng thái sau đó.
  late final Set<int> _visited = <int>{_index};

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: List<Widget>.generate(
          _soTab,
          (int index) => _visited.contains(index)
              ? _buildScreen(index)
              : const SizedBox.shrink(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int value) => setState(() {
          _index = value;
          widget.cong.tabDangMo = value;
          _visited.add(value);
        }),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today),
            label: strings.tabDay,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: strings.tabMonth,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_view_month_outlined),
            selectedIcon: const Icon(Icons.calendar_view_month),
            label: strings.tabYear,
          ),
          NavigationDestination(
            icon: const Icon(Icons.swap_horiz_outlined),
            selectedIcon: const Icon(Icons.swap_horiz),
            label: strings.tabConvert,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: strings.tabSettings,
          ),
        ],
      ),
    );
  }

  /// Dựng màn của một tab.
  Widget _buildScreen(int index) {
    switch (index) {
      case 0:
        return DayView(
          service: widget.service,
          soTay: widget.soTay,
          reminders: widget.reminders,
        );
      case 1:
        return MonthView(
          service: widget.service,
          settings: widget.settings,
          soTay: widget.soTay,
          reminders: widget.reminders,
        );
      case 2:
        return YearView(service: widget.service);
      case 3:
        return ConvertView(service: widget.service);
      default:
        return SettingsView(
          settings: widget.settings,
          reminders: widget.reminders,
          soTay: widget.soTay,
          service: widget.service,
          cong: widget.cong,
        );
    }
  }
}
