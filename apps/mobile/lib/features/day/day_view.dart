/// Màn một ngày: xem chi tiết và đi tới ngày trước, ngày sau.
///
/// Màn lịch tháng cho thấy cả tháng; màn này cho thấy **một ngày thật rõ**, kèm
/// tuần trong năm và danh sách ngày lễ của chính ngày đó. Đây là màn người dùng
/// mở khi muốn biết "hôm nay là ngày gì".
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../models/calendar_day.dart';
import '../../services/calendar_service.dart';
import '../../services/so_tay.dart';
import '../../settings/reminder_settings.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/async_panel.dart';
import '../calendar/day_detail_card.dart';
import '../notes/so_tay_view.dart';

/// Màn hình một ngày.
class DayView extends StatefulWidget {
  /// Tạo màn một ngày.
  const DayView({
    required this.service,
    required this.soTay,
    required this.reminders,
    this.initialDate,
    super.key,
  });

  /// Nguồn số liệu lịch.
  final CalendarService service;

  /// Sổ tay ghi chú, mở bằng nút ở thanh trên.
  final SoTay soTay;

  /// Cài đặt nhắc việc, chuyển tiếp cho màn sổ tay.
  final ReminderSettings reminders;

  /// Ngày mở màn, mặc định là hôm nay. Chỉ test truyền vào để cố định đồng hồ.
  final DateTime? initialDate;

  @override
  State<DayView> createState() => _DayViewState();
}

class _DayViewState extends State<DayView> {
  late DateTime _current;
  SupportedYears? _supported;
  CalendarDay? _day;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final DateTime now = widget.initialDate ?? DateTime.now();
    _current = DateTime(now.year, now.month, now.day);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final SupportedYears supported =
          _supported ?? await widget.service.supportedYears();
      final CalendarDay day = await widget.service.dayInfo(_current);

      if (!mounted) {
        return;
      }
      setState(() {
        _supported = supported;
        _day = day;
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

  void _moveDay(int step) {
    final DateTime target = _current.add(Duration(days: step));
    final SupportedYears? supported = _supported;
    if (supported != null && !supported.contains(target.year)) {
      return;
    }

    setState(() => _current = target);
    _load();
  }

  void _goToToday() {
    final DateTime now = widget.initialDate ?? DateTime.now();
    setState(() => _current = DateTime(now.year, now.month, now.day));
    _load();
  }

  /// Số tuần trong năm theo ISO 8601, cách lịch in Việt Nam vẫn dùng.
  int _isoWeekNumber(DateTime date) {
    // Thứ năm của tuần chứa `date` luôn nằm trong năm ISO của tuần đó.
    final DateTime thursday = date.add(Duration(days: 4 - date.weekday));
    final int dayOfYear = thursday.difference(DateTime(thursday.year)).inDays + 1;
    return ((dayOfYear - 1) / 7).floor() + 1;
  }

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ThemeData theme = Theme.of(context);
    final CalendarDay? day = _day;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.shortDate(_current.day, _current.month),
        ),
        // Cùng ô `leading` như màn Lịch tháng: nút sổ tay ở hai màn `MUST` nằm
        // một chỗ, nếu không người dùng phải tìm lại mỗi lần đổi tab.
        leading: IconButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (BuildContext context) => SoTayView(
                soTay: widget.soTay,
                service: widget.service,
                reminders: widget.reminders,
                ngayMoMan: _current,
              ),
            ),
          ),
          icon: const Icon(Icons.menu_book_outlined),
          tooltip: strings.soTayTieuDe,
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () => _moveDay(-1),
            icon: const Icon(Icons.chevron_left),
            tooltip: strings.previousDay,
          ),
          IconButton(
            onPressed: _goToToday,
            icon: const Icon(Icons.today_outlined),
            tooltip: strings.goToToday,
          ),
          IconButton(
            onPressed: () => _moveDay(1),
            icon: const Icon(Icons.chevron_right),
            tooltip: strings.nextDay,
          ),
        ],
      ),
      body: AsyncPanel(
        loading: _loading,
        error: _error,
        onRetry: _load,
        child: day == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.all(Spacing.x4),
                children: <Widget>[
                  DayDetailCard(day: day),
                  const SizedBox(height: Spacing.x4),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Spacing.x4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(strings.labelWeek, style: theme.textTheme.bodySmall),
                          Text(
                            '${_isoWeekNumber(_current)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
