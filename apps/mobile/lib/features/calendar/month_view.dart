/// Màn lịch tháng: lưới bảy cột, bấm một ngày để xem chi tiết.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../models/calendar_day.dart';
import '../../services/calendar_service.dart';
import '../../services/so_tay.dart';
import '../../settings/display_settings.dart';
import '../../settings/reminder_settings.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/async_panel.dart';
import '../notes/so_tay_view.dart';
import 'day_detail_card.dart';
import 'month_grid.dart';

/// Màn hình lịch tháng.
class MonthView extends StatefulWidget {
  /// Tạo màn lịch tháng.
  const MonthView({
    required this.service,
    required this.settings,
    required this.soTay,
    required this.reminders,
    this.initialDate,
    super.key,
  });

  /// Nguồn số liệu lịch.
  final CalendarService service;

  /// Cài đặt hiển thị của người dùng.
  final DisplaySettings settings;

  /// Sổ tay ghi chú, để chấm dấu lên ô ngày có ghi chú.
  final SoTay soTay;

  /// Cài đặt nhắc việc, chuyển tiếp cho màn sổ tay.
  final ReminderSettings reminders;

  /// Ngày mở màn, mặc định là hôm nay. Chỉ test truyền vào để cố định đồng hồ.
  final DateTime? initialDate;

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  late DateTime _anchor;
  late DateTime _selected;
  SupportedYears? _supported;
  List<CalendarDay>? _days;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final DateTime now = widget.initialDate ?? DateTime.now();
    _anchor = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
    widget.settings.addListener(_onSettingsChanged);
    // Sổ tay nạp sau khung hình đầu (`main.dart`), nên lưới `MUST` nghe nó:
    // không nghe thì chấm ghi chú chỉ xuất hiện ở lần vẽ lại kế tiếp vì một lý
    // do khác, tức gần như không bao giờ.
    widget.soTay.addListener(_onSettingsChanged);
    _load();
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettingsChanged);
    widget.soTay.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final SupportedYears supported =
          _supported ?? await widget.service.supportedYears();
      final List<CalendarDay> days = await widget.service.monthInfo(
        _anchor.year,
        _anchor.month,
      );

      if (!mounted) {
        return;
      }
      setState(() {
        _supported = supported;
        _days = days;
        _loading = false;
      });
    } on CalendarException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  void _moveMonth(int step) {
    final DateTime target = DateTime(_anchor.year, _anchor.month + step);
    final SupportedYears? supported = _supported;
    if (supported != null && !supported.contains(target.year)) {
      return;
    }

    setState(() {
      _anchor = target;
      // Giữ nguyên số ngày khi đi sang tháng khác, nhưng không vượt số ngày của
      // tháng đó: 31/01 sang tháng 2 phải thành 28 hoặc 29.
      _selected = DateTime(target.year, target.month, 1);
    });
    _load();
  }

  void _goToToday() {
    final DateTime now = widget.initialDate ?? DateTime.now();
    setState(() {
      _anchor = DateTime(now.year, now.month);
      _selected = DateTime(now.year, now.month, now.day);
    });
    _load();
  }

  void _select(CalendarDay day) {
    setState(() => _selected = day.asDateTime);
  }

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final List<CalendarDay>? days = _days;
    final SupportedYears? supported = _supported;
    final bool canGoBack =
        supported == null || supported.contains(_anchor.year - 1) || _anchor.month > 1;
    final bool canGoForward =
        supported == null || supported.contains(_anchor.year + 1) || _anchor.month < 12;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.monthTitle(_anchor.month, _anchor.year)),
        // Nút sổ tay nằm ở ô `leading` chứ không phải trong `actions`: ba nút
        // điều hướng tháng đã chiếm hết phần phải, thêm nút thứ tư vào đó làm
        // tiêu đề bị cắt thành "Tháng 12 năm 20...". Đo trên giả lập 1080x2400.
        leading: IconButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (BuildContext context) => SoTayView(
                soTay: widget.soTay,
                service: widget.service,
                reminders: widget.reminders,
                ngayMoMan: _selected,
              ),
            ),
          ),
          icon: const Icon(Icons.menu_book_outlined),
          tooltip: strings.soTayTieuDe,
        ),
        actions: <Widget>[
          IconButton(
            onPressed: canGoBack ? () => _moveMonth(-1) : null,
            icon: const Icon(Icons.chevron_left),
            tooltip: strings.previousMonth,
          ),
          IconButton(
            onPressed: _goToToday,
            icon: const Icon(Icons.today_outlined),
            tooltip: strings.goToToday,
          ),
          IconButton(
            onPressed: canGoForward ? () => _moveMonth(1) : null,
            icon: const Icon(Icons.chevron_right),
            tooltip: strings.nextMonth,
          ),
        ],
      ),
      body: AsyncPanel(
        loading: _loading,
        error: _error,
        onRetry: _load,
        child: days == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.all(Spacing.x4),
                children: <Widget>[
                  MonthGrid(
                    days: days,
                    selected: _selected,
                    today: widget.initialDate ?? DateTime.now(),
                    weekStartsOnMonday: widget.settings.weekStartsOnMonday,
                    showLunarDay: widget.settings.showLunarDay,
                    showHolidayName: widget.settings.showHolidayName,
                    ngayCoGhiChu: widget.soTay.ngayCoGhiChu(
                      _anchor.year,
                      _anchor.month,
                    ),
                    onSelect: _select,
                  ),
                  const SizedBox(height: Spacing.x4),
                  DayDetailCard(day: _dayFor(_selected, days)),
                  if (supported != null) ...<Widget>[
                    const SizedBox(height: Spacing.x4),
                    Text(
                      strings.supportedRange(supported.minYear, supported.maxYear),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  /// Ngày đang chọn trong danh sách, hoặc ngày đầu tháng nếu không thấy.
  CalendarDay _dayFor(DateTime date, List<CalendarDay> days) {
    for (final CalendarDay day in days) {
      if (day.solarDay == date.day) {
        return day;
      }
    }
    return days.first;
  }
}
