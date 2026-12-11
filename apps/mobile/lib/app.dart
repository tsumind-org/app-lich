/// Khung ứng dụng: chủ đề, chuỗi hiển thị, và ba tab điều hướng.
library;

import 'package:material_ui/material_ui.dart';

import 'features/calendar/month_view.dart';
import 'features/convert/convert_view.dart';
import 'features/settings/settings_view.dart';
import 'l10n/generated/chuoi_tsulich.dart';
import 'services/calendar_service.dart';
import 'settings/display_settings.dart';
import 'theme/app_theme.dart';

/// Ứng dụng TsuLich.
class TsuLichApp extends StatelessWidget {
  /// Tạo ứng dụng.
  const TsuLichApp({
    required this.service,
    required this.settings,
    required this.appVersion,
    super.key,
  });

  /// Nguồn số liệu lịch.
  final CalendarService service;

  /// Cài đặt hiển thị của người dùng.
  final DisplaySettings settings;

  /// Phiên bản app, hiện ở màn cài đặt.
  final String appVersion;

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
      home: HomeShell(
        service: service,
        settings: settings,
        appVersion: appVersion,
      ),
    );
  }
}

/// Khung ba tab: lịch tháng, đổi ngày, cài đặt.
class HomeShell extends StatefulWidget {
  /// Tạo khung điều hướng.
  const HomeShell({
    required this.service,
    required this.settings,
    required this.appVersion,
    super.key,
  });

  /// Nguồn số liệu lịch.
  final CalendarService service;

  /// Cài đặt hiển thị.
  final DisplaySettings settings;

  /// Phiên bản app.
  final String appVersion;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);

    final List<Widget> screens = <Widget>[
      MonthView(service: widget.service, settings: widget.settings),
      ConvertView(service: widget.service),
      SettingsView(settings: widget.settings, appVersion: widget.appVersion),
    ];

    return Scaffold(
      // `IndexedStack` giữ trạng thái của từng tab: đổi tab rồi quay lại không
      // phải tính lại cả tháng lịch.
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int value) => setState(() => _index = value),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: strings.tabMonth,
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
}
