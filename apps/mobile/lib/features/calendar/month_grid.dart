/// Lưới bảy cột của một tháng dương lịch.
library;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/chuoi_tsulich.dart';
import '../../models/calendar_day.dart';
import '../../theme/design_tokens.dart';

/// Tên bảy thứ dạng ngắn cho tiêu đề cột, bắt đầu từ thứ hai.
const List<String> weekdayHeadersMondayFirst = <String>[
  'Hai',
  'Ba',
  'Tư',
  'Năm',
  'Sáu',
  'Bảy',
  'CN',
];

/// Tên bảy thứ dạng ngắn, bắt đầu từ chủ nhật.
const List<String> weekdayHeadersSundayFirst = <String>[
  'CN',
  'Hai',
  'Ba',
  'Tư',
  'Năm',
  'Sáu',
  'Bảy',
];

/// Lưới lịch một tháng.
class MonthGrid extends StatelessWidget {
  /// Tạo lưới lịch tháng.
  const MonthGrid({
    required this.days,
    required this.selected,
    required this.today,
    required this.weekStartsOnMonday,
    required this.showLunarDay,
    required this.showHolidayName,
    required this.ngayCoGhiChu,
    required this.onSelect,
    super.key,
  });

  /// Các ngày của tháng, theo đúng thứ tự.
  final List<CalendarDay> days;

  /// Ngày đang được chọn.
  final DateTime selected;

  /// Ngày hôm nay, để vẽ viền riêng.
  final DateTime today;

  /// Cột đầu là thứ hai (`true`) hay chủ nhật (`false`).
  final bool weekStartsOnMonday;

  /// Có hiện chữ ngày âm nhỏ trong mỗi ô hay không.
  final bool showLunarDay;

  /// Có hiện tên ngày lễ trong ô hay không.
  final bool showHolidayName;

  /// Những ngày dương trong tháng này có ghi chú neo vào.
  ///
  /// Nhận sẵn một [Set] thay vì cả sổ tay: lưới có tới 42 ô, mỗi ô tra một
  /// lần, nên phép tra `MUST` là O(1).
  final Set<int> ngayCoGhiChu;

  /// Gọi khi người dùng chọn một ngày.
  final ValueChanged<CalendarDay> onSelect;

  /// Số ô trống phải chèn trước ngày 1.
  int get _leadingEmptyCells {
    if (days.isEmpty) {
      return 0;
    }
    // `DateTime.weekday`: thứ hai là 1, chủ nhật là 7.
    final int weekday = days.first.asDateTime.weekday;
    return weekStartsOnMonday ? weekday - 1 : weekday % 7;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<String> headers =
        weekStartsOnMonday ? weekdayHeadersMondayFirst : weekdayHeadersSundayFirst;
    final int emptyCells = _leadingEmptyCells;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: headers
              .map(
                (String name) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Spacing.x2),
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )
              .toList(growable: false),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 0.78,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
          ),
          itemCount: emptyCells + days.length,
          itemBuilder: (BuildContext context, int index) {
            if (index < emptyCells) {
              return const SizedBox.shrink();
            }

            final CalendarDay day = days[index - emptyCells];
            return _DayCell(
              day: day,
              isSelected: day.solarDay == selected.day,
              isToday: day.sameSolarDate(today),
              showLunarDay: showLunarDay,
              showHolidayName: showHolidayName,
              coGhiChu: ngayCoGhiChu.contains(day.solarDay),
              onTap: () => onSelect(day),
            );
          },
        ),
      ],
    );
  }
}

/// Một ô ngày trong lưới.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.showLunarDay,
    required this.showHolidayName,
    required this.coGhiChu,
    required this.onTap,
  });

  final CalendarDay day;
  final bool isSelected;
  final bool isToday;
  final bool showLunarDay;
  final bool showHolidayName;
  final bool coGhiChu;
  final VoidCallback onTap;

  /// Nhãn ngày âm: mùng 1 ghi cả tháng âm, các ngày khác chỉ ghi số.
  String _lunarLabel(ChuoiTsuLich strings) {
    if (day.lunarDay == 1) {
      return '1/${day.lunarMonth}${day.lunarLeap ? strings.leapSuffix : ''}';
    }
    return '${day.lunarDay}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ChuoiTsuLich strings = ChuoiTsuLich.of(context);
    final bool isRed = day.publicHoliday || day.isSunday;
    final Color dayColor =
        isRed ? theme.colorScheme.error : theme.colorScheme.onSurface;
    final String? holiday = day.holidays.isEmpty ? null : day.holidays.first;

    return Semantics(
      selected: isSelected,
      button: true,
      label: '${day.weekdayName} ${day.solarDay}/${day.solarMonth}, '
          '${strings.lunarDayLate(day.lunarDay)} tháng ${day.lunarMonth}'
          '${day.lunarLeap ? strings.leapSuffix : ''}'
          '${day.publicHoliday ? ', ${strings.publicHolidayTag}' : ''}'
          '${coGhiChu ? ', ${strings.soTayCoGhiChu}' : ''}',
      child: Material(
        color: isSelected
            ? theme.colorScheme.primary.withValues(alpha: 0.12)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Radii.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.md),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(
                color: isToday
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: isToday ? 2 : 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.x1,
              vertical: Spacing.x1,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      '${day.solarDay}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: dayColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // Chấm báo ngày có ghi chú. Chỉ là dấu hiệu phụ: chỗ nói
                    // thành lời là nhãn `Semantics` ở trên, vì
                    // `ACCESSIBILITY.md` không cho màu sắc làm kênh duy nhất.
                    if (coGhiChu) ...<Widget>[
                      const SizedBox(width: Spacing.x1),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                if (showLunarDay)
                  Text(
                    _lunarLabel(strings),
                    style: theme.textTheme.labelSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                // Ô lịch chỉ cao đủ một dòng nhãn. `maxLines: 2` làm chữ
                // xuống dòng rồi bị cắt mất dòng dưới mà KHÔNG có dấu ba chấm,
                // nên "Ngày thành lập Quân đội nhân dân Việt Nam" hiện ra đúng
                // một chữ "Ngày" - trông như tên lễ thật. Một dòng kèm dấu ba
                // chấm thì người đọc biết là tên còn dài, và bấm vào ô là thấy
                // đủ tên ở thẻ chi tiết ngày.
                if (showHolidayName && holiday != null)
                  Expanded(
                    child: Text(
                      holiday,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
