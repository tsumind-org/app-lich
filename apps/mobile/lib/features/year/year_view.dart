/// Màn một năm: tóm tắt năm âm, 24 tiết khí, và ngày lễ trong năm.
///
/// Đây là màn trả lời những câu hỏi về cả năm: năm nay nhuận tháng nào, Tết rơi
/// vào ngày nào, tiết khí nào bắt đầu lúc nào.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../models/calendar_day.dart';
import '../../services/calendar_service.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/async_panel.dart';

/// Màn hình một năm.
class YearView extends StatefulWidget {
  /// Tạo màn một năm.
  const YearView({required this.service, this.initialDate, super.key});

  /// Nguồn số liệu lịch.
  final CalendarService service;

  /// Năm mở màn, mặc định là năm nay. Chỉ test truyền vào để cố định đồng hồ.
  final DateTime? initialDate;

  @override
  State<YearView> createState() => _YearViewState();
}

class _YearViewState extends State<YearView> {
  late int _year;
  SupportedYears? _supported;
  LunarYearSummary? _summary;
  List<SolarTermDay>? _terms;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _year = (widget.initialDate ?? DateTime.now()).year;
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
      final LunarYearSummary summary = await widget.service.lunarYearInfo(_year);
      final List<SolarTermDay> terms = await widget.service.solarTermDays(_year);

      if (!mounted) {
        return;
      }
      setState(() {
        _supported = supported;
        _summary = summary;
        _terms = terms;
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

  void _moveYear(int step) {
    final int target = _year + step;
    final SupportedYears? supported = _supported;
    if (supported != null && !supported.contains(target)) {
      return;
    }

    setState(() => _year = target);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ThemeData theme = Theme.of(context);
    final LunarYearSummary? summary = _summary;
    final List<SolarTermDay> terms = _terms ?? const <SolarTermDay>[];
    final SupportedYears? supported = _supported;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.yearTitle(_year)),
        actions: <Widget>[
          IconButton(
            onPressed: supported == null || supported.contains(_year - 1)
                ? () => _moveYear(-1)
                : null,
            icon: const Icon(Icons.chevron_left),
            tooltip: strings.previousYear,
          ),
          IconButton(
            onPressed: supported == null || supported.contains(_year + 1)
                ? () => _moveYear(1)
                : null,
            icon: const Icon(Icons.chevron_right),
            tooltip: strings.nextYear,
          ),
        ],
      ),
      body: AsyncPanel(
        loading: _loading,
        error: _error,
        onRetry: _load,
        child: summary == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.all(Spacing.x4),
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Spacing.x4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            strings.labelLunarYear,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: Spacing.x3),
                          _SummaryRow(
                            label: strings.labelNewYearDay,
                            value: strings.shortDate(
                              summary.newYearDate.day,
                              summary.newYearDate.month,
                            ),
                          ),
                          _SummaryRow(
                            label: strings.labelLeapMonth,
                            value: summary.hasLeapMonth
                                ? strings.leapMonthValue(summary.leapMonth)
                                : strings.noLeapMonth,
                          ),
                          _SummaryRow(
                            label: strings.labelDayCount,
                            value: strings.dayCountValue(
                              summary.dayCount,
                              summary.monthCount,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Spacing.x4),
                  Text(
                    strings.labelSolarTerms,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: Spacing.x2),
                  ...terms.map(
                    (SolarTermDay term) => Card(
                      margin: const EdgeInsets.only(bottom: Spacing.x2),
                      child: ListTile(
                        title: Text(term.name),
                        subtitle: Text(
                          strings.shortDate(
                            term.startDate.day,
                            term.startDate.month,
                          ),
                        ),
                        trailing: term.isMajorTerm
                            ? Chip(
                                label: Text(strings.majorTermTag),
                                visualDensity: VisualDensity.compact,
                              )
                            : null,
                      ),
                    ),
                  ),
                  if (supported != null)
                    Text(
                      strings.supportedRange(
                        supported.minYear,
                        supported.maxYear,
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
      ),
    );
  }
}

/// Một dòng tóm tắt: nhãn bên trái, giá trị bên phải.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.x1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: theme.textTheme.bodySmall),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
