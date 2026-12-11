/// Màn đổi ngày âm dương hai chiều.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../models/calendar_day.dart';
import '../../services/calendar_service.dart';
import '../../theme/design_tokens.dart';

/// Màn hình đổi ngày.
class ConvertView extends StatefulWidget {
  /// Tạo màn đổi ngày.
  const ConvertView({required this.service, this.initialDate, super.key});

  /// Nguồn số liệu lịch.
  final CalendarService service;

  /// Ngày điền sẵn, mặc định là hôm nay. Chỉ test truyền vào để cố định đồng hồ.
  final DateTime? initialDate;

  @override
  State<ConvertView> createState() => _ConvertViewState();
}

class _ConvertViewState extends State<ConvertView> {
  final TextEditingController _solarDay = TextEditingController();
  final TextEditingController _solarMonth = TextEditingController();
  final TextEditingController _solarYear = TextEditingController();
  final TextEditingController _lunarDay = TextEditingController();
  final TextEditingController _lunarMonth = TextEditingController();
  final TextEditingController _lunarYear = TextEditingController();

  bool _lunarLeap = false;
  String? _solarResult;
  String? _solarError;
  String? _lunarResult;
  String? _lunarError;
  SupportedYears? _supported;

  @override
  void initState() {
    super.initState();
    final DateTime now = widget.initialDate ?? DateTime.now();
    _solarDay.text = '${now.day}';
    _solarMonth.text = '${now.month}';
    _solarYear.text = '${now.year}';
    _loadRange();
  }

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _solarDay,
      _solarMonth,
      _solarYear,
      _lunarDay,
      _lunarMonth,
      _lunarYear,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadRange() async {
    try {
      final SupportedYears supported = await widget.service.supportedYears();
      if (mounted) {
        setState(() => _supported = supported);
      }
    } on CalendarException {
      // Dải năm chỉ để hiện một dòng chú thích; lỗi ở đây không chặn việc đổi
      // ngày, và phép đổi sẽ tự báo lỗi của nó.
    }
  }

  int? _read(TextEditingController controller) => int.tryParse(controller.text.trim());

  Future<void> _convertSolarToLunar() async {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final int? year = _read(_solarYear);
    final int? month = _read(_solarMonth);
    final int? day = _read(_solarDay);

    if (year == null || month == null || day == null) {
      setState(() {
        _solarError = strings.errorMissingInput;
        _solarResult = null;
      });
      return;
    }

    try {
      final CalendarDay result = await widget.service.dayInfo(
        DateTime(year, month, day),
      );
      final String dayPart = result.lunarDay <= 10
          ? strings.lunarDayEarly(result.lunarDay)
          : strings.lunarDayLate(result.lunarDay);
      final String lunar = strings.lunarDateFull(
        dayPart,
        result.lunarMonth,
        result.lunarLeap ? strings.leapSuffix : '',
        result.yearStemBranch,
      );

      if (!mounted) {
        return;
      }
      setState(() {
        _solarError = null;
        _solarResult = '${result.weekdayName}, ngày $day/$month/$year là $lunar. '
            'Ngày ${result.dayStemBranch}, tiết khí ${result.solarTerm}.'
            '${result.holidays.isEmpty ? '' : ' Dịp: ${result.holidays.join(', ')}.'}';
      });
    } on CalendarException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _solarError = error.message;
        _solarResult = null;
      });
    }
  }

  Future<void> _convertLunarToSolar() async {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final int? year = _read(_lunarYear);
    final int? month = _read(_lunarMonth);
    final int? day = _read(_lunarDay);

    if (year == null || month == null || day == null) {
      setState(() {
        _lunarError = strings.errorMissingInput;
        _lunarResult = null;
      });
      return;
    }

    try {
      final SolarDate solar = await widget.service.lunarToSolar(
        lunarYear: year,
        lunarMonth: month,
        lunarDay: day,
        lunarLeap: _lunarLeap,
      );
      final CalendarDay detail = await widget.service.dayInfo(solar.asDateTime);

      if (!mounted) {
        return;
      }
      setState(() {
        _lunarError = null;
        _lunarResult =
            'Ngày $day tháng $month${_lunarLeap ? strings.leapSuffix : ''} năm âm $year là '
            '${detail.weekdayName}, ngày ${solar.day}/${solar.month}/${solar.year} dương lịch. '
            'Ngày ${detail.dayStemBranch}.';
      });
    } on CalendarException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _lunarError = error.message;
        _lunarResult = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ThemeData theme = Theme.of(context);
    final SupportedYears? supported = _supported;

    return Scaffold(
      appBar: AppBar(title: Text(strings.tabConvert)),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.x4),
        children: <Widget>[
          _ConvertCard(
            title: strings.solarToLunarTitle,
            dayController: _solarDay,
            monthController: _solarMonth,
            yearController: _solarYear,
            maxDay: 31,
            leapToggle: null,
            onConvert: _convertSolarToLunar,
            result: _solarResult,
            error: _solarError,
            fieldPrefix: 'duong',
          ),
          const SizedBox(height: Spacing.x4),
          _ConvertCard(
            title: strings.lunarToSolarTitle,
            dayController: _lunarDay,
            monthController: _lunarMonth,
            yearController: _lunarYear,
            maxDay: 30,
            leapToggle: _lunarLeap,
            onLeapChanged: (bool value) => setState(() => _lunarLeap = value),
            onConvert: _convertLunarToSolar,
            result: _lunarResult,
            error: _lunarError,
            fieldPrefix: 'am',
          ),
          if (supported != null) ...<Widget>[
            const SizedBox(height: Spacing.x4),
            Text(
              strings.supportedRange(supported.minYear, supported.maxYear),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Một khối đổi ngày: ba ô nhập, một nút, một vùng kết quả.
class _ConvertCard extends StatelessWidget {
  const _ConvertCard({
    required this.title,
    required this.dayController,
    required this.monthController,
    required this.yearController,
    required this.maxDay,
    required this.leapToggle,
    required this.onConvert,
    required this.result,
    required this.error,
    required this.fieldPrefix,
    this.onLeapChanged,
  });

  final String title;
  final TextEditingController dayController;
  final TextEditingController monthController;
  final TextEditingController yearController;
  final int maxDay;

  /// `null` nghĩa là khối này không có hộp chọn tháng nhuận.
  final bool? leapToggle;
  final ValueChanged<bool>? onLeapChanged;
  final VoidCallback onConvert;
  final String? result;
  final String? error;

  /// Tiền tố khoá widget, để test nhắm đúng ô của từng khối.
  final String fieldPrefix;

  @override
  Widget build(BuildContext context) {
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final ThemeData theme = Theme.of(context);
    final bool? leap = leapToggle;
    final String? message = error ?? result;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: Spacing.x3),
            Row(
              children: <Widget>[
                Expanded(
                  child: _NumberField(
                    key: Key('$fieldPrefix-ngay'),
                    label: strings.fieldDay,
                    controller: dayController,
                    max: maxDay,
                  ),
                ),
                const SizedBox(width: Spacing.x2),
                Expanded(
                  child: _NumberField(
                    key: Key('$fieldPrefix-thang'),
                    label: strings.fieldMonth,
                    controller: monthController,
                    max: 12,
                  ),
                ),
                const SizedBox(width: Spacing.x2),
                Expanded(
                  child: _NumberField(
                    key: Key('$fieldPrefix-nam'),
                    label: strings.fieldYear,
                    controller: yearController,
                    max: 2100,
                  ),
                ),
              ],
            ),
            if (leap != null)
              CheckboxListTile(
                key: Key('$fieldPrefix-nhuan'),
                value: leap,
                onChanged: (bool? value) => onLeapChanged?.call(value ?? false),
                title: Text(strings.fieldLeapMonth),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
              ),
            const SizedBox(height: Spacing.x3),
            FilledButton(
              key: Key('$fieldPrefix-doi'),
              onPressed: onConvert,
              child: Text(strings.buttonConvert),
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: Spacing.x3),
              Container(
                padding: const EdgeInsets.all(Spacing.x3),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(Radii.md),
                  border: Border(
                    left: BorderSide(
                      color: error != null
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(message, style: theme.textTheme.bodyMedium),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ô nhập số nguyên.
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.controller,
    required this.max,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final int max;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, hintText: '1-$max'),
    );
  }
}
