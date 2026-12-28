import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

const cats = [
  ('کلاس', Color(0xFF8AB4FF), Icons.school_outlined),
  ('مطالعه', Color(0xFFB7A1FF), Icons.menu_book_outlined),
  ('قرار و تفریح', Color(0xFFFF8C9A), Icons.people_outline),
  ('کار', Color(0xFF8BE3AA), Icons.check_circle_outline),
  ('رویداد', Color(0xFFFFB882), Icons.star_outline),
];
const weekDays = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];

String digits(Object v, int zero) => '$v'.replaceAllMapped(
    RegExp(r'\d'), (m) => String.fromCharCode(zero + int.parse(m[0]!)));
String fa(Object v) => digits(v, 0x06F0);
String key(DateTime d) => '${d.year}-${d.month}-${d.day}';
String clock(int m) => fa('${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}');
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

// تاریخ قمری حسابی؛ ممکن است یک روز با تقویم رسمی فرق داشته باشد
int hijriDay(DateTime d) {
  final jd = DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(1970)).inDays + 2440588;
  var l = jd - 1948440 + 10632;
  l = l - 10631 * ((l - 1) ~/ 10631) + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
  return l - (709 * ((24 * l) ~/ 709)) ~/ 24;
}

BoxDecoration glass(Color c, [double r = 20]) => BoxDecoration(
      borderRadius: BorderRadius.circular(r),
      border: Border.all(color: c.withOpacity(.55)),
      gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.withOpacity(.36), c.withOpacity(.12), c.withOpacity(.28)]),
      boxShadow: [BoxShadow(color: c.withOpacity(.18), blurRadius: 10, offset: const Offset(0, 5))],
    );

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xFF3B7BFF),
          scaffoldBackgroundColor: const Color(0xFF121422),
          textTheme: GoogleFonts.vazirmatnTextTheme(
              ThemeData(brightness: Brightness.dark).textTheme)),
      home: const Home(),
    ));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> items = [];
  bool ready = false;
  late DateTime week = thisWeek();

  DateTime thisWeek() {
    final n = DateTime.now();
    return addDays(n, -((n.weekday + 1) % 7));
  }

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) => setState(() {
          items = List<Map<String, dynamic>>.from(jsonDecode(p.getString('items') ?? '[]'));
          ready = true;
        }));
  }

  Future<void> save() async {
    setState(() {});
    final p = await SharedPreferences.getInstance();
    await p.setString('items', jsonEncode(items));
  }

  bool occurs(Map<String, dynamic> e, DateTime d) {
    final first = DateTime.parse(e['date']);
    final diff = DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(first.year, first.month, first.day))
        .inDays;
    return diff >= 0 && diff % 7 == 0 && diff ~/ 7 < (e['weeks'] as int);
  }

  Future<void> edit(DateTime day, [Map<String, dynamic>? old]) async {
    final title = TextEditingController(text: old?['title']);
    final place = TextEditingController(text: old?['place']);
    int cat = old?['cat'] ?? 0, stars = old?['stars'] ?? 3, weeks = old?['weeks'] ?? 1;
    int start = old?['start'] ?? 480, end = old?['end'] ?? 600;
    final first = old == null ? day : DateTime.parse(old['date']);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
        Widget time(String label, int value, void Function(int) done) => Expanded(
            child: OutlinedButton(
                onPressed: () async {
                  final t = await showTimePicker(
                      context: ctx, initialTime: TimeOfDay(hour: value ~/ 60, minute: value % 60));
                  if (t != null) set(() => done(t.hour * 60 + t.minute));
                },
                child: Text('$label ${clock(value)}')));
        final last = Jalali.fromDateTime(addDays(first, (weeks - 1) * 7));
        final valid = start >= 480 && end > start;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: title, decoration: const InputDecoration(labelText: 'عنوان')),
              TextField(controller: place, decoration: const InputDecoration(labelText: 'مکان')),
              const SizedBox(height: 12),
              Wrap(spacing: 6, children: [
                for (var i = 0; i < cats.length; i++)
                  ChoiceChip(
                      label: Text(cats[i].$1),
                      selected: cat == i,
                      selectedColor: cats[i].$2.withOpacity(.4),
                      onSelected: (_) => set(() => cat = i))
              ]),
              const SizedBox(height: 12),
              Row(children: [
                time('از', start, (v) => start = v),
                const SizedBox(width: 8),
                time('تا', end, (v) => end = v),
              ]),
              if (!valid) const Text('شروع از ساعت ۸ و پایان بعد از شروع باشد'),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                      onPressed: () => set(() => stars = i),
                      icon: Icon(i <= stars ? Icons.star : Icons.star_border, color: const Color(0xFFFFC98A)))
              ]),
              Text(weeks == 1
                  ? 'بدون تکرار'
                  : 'هر هفته، ${fa(weeks)} هفته (تا ${fa(last.day)} ${last.formatter.mN})'),
              Slider(
                  value: weeks.toDouble(),
                  min: 1,
                  max: 24,
                  divisions: 23,
                  onChanged: (v) => set(() => weeks = v.round())),
              Row(children: [
                if (old != null)
                  TextButton(
                      onPressed: () {
                        items.remove(old);
                        save();
                        Navigator.pop(ctx);
                      },
                      child: const Text('حذف همه‌ی تکرارها')),
                const Spacer(),
                FilledButton(
                    onPressed: !valid
                        ? null
                        : () {
                            final e = old ?? <String, dynamic>{'done': []};
                            e.addAll({
                              'title': title.text.trim().isEmpty ? cats[cat].$1 : title.text.trim(),
                              'place': place.text.trim(),
                              'cat': cat,
                              'stars': stars,
                              'weeks': weeks,
                              'start': start,
                              'end': end,
                              'date': first.toIso8601String(),
                            });
                            if (old == null) items.add(e);
                            save();
                            Navigator.pop(ctx);
                          },
                    child: const Text('ذخیره')),
              ]),
            ]),
          ),
        );
      }),
    );
  }

  Widget block(Map<String, dynamic> e, DateTime d, double h) {
    final c = cats[e['cat']];
    final done = (e['done'] as List).contains(key(d));
    return PositionedDirectional(
      start: (e['start'] - 480) * 1.0,
      width: ((e['end'] - e['start']) * 1.0).clamp(30.0, 960.0),
      top: 4,
      height: h - 12,
      child: GestureDetector(
        onTap: () => edit(d, e),
        onLongPress: e['cat'] != 3
            ? null
            : () {
                done ? e['done'].remove(key(d)) : e['done'].add(key(d));
                save();
              },
        child: Opacity(
          opacity: done ? .45 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            clipBehavior: Clip.hardEdge,
            decoration: glass(c.$2, 18),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(children: [
                Icon(done ? Icons.check_circle : c.$3, size: 16, color: c.$2),
                Text(e['title'],
                    style: TextStyle(fontSize: 12, decoration: done ? TextDecoration.lineThrough : null)),
                Text(clock(e['start']), style: TextStyle(fontSize: 10, color: c.$2)),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final days = List.generate(7, (i) => addDays(week, i));
    final j = Jalali.fromDateTime(week);
    final today = key(DateTime.now());
    Color tint(int i) => i == 6
        ? const Color(0x22FF8C9A)
        : i == 5
            ? const Color(0x11FF8C9A)
            : const Color(0x08FFFFFF);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('${j.formatter.mN} ${fa(j.year)}'),
        actions: [
          IconButton(onPressed: () => setState(() => week = addDays(week, -7)), icon: const Icon(Icons.arrow_back)),
          TextButton(onPressed: () => setState(() => week = thisWeek()), child: const Text('امروز')),
          IconButton(onPressed: () => setState(() => week = addDays(week, 7)), icon: const Icon(Icons.arrow_forward)),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
          shape: const CircleBorder(),
          onPressed: () => edit(days.firstWhere((d) => key(d) == today, orElse: () => week)),
          child: const Icon(Icons.add)),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, size) {
          final h = (size.maxHeight - 100) / 7;
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 68,
              child: Column(children: [
                const SizedBox(height: 22),
                for (var i = 0; i < 7; i++)
                  InkWell(
                    onTap: () => edit(days[i]),
                    child: Container(
                      height: h,
                      width: 68,
                      color: key(days[i]) == today ? const Color(0x333B7BFF) : tint(i),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(children: [
                          Text(weekDays[i], style: const TextStyle(fontSize: 11)),
                          Text(fa(Jalali.fromDateTime(days[i]).day),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text('${digits(hijriDay(days[i]), 0x0660)}  |  ${days[i].day}',
                              style: const TextStyle(fontSize: 10, color: Colors.white54)),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 960,
                  child: Column(children: [
                    SizedBox(
                        height: 22,
                        child: Row(children: [
                          for (var t = 8; t < 24; t++)
                            SizedBox(width: 60, child: Text(fa(t), style: const TextStyle(fontSize: 11)))
                        ])),
                    for (var i = 0; i < 7; i++)
                      Container(
                        height: h,
                        color: tint(i),
                        child: Stack(children: [
                          for (final e in items)
                            if (occurs(e, days[i])) block(e, days[i], h)
                        ]),
                      ),
                  ]),
                ),
              ),
            ),
          ]);
        }),
      ),
    );
  }
}
