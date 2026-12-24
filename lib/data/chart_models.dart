/// A weekly tracker, or a checklist done once a day.
enum ChartKind { weekly, checklist }

class ChartItem {
  const ChartItem({required this.id, required this.text});

  final String id;
  final String text;

  ChartItem copyWith({String? text}) => ChartItem(id: id, text: text ?? this.text);

  Map<String, Object?> toMap() => {'id': id, 'text': text};

  factory ChartItem.fromMap(Map<Object?, Object?> m) => ChartItem(
        id: (m['id'] ?? '').toString(),
        text: (m['text'] ?? '').toString(),
      );
}

class ChartTemplate {
  const ChartTemplate({
    required this.id,
    required this.title,
    required this.kind,
    required this.items,
    this.builtIn = true,
  });

  final String id;
  final String title;
  final ChartKind kind;
  final List<ChartItem> items;
  final bool builtIn;

  bool get isWeekly => kind == ChartKind.weekly;

  ChartTemplate copyWith({String? title, List<ChartItem>? items}) => ChartTemplate(
        id: id,
        title: title ?? this.title,
        kind: kind,
        items: items ?? this.items,
        builtIn: builtIn,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'kind': kind.name,
        'builtIn': builtIn,
        'items': [for (final i in items) i.toMap()],
      };

  factory ChartTemplate.fromMap(Map<Object?, Object?> m) => ChartTemplate(
        id: (m['id'] ?? '').toString(),
        title: (m['title'] ?? '').toString(),
        kind: (m['kind'] == 'checklist') ? ChartKind.checklist : ChartKind.weekly,
        builtIn: (m['builtIn'] as bool?) ?? true,
        items: [
          for (final raw in ((m['items'] as List?) ?? const []))
            ChartItem.fromMap((raw as Map?) ?? const {}),
        ],
      );
}

/// One child's charts: which templates they use, and every tick they made.
///
/// Ticks are stored per item per day, so the week grid, the totals, the stars
/// and the streak are all read from the same record and survive offline.
class ChildCharts {
  const ChildCharts({
    required this.childId,
    required this.assigned,
    required this.ticks,
  });

  final String childId;
  final List<String> assigned;

  /// templateId -> itemId -> day keys (yyyy-mm-dd).
  final Map<String, Map<String, Set<String>>> ticks;

  factory ChildCharts.empty(String childId, List<String> assigned) =>
      ChildCharts(childId: childId, assigned: List.of(assigned), ticks: {});

  static String dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  bool isTicked(String templateId, String itemId, DateTime day) =>
      (ticks[templateId]?[itemId] ?? const <String>{}).contains(dayKey(day));

  int countForDay(ChartTemplate template, DateTime day) {
    final key = dayKey(day);
    var n = 0;
    for (final item in template.items) {
      if ((ticks[template.id]?[item.id] ?? const <String>{}).contains(key)) n++;
    }
    return n;
  }

  ChildCharts withTick(String templateId, String itemId, DateTime day, bool on) {
    final next = <String, Map<String, Set<String>>>{
      for (final t in ticks.entries)
        t.key: {for (final i in t.value.entries) i.key: Set.of(i.value)},
    };
    final items = next.putIfAbsent(templateId, () => {});
    final days = items.putIfAbsent(itemId, () => <String>{});
    if (on) {
      days.add(dayKey(day));
    } else {
      days.remove(dayKey(day));
    }
    if (days.isEmpty) items.remove(itemId);
    if (items.isEmpty) next.remove(templateId);
    return ChildCharts(childId: childId, assigned: assigned, ticks: next);
  }

  ChildCharts withAssigned(List<String> ids) =>
      ChildCharts(childId: childId, assigned: ids, ticks: ticks);

  Map<String, Object?> toMap() => {
        'assigned': assigned,
        'ticks': {
          for (final t in ticks.entries)
            t.key: {
              for (final i in t.value.entries) i.key: i.value.toList(),
            },
        },
      };

  factory ChildCharts.fromMap(String childId, Map<Object?, Object?> m) => ChildCharts(
        childId: childId,
        assigned: [
          for (final raw in ((m['assigned'] as List?) ?? const [])) raw.toString(),
        ],
        ticks: {
          for (final t in (((m['ticks'] as Map?) ?? const {}).entries))
            t.key.toString(): {
              for (final i in (((t.value as Map?) ?? const {}).entries))
                i.key.toString(): {
                  for (final raw in ((i.value as List?) ?? const [])) raw.toString(),
                },
            },
        },
      );
}

/// Saturday starts the week, exactly like the paper charts.
DateTime weekStartOf(DateTime day) {
  final date = DateTime(day.year, day.month, day.day);
  return date.subtract(Duration(days: (date.weekday - DateTime.saturday) % 7));
}

List<DateTime> daysOfWeek(DateTime weekStart) =>
    [for (var i = 0; i < 7; i++) weekStart.add(Duration(days: i))];

const kWeekDayNamesAr = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
const kWeekDayNamesEn = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
