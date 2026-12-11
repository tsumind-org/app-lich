/// Thẻ chi tiết một ngày: ngày âm, can chi, tiết khí, giờ hoàng đạo, ngày lễ.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../models/calendar_day.dart';
import '../../theme/design_tokens.dart';

/// Thẻ chi tiết của một ngày.
class DayDetailCard extends StatelessWidget {
  /// Tạo thẻ chi tiết.
  const DayDetailCard({required this.day, super.key});

  /// Ngày cần hiển thị.
  final CalendarDay day;

  /// Mô tả ngày âm đầy đủ, ví dụ `Mùng 3 tháng 11 năm Bính Ngọ`.
  String _lunarDescription(ChuoiTsuLich strings) {
    final String dayPart = day.lunarDay <= 10
        ? strings.lunarDayEarly(day.lunarDay)
        : strings.lunarDayLate(day.lunarDay);
    return strings.lunarDateFull(
      dayPart,
      day.lunarMonth,
      day.lunarLeap ? strings.leapSuffix : '',
      day.yearStemBranch,
    );
  }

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
            Text(day.weekdayName, style: theme.textTheme.bodySmall),
            const SizedBox(height: Spacing.x1),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  '${day.solarDay}',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: Spacing.x2),
                Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.x1),
                  child: Text(
                    'tháng ${day.solarMonth} năm ${day.solarYear}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const Spacer(),
                if (day.publicHoliday)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.x2,
                      vertical: Spacing.x1,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error,
                      borderRadius: BorderRadius.circular(Radii.sm),
                    ),
                    child: Text(
                      strings.publicHolidayTag,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onError,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Spacing.x2),
            Text(_lunarDescription(strings), style: theme.textTheme.bodyLarge),
            const SizedBox(height: Spacing.x3),
            const Divider(),
            _DetailRow(label: strings.labelDayStemBranch, value: day.dayStemBranch),
            _DetailRow(
              label: strings.labelMonthStemBranch,
              value: day.monthStemBranch,
            ),
            _DetailRow(
              label: strings.labelYearStemBranch,
              value: day.yearStemBranch,
            ),
            _DetailRow(
              label: strings.labelSolarTerm,
              value: day.solarTermStartsToday
                  ? '${day.solarTerm} (bắt đầu hôm nay)'
                  : day.solarTerm,
            ),
            const SizedBox(height: Spacing.x3),
            Text(strings.labelLuckyHours, style: theme.textTheme.bodySmall),
            const SizedBox(height: Spacing.x1),
            Wrap(
              spacing: Spacing.x2,
              runSpacing: Spacing.x1,
              children: day.luckyHours
                  .map(
                    (String hour) => Chip(
                      label: Text(hour),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: Spacing.x3),
            Text(strings.labelHolidays, style: theme.textTheme.bodySmall),
            const SizedBox(height: Spacing.x1),
            if (day.holidays.isEmpty)
              Text(strings.noHolidays, style: theme.textTheme.bodyMedium)
            else
              ...day.holidays.map(
                (String name) => Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.x1),
                  child: Text('- $name', style: theme.textTheme.bodyMedium),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Một dòng nhãn bên trái, giá trị bên phải.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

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
