import 'dart:async';
import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

const palette = [0xFF8AB4FF, 0xFFB7A1FF, 0xFFFF8C9A, 0xFF8BE3AA, 0xFFFFB882, 0xFF7EDFD0, 0xFFE4EC98, 0xFFFFD98A, 0xFFF5A6D7, 0xFFD79BEA, 0xFF7FD0F5, 0xFFB4BDD0, 0xFF5C7CFF, 0xFFFF6B6B, 0xFF4ECB71, 0xFFC9A27E];
const iconSet = [Icons.school_outlined, Icons.menu_book_outlined, Icons.people_outline, Icons.check_circle_outline, Icons.star_outline, Icons.fitness_center, Icons.work_outline, Icons.home_outlined, Icons.restaurant, Icons.local_cafe_outlined, Icons.movie_outlined, Icons.sports_soccer, Icons.sports_esports_outlined, Icons.music_note, Icons.flight, Icons.directions_car_outlined, Icons.shopping_bag_outlined, Icons.medical_services_outlined, Icons.favorite_outline, Icons.pets, Icons.code, Icons.brush_outlined, Icons.science_outlined, Icons.calculate_outlined, Icons.translate, Icons.bedtime_outlined, Icons.cake_outlined, Icons.phone_outlined, Icons.attach_money, Icons.self_improvement];
List<List<dynamic>> catData = [['کلاس', palette[0], 0], ['مطالعه', palette[1], 1], ['قرار و تفریح', palette[2], 2], ['کار', palette[3], 3], ['رویداد', palette[4], 4]];
List<(String, Color, IconData)> get cats => [for (final c in catData) (c[0] as String, Color(c[1] as int), iconSet[c[2] as int])];
final notes = FlutterLocalNotificationsPlugin();

const weekDays = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];

String digits(Object v, int zero) => '$v'.replaceAllMapped(
    RegExp(r'\d'), (m) => String.fromCharCode(zero + int.parse(m[0]!)));
String fa(Object v) => digits(v, 0x06F0);
String key(DateTime d) => '${d.year}-${d.month}-${d.day}';
String clock(int m) => fa('${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}');
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

// تاریخ قمری حسابی؛ ممکن است یک روز با تقویم رسمی فرق داشته باشد
int hijriDay(DateTime d, {bool month = false}) {
  final jd = DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(1970)).inDays + 2440588;
  var l = jd - 1948440 + 10632;
  l = l - 10631 * ((l - 1) ~/ 10631) + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
  final m = (24 * l) ~/ 709;
  return month ? m : l - (709 * m) ~/ 24;
}

BoxDecoration glass(Color c, [double r = 20]) {
  final n = c == Colors.white;
  return BoxDecoration(
    borderRadius: BorderRadius.circular(r),
    border: Border.all(color: c.withOpacity(n ? .16 : .45)),
    gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, .12, .5, .86, 1],
        colors: [for (final a in n ? [.30, .12, .04, .07, .18] : [.70, .36, .12, .28, .65]) c.withOpacity(a)]),
    boxShadow: [BoxShadow(color: (n ? Colors.black : c).withOpacity(.28), blurRadius: 12, spreadRadius: -4, offset: const Offset(0, 7))],
  );
}

const background = BoxDecoration(
    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF151827), Color(0xFF10121E)]));
const muted = TextStyle(fontSize: 11, color: Color(0xFFA4ABC4));
const violet = Color(0xFF8E7CFF);

Widget tap(Widget child, VoidCallback onTap, {Color color = Colors.white, double h = 48, double? w, double r = 24}) => GestureDetector(
    onTap: onTap,
    child: Container(height: h, width: w, padding: const EdgeInsets.symmetric(horizontal: 8), decoration: glass(color, r), child: Center(widthFactor: 1, child: child)));

Widget studio(double width) => Column(mainAxisSize: MainAxisSize.min, children: [
      Image.asset('assets/mk.png', width: width),
      const SizedBox(height: 6),
      const Text('Developed at MK Studio', textDirection: TextDirection.ltr, style: muted),
    ]);

Widget brand(double size) => Column(mainAxisSize: MainAxisSize.min, children: [
      ClipRRect(borderRadius: BorderRadius.circular(size / 4), child: Image.asset('assets/logo.png', width: size, height: size)),
      const SizedBox(height: 16),
      const Text('PASFARDA', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
    ]);

void main() => runApp(MaterialApp(
      title: 'PASFARDA',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
          brightness: Brightness.dark,
          fontFamily: 'Vazir',
          colorSchemeSeed: const Color(0xFF3B7BFF),
          scaffoldBackgroundColor: Colors.transparent,
          bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Color(0xFF191D30))),
      builder: (_, child) => DecoratedBox(decoration: background, child: child),
      home: const Splash(),
    ));

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(milliseconds: 1400),
        () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Home())));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: const Color(0xFF151827),
      body: SafeArea(
          child: Center(
              child: Column(children: [
        const Spacer(),
        brand(168),
        const Text('برنامه‌هات، از امروز تا پس‌فردا', style: muted),
        const Spacer(),
        studio(58),
        const SizedBox(height: 24),
      ]))));
}

class About extends StatelessWidget {
  const About({super.key});
  @override
  Widget build(BuildContext context) {
    Widget row(String a, String b) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: glass(Colors.white, 26),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(a), Text(b, style: muted)]));
    return Container(
        decoration: background,
        child: Scaffold(
            appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('درباره‌ی ما', style: TextStyle(fontSize: 18))),
            body: ListView(padding: const EdgeInsets.all(20), children: [
              Center(child: brand(128)),
              const Text('تقویم و برنامه‌ریز شمسی برای کلاس، مطالعه، کار و تفریح.', textAlign: TextAlign.center, style: TextStyle(height: 2)),
              const SizedBox(height: 24),
              row('نسخه', '۱.۰.۳'),
              row('داده‌ها', 'فقط روی گوشی خودت'),
              const SizedBox(height: 48),
              Center(child: studio(96)),
            ])));
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> items = [];
  bool ready = false;
  int view = 0; // هفته، روز، ماه، سال، برنامه
  DateTime sel = DateTime.now();
  DateTime? shown; // ماهی که هنگام اسکرول دیده می‌شود
  int weeks = 8, jump = 0;

  void goTo(DateTime d) => setState(() {
        sel = d;
        shown = null;
        weeks = 8;
        jump++;
      });
  DateTime get week => addDays(sel, -((sel.weekday + 1) % 7));
  static const views = ['هفته', 'روز', 'ماه', 'سال', 'برنامه', 'آمار'];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) => setState(() {
          items = List<Map<String, dynamic>>.from(jsonDecode(p.getString('items') ?? '[]'));
          final c = p.getString('cats');
          if (c != null) catData = List<List<dynamic>>.from(jsonDecode(c));
          ready = true;
          startNotes();
        }));
  }

  Future<void> save() async {
    setState(() {});
    final p = await SharedPreferences.getInstance();
    await p.setString('items', jsonEncode(items));
    await p.setString('cats', jsonEncode(catData));
    await sync();
  }

  Future<void> startNotes() async {
    await notes.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
    await notes.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    await sync();
  }

  // یادآوری‌های ۳۰ روز آینده و متن ویجت
  Future<void> sync() async {
    await notes.cancelAll();
    final now = DateTime.now();
    final days = <String, String>{};
    var id = 0;
    for (var i = 0; i < 31; i++) {
      final d = addDays(now, i);
      final list = on(d);
      days[key(d)] = list.map((e) => '${clock(e['start'])}  ${e['title']}').take(6).join('\n');
      for (final e in list) {
        final before = e['remind'] as int?;
        if (before == null || id >= 200) continue;
        final at = DateTime(d.year, d.month, d.day, 0, (e['start'] as int) - before);
        if (!at.isAfter(now)) continue;
        await notes.zonedSchedule(id++, e['title'], 'ساعت ${clock(e['start'])}  ${e['place']}', tz.TZDateTime.from(at, tz.UTC),
            const NotificationDetails(android: AndroidNotificationDetails('remind', 'یادآوری‌ها', importance: Importance.max, priority: Priority.high)),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime);
      }
    }
    await HomeWidget.saveWidgetData<String>('days', jsonEncode(days));
    await HomeWidget.updateWidget(androidName: 'TodayWidget');
  }

  bool occurs(Map<String, dynamic> e, DateTime d) {
    if ((e['skip'] as List? ?? []).contains(key(d))) return false;
    final first = DateTime.parse(e['date']);
    final diff = DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(first.year, first.month, first.day))
        .inDays;
    return diff >= 0 && diff % 7 == 0 && diff ~/ 7 < (e['weeks'] as int);
  }

  Future<void> edit(DateTime day, [Map<String, dynamic>? old, int preset = 0]) async {
    final title = TextEditingController(text: old?['title']);
    final place = TextEditingController(text: old?['place']);
    int cat = old?['cat'] ?? preset, stars = old?['stars'] ?? 3, weeks = old?['weeks'] ?? 1;
    int start = old?['start'] ?? 480, end = old?['end'] ?? 600;
    final remind = TextEditingController(text: old?['remind']?.toString() ?? '');
    var first = old == null ? day : DateTime.parse(old['date']);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
        Widget line(String a, Widget b) => Container(
            constraints: const BoxConstraints(minHeight: 48),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: glass(Colors.white, 24),
            child: Row(children: [Text(a, style: muted), const SizedBox(width: 12), Expanded(child: b)]));
        Widget time(String a, int v, void Function(int) done) => Expanded(
            child: tap(Text('$a  ${clock(v)}'), () async {
          final t = await showTimePicker(context: ctx, initialTime: TimeOfDay(hour: v ~/ 60, minute: v % 60));
          if (t != null) set(() => done(t.hour * 60 + t.minute));
        }));
        Widget input(TextEditingController c, String hint) =>
            TextField(controller: c, decoration: InputDecoration(hintText: hint, border: InputBorder.none));
        final sat = addDays(first, -((first.weekday + 1) % 7));
        final valid = start >= 480 && end > start;
        final last = Jalali.fromDateTime(addDays(first, (weeks - 1) * 7));
        const gap = SizedBox(height: 10);
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(old == null ? '${cats[cat].$1} جدید' : 'ویرایش', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              gap,
              line('عنوان', input(title, cats[cat].$1)),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (var i = 0; i < cats.length; i++)
                  tap(Text(cats[i].$1, style: const TextStyle(fontSize: 12)), () => set(() => cat = i),
                      color: cat == i ? cats[i].$2 : Colors.white, h: 40, w: 104)
              ]),
              gap,
              line('روز', DropdownButton<int>(
                  isExpanded: true,
                  underline: const SizedBox(),
                  value: (first.weekday + 1) % 7,
                  items: [
                    for (var i = 0; i < 7; i++)
                      DropdownMenuItem(value: i, child: Text('${weekDays[i]} ${fa(Jalali.fromDateTime(addDays(sat, i)).day)}'))
                  ],
                  onChanged: (i) => set(() => first = addDays(sat, i!)))),
              Row(children: [time('از', start, (v) => start = v), const SizedBox(width: 8), time('تا', end, (v) => end = v)]),
              if (!valid) const Text('شروع از ساعت ۸ و پایان بعد از شروع باشد', style: muted),
              gap,
              line('مکان', input(place, 'اختیاری')),
              line('یادآوری (دقیقه قبل)', TextField(controller: remind, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'خالی = بدون آلارم', border: InputBorder.none))),
              line('اهمیت', Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                for (var i = 1; i <= 5; i++)
                  GestureDetector(
                      onTap: () => set(() => stars = i),
                      child: Icon(i <= stars ? Icons.star_rounded : Icons.star_outline_rounded, color: const Color(0xFFFFC98A), size: 28))
              ])),
              Text(weeks == 1 ? 'بدون تکرار' : 'هر هفته تا ${fa(last.day)} ${last.formatter.mN} (${fa(weeks)} هفته)'),
              Slider(value: weeks.toDouble(), min: 1, max: 24, divisions: 23, onChanged: (v) => set(() => weeks = v.round())),
              Opacity(
                  opacity: valid ? 1 : .4,
                  child: tap(const Text('ذخیره', style: TextStyle(fontWeight: FontWeight.w700)), () {
                    if (!valid) return;
                    final e = old ?? <String, dynamic>{'done': []};
                    e.addAll({
                      'title': title.text.trim().isEmpty ? cats[cat].$1 : title.text.trim(),
                      'place': place.text.trim(), 'cat': cat, 'stars': stars, 'weeks': weeks,
                      'start': start, 'end': end, 'date': first.toIso8601String(),
                      'remind': int.tryParse(remind.text.trim().replaceAllMapped(RegExp('[۰-۹]'), (m) => '${m[0]!.codeUnitAt(0) - 0x06F0}')),
                    });
                    if (old == null) items.add(e);
                    save();
                    Navigator.pop(ctx);
                  }, color: violet, h: 54)),
            ]),
          ),
        );
      }),
    );
  }

  void addMenu(DateTime day) => showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Align(
              alignment: AlignmentDirectional.bottomEnd,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Material(
                  type: MaterialType.transparency,
                  child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: tap(const Text('برنامه‌ی ترم'), () {
                          Navigator.pop(ctx);
                          openTerm();
                        }, color: violet, h: 52, w: 210)),
                    for (var i = 0; i < cats.length; i++)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: tap(Text(cats[i].$1), () {
                            Navigator.pop(ctx);
                            edit(day, null, i);
                          }, color: cats[i].$2, h: 52, w: 210)),
                  ])),
                ),
              ),
            ),
          ));

  Widget block(Map<String, dynamic> e, DateTime d, double hour) {
    final c = cats[e['cat']];
    final done = (e['done'] as List).contains(key(d));
    return PositionedDirectional(
      start: (e['start'] - 480) / 60 * hour + 1,
      width: ((e['end'] - e['start']) / 60 * hour - 3).clamp(24.0, 2000.0),
      top: 6,
      bottom: 6,
      child: GestureDetector(
        onTap: () => edit(d, e),
        onLongPress: () => actions(e, d),
        child: Opacity(
          opacity: done ? .45 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            clipBehavior: Clip.hardEdge,
            decoration: glass(c.$2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(done ? Icons.check_circle : c.$3, size: 15, color: c.$2),
                Text(e['title'], style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, decoration: done ? TextDecoration.lineThrough : null)),
                Text(clock(e['start']), style: TextStyle(fontSize: 10, color: c.$2)),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void move(int n) {
    final j = Jalali.fromDateTime(view == 0 ? (shown ?? sel) : sel);
    if (view == 0 || view == 2) {
      final m = j.year * 12 + j.month - 1 + n;
      goTo(Jalali(m ~/ 12, m % 12 + 1, 1).toDateTime());
    } else if (view == 3) {
      goTo(Jalali(j.year + n, 1, 1).toDateTime());
    } else {
      goTo(addDays(sel, n * (view == 1 ? 1 : view == 5 ? 7 : 30)));
    }
  }

  void actions(Map<String, dynamic> e, DateTime d) {
    final done = (e['done'] as List).contains(key(d));
    Widget tile(IconData icon, String text, VoidCallback run) => ListTile(
        leading: Icon(icon),
        title: Text(text),
        onTap: () {
          Navigator.pop(context);
          run();
        });
    showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (_) => SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (e['cat'] == 3)
                  tile(Icons.check, done ? 'برداشتن تیک' : 'انجام شد', () {
                    done ? e['done'].remove(key(d)) : e['done'].add(key(d));
                    save();
                  }),
                tile(Icons.edit_outlined, 'ویرایش', () => edit(d, e)),
                if (e['weeks'] > 1)
                  tile(Icons.event_busy, 'حذف فقط همین روز', () {
                    (e['skip'] ??= []).add(key(d));
                    save();
                  }),
                tile(Icons.delete_outline, e['weeks'] > 1 ? 'حذف همه‌ی تکرارها' : 'حذف', () {
                  items.remove(e);
                  save();
                }),
              ]),
            ));
  }

  List<Map<String, dynamic>> on(DateTime d) =>
      items.where((e) => occurs(e, d)).toList()..sort((a, b) => (a['start'] as int).compareTo(b['start']));

  Widget card(Map<String, dynamic> e, DateTime d) {
    final c = cats[e['cat']];
    final done = (e['done'] as List).contains(key(d));
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: glass(c.$2),
      child: ListTile(
        leading: Icon(done ? Icons.check_circle : c.$3, color: c.$2),
        title: Text(e['title'], style: TextStyle(decoration: done ? TextDecoration.lineThrough : null)),
        subtitle: Text('${clock(e['start'])} تا ${clock(e['end'])}   ${e['place']}'),
        trailing: IconButton(icon: const Icon(Icons.more_vert), onPressed: () => actions(e, d)),
        onTap: () => edit(d, e),
      ),
    );
  }

  Widget listView(int count) {
    final rows = <Widget>[];
    for (var i = 0; i < count; i++) {
      final d = addDays(sel, i);
      final list = on(d);
      if (list.isEmpty && count > 1) continue;
      final j = Jalali.fromDateTime(d);
      rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Text('${weekDays[j.weekDay - 1]} ${fa(j.day)} ${j.formatter.mN}   ${digits(hijriDay(d), 0x0660)}  |  ${d.day}')));
      rows.addAll(list.map((e) => card(e, d)));
      if (list.isEmpty) rows.add(const Center(child: Text('برنامه‌ای نداری')));
    }
    if (rows.isEmpty) return const Center(child: Text('برنامه‌ای نداری'));
    return ListView(padding: const EdgeInsets.only(bottom: 90), children: rows);
  }

  Widget monthGrid(Jalali m, {bool mini = false}) {
    final blanks = m.weekDay - 1;
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: mini ? 1 : .7,
      padding: EdgeInsets.all(mini ? 2 : 8),
      children: [
        if (!mini)
          for (final w in ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']) Center(child: Text(w)),
        for (var i = 0; i < blanks; i++) const SizedBox(),
        for (var n = 1; n <= m.monthLength; n++) dayCell(Jalali(m.year, m.month, n).toDateTime(), n, mini),
      ],
    );
  }

  Widget dayCell(DateTime d, int n, bool mini) {
    final list = on(d);
    final isToday = key(d) == key(DateTime.now());
    final color = d.weekday == DateTime.friday
        ? const Color(0xFFFF8C9A)
        : d.weekday == DateTime.thursday
            ? const Color(0xFFE3A8B4)
            : Colors.white;
    if (mini) {
      return Container(
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: isToday ? Border.all(color: Colors.white) : null,
              color: const Color(0xFF5C8DFF).withOpacity((.08 + list.length * .25).clamp(0.0, 1.0))));
    }
    return InkWell(
      onTap: () => setState(() {
        sel = d;
        view = 1;
      }),
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: isToday ? glass(const Color(0xFF7C5CFF), 14) : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(children: [
            Text(fa(n), style: TextStyle(fontSize: 17, color: color)),
            Text('${digits(hijriDay(d), 0x0660)} · ${d.day}', style: const TextStyle(fontSize: 9, color: Colors.white54)),
            Row(children: [
              for (final e in list.take(3))
                Padding(padding: const EdgeInsets.all(1), child: Icon(Icons.circle, size: 6, color: cats[e['cat']].$2))
            ]),
          ]),
        ),
      ),
    );
  }

  Widget yearView() {
    final y = Jalali.fromDateTime(sel).year;
    return GridView.count(
      crossAxisCount: 3,
      childAspectRatio: .8,
      padding: const EdgeInsets.all(8),
      children: [
        for (var m = 1; m <= 12; m++)
          InkWell(
            onTap: () => setState(() {
              sel = Jalali(y, m, 1).toDateTime();
              view = 2;
            }),
            child: Column(children: [
              Text(Jalali(y, m, 1).formatter.mN),
              monthGrid(Jalali(y, m, 1), mini: true),
            ]),
          ),
      ],
    );
  }

  Widget weekView() {
    final days = List.generate(weeks * 7, (i) => addDays(week, i));
    final today = key(DateTime.now());
    const red = Color(0xFFFF8A94);
    return LayoutBuilder(builder: (context, size) {
      final h = ((size.maxHeight - 22) / 7).clamp(64.0, 100.0);
      final hour = (size.maxWidth - 56) / 8;
      final block = 22 + 7 * h;
      return NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.axis != Axis.vertical) return false;
          final top = addDays(week, (n.metrics.pixels ~/ block) * 7 + 6);
          final month = Jalali.fromDateTime(top).month;
          final more = n.metrics.extentAfter < block;
          if (more || month != Jalali.fromDateTime(shown ?? sel).month) {
            setState(() {
              shown = top;
              if (more) weeks += 6;
            });
          }
          return false;
        },
        child: SingleChildScrollView(
        key: ValueKey(jump),
        child: Stack(children: [
          Column(children: [
            for (var i = 0; i < days.length; i++) ...[
              if (i % 7 == 0) const SizedBox(height: 22),
              Container(
                height: h - 5,
                margin: const EdgeInsets.only(bottom: 5),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: key(days[i]) == today
                        ? const Color(0x1F3B7BFF)
                        : i % 7 == 6 ? const Color(0x21FF8A94) : i % 7 == 5 ? const Color(0x11FF8A94) : const Color(0x08FFFFFF),
                    border: Border.all(color: key(days[i]) == today ? const Color(0x8C78A0FF) : const Color(0x0DFFFFFF))),
              ),
            ],
          ]),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 56,
              child: Column(children: [
                for (var i = 0; i < days.length; i++) ...[
                  if (i % 7 == 0) const SizedBox(height: 22),
                  GestureDetector(
                    onTap: () => setState(() {
                      sel = days[i];
                      view = 1;
                      shown = null;
                    }),
                    child: SizedBox(
                      height: h,
                      width: 56,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(children: [
                          Text(weekDays[i % 7], style: TextStyle(fontSize: 10, color: i % 7 > 4 ? red : null)),
                          if (Jalali.fromDateTime(days[i]).day == 1)
                            Text(Jalali.fromDateTime(days[i]).formatter.mN, style: const TextStyle(fontSize: 10, color: violet)),
                          Text(fa(Jalali.fromDateTime(days[i]).day), style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: i % 7 > 4 ? red : null)),
                          Text('${digits(hijriDay(days[i]), 0x0660)}   ${days[i].day}', style: muted.copyWith(fontSize: 10)),
                        ]),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: hour * 16,
                  child: Column(children: [
                    for (var i = 0; i < days.length; i++) ...[
                      if (i % 7 == 0) SizedBox(height: 22, child: Row(children: [for (var t = 8; t < 24; t++) SizedBox(width: hour, child: Text(fa(t), style: muted))])),
                      SizedBox(
                        height: h,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Stack(children: [for (final e in on(days[i])) this.block(e, days[i], hour)]),
                        ),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          ]),
        ]),
        ),
      );
    });
  }

  int openTasks(DateTime d) => on(d).where((e) => e['cat'] == 3 && !(e['done'] as List).contains(key(d))).length;

  Widget pill(Widget child, {Color color = Colors.white, double r = 24}) => Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14), decoration: glass(color, r), child: child);

  Widget eventCard(Map<String, dynamic> e, DateTime d) {
    final c = cats[e['cat']];
    final done = (e['done'] as List).contains(key(d));
    return GestureDetector(
        onTap: () => edit(d, e),
        onLongPress: () => actions(e, d),
        child: pill(
            Row(children: [
              Icon(done ? Icons.check_circle : c.$3, color: c.$2),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e['title'], style: TextStyle(fontWeight: FontWeight.w700, decoration: done ? TextDecoration.lineThrough : null)),
                Text('${clock(e['start'])} تا ${clock(e['end'])}  ${e['place']}', style: muted),
              ])),
              Text('★' * (e['stars'] as int), style: const TextStyle(color: Color(0xFFFFC98A), fontSize: 11)),
            ]),
            color: c.$2));
  }

  Widget dayView() {
    final j = Jalali.fromDateTime(sel);
    final list = on(sel);
    return ListView(children: [
      Text('${weekDays[j.weekDay - 1]} ${fa(j.day)} ${j.formatter.mN}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
      Text('${digits(hijriDay(sel), 0x0660)} قمری    ${sel.day}/${sel.month}/${sel.year}', style: muted),
      const SizedBox(height: 12),
      pill(Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('کارهای باقی‌مانده'), Text(fa(openTasks(sel)))])),
      if (list.isEmpty) const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('برنامه‌ای نداری', style: muted))),
      for (final e in list)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 46, child: Padding(padding: const EdgeInsets.only(top: 18), child: Text(clock(e['start']), style: muted))),
          Expanded(child: eventCard(e, sel)),
        ]),
    ]);
  }

  Widget monthView() {
    final j = Jalali.fromDateTime(sel);
    final first = Jalali(j.year, j.month, 1);
    return ListView(children: [
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: .75,
        mainAxisSpacing: 3,
        crossAxisSpacing: 3,
        children: [
          for (final w in ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']) Center(child: Text(w, style: muted)),
          for (var i = 1; i < first.weekDay; i++) const SizedBox(),
          for (var n = 1; n <= first.monthLength; n++) monthCell(Jalali(j.year, j.month, n).toDateTime(), n),
        ],
      ),
      const SizedBox(height: 12),
      for (final e in on(sel)) eventCard(e, sel),
      if (on(sel).isEmpty) const Center(child: Text('برای این روز برنامه‌ای نداری', style: muted)),
    ]);
  }

  Widget monthCell(DateTime d, int n) {
    final weekend = d.weekday == DateTime.friday || d.weekday == DateTime.thursday;
    return GestureDetector(
      onTap: () => setState(() => sel = d),
      child: Container(
        decoration: key(d) == key(sel)
            ? glass(violet, 14)
            : BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: d.weekday == DateTime.friday ? const Color(0x24FF8A94) : d.weekday == DateTime.thursday ? const Color(0x12FF8A94) : null,
                border: key(d) == key(DateTime.now()) ? Border.all(color: const Color(0xFF8AB4FF), width: 1.5) : null),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(children: [
            Text(fa(n), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: weekend ? const Color(0xFFFF8A94) : null)),
            Text('${digits(hijriDay(d), 0x0660)} · ${d.day}', style: muted.copyWith(fontSize: 9)),
            SizedBox(
                height: 8,
                child: Row(children: [for (final e in on(d).take(3)) Icon(Icons.circle, size: 6, color: cats[e['cat']].$2)])),
          ]),
        ),
      ),
    );
  }

  Widget statsView() {
    final perDay = List.filled(7, 0.0);
    final perCat = List.filled(cats.length, 0.0);
    var open = 0;
    for (var i = 0; i < 7; i++) {
      final d = addDays(week, i);
      open += openTasks(d);
      for (final e in on(d)) {
        final hours = (e['end'] - e['start']) / 60;
        perDay[i] += hours;
        perCat[e['cat']] += hours;
      }
    }
    double top(List<double> l) => l.fold(1.0, (a, b) => a > b ? a : b);
    String h(double v) => fa(v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1));
    return ListView(children: [
      SizedBox(
        height: 180,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < 7; i++)
            Expanded(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Text(h(perDay[i]), style: muted),
                Container(height: 6 + 130 * perDay[i] / top(perDay), decoration: glass(violet, 12)),
                Text(['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'][i], style: muted),
              ]),
            )),
        ]),
      ),
      const SizedBox(height: 16),
      for (var i = 0; i < cats.length; i++)
        pill(Row(children: [
          SizedBox(width: 90, child: Text(cats[i].$1, style: const TextStyle(fontSize: 12))),
          Expanded(
              child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: (perCat[i] / top(perCat)).clamp(.03, 1.0),
                  child: Container(height: 10, decoration: glass(cats[i].$2, 5)))),
          const SizedBox(width: 8),
          Text('${h(perCat[i])} ساعت', style: muted),
        ])),
      pill(Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('کارهای باقی‌مانده'), Text(fa(open), style: const TextStyle(fontSize: 22))]), color: cats[3].$2),
    ]);
  }

  Future<void> openTerm() async {
    final added = await Navigator.push<List<Map<String, dynamic>>>(context, MaterialPageRoute(builder: (_) => const Term()));
    if (added == null) return;
    items.addAll(added);
    save();
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final g = view == 0 ? (shown ?? sel) : view == 5 ? week : sel;
    final j = Jalali.fromDateTime(g);
    const hm = ['محرم', 'صفر', 'ربیع‌الاول', 'ربیع‌الثانی', 'جمادی‌الاول', 'جمادی‌الثانی', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذی‌القعده', 'ذی‌الحجه'];
    const gm = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final addDay = sel;
    final body = switch (view) {
      0 => weekView(),
      1 => dayView(),
      2 => monthView(),
      3 => yearView(),
      4 => listView(30),
      _ => statsView(),
    };
    Widget arrow(IconData i, int n) => IconButton(visualDensity: VisualDensity.compact, onPressed: () => move(n), icon: Icon(i, size: 18));
    Widget nav(String name, IconData icon, int v) => Expanded(
        child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () {
              if (v == -2) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const Categories())).then((_) => save());
              } else if (v < 0) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const About()));
              } else {
                setState(() {
      view = v;
      shown = null;
    });
              }
            },
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 20, color: view == v ? const Color(0xFF8AB4FF) : const Color(0xFFA4ABC4)),
              Text(name, style: const TextStyle(fontSize: 10)),
            ])));
    return Scaffold(
      body: SafeArea(
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(children: [
              Row(children: [
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FittedBox(child: Text(view == 3 ? fa(j.year) : '${j.formatter.mN} ${fa(j.year)}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700))),
                  Text('${hm[(hijriDay(g, month: true) - 1) % 12]}   ${gm[g.month - 1]} ${g.year}', style: muted),
                ])),
                arrow(Icons.arrow_back_ios, -1),
                arrow(Icons.arrow_forward_ios, 1),
                PopupMenuButton<int>(
                  onSelected: (v) => setState(() {
      view = v;
      shown = null;
    }),
                  itemBuilder: (_) => [for (var i = 0; i < 6; i++) PopupMenuItem(value: i, child: Text(views[i]))],
                  child: Container(height: 44, padding: const EdgeInsets.symmetric(horizontal: 14), decoration: glass(violet, 22), child: Center(widthFactor: 1, child: Text('${views[view]} ▾'))),
                ),
              ]),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final c in cats) ...[
                    Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: c.$2)),
                    const SizedBox(width: 4),
                    Text(c.$1, style: const TextStyle(fontSize: 11)),
                    const SizedBox(width: 12),
                  ]
                ]),
              ),
              const SizedBox(height: 8),
              Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 80), child: body)),
            ]),
          ),
          PositionedDirectional(
            start: 12, end: 84, bottom: 12, height: 60,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Material(
                  type: MaterialType.transparency,
                  child: Ink(
                      decoration: glass(Colors.white, 30),
                      child: Row(children: [
                        nav('هفته', Icons.calendar_view_week_outlined, 0),
                        nav('برنامه', Icons.list_rounded, 4),
                        nav('آمار', Icons.bar_chart_rounded, 5),
                        nav('دسته‌ها', Icons.palette_outlined, -2),
                        nav('درباره', Icons.info_outline, -1),
                      ])),
                ),
              ),
            ),
          ),
          PositionedDirectional(end: 12, bottom: 82, child: tap(const Text('امروز', style: TextStyle(fontSize: 12)), () => goTo(DateTime.now()), h: 42, w: 62)),
          PositionedDirectional(end: 13, bottom: 12, child: tap(const Icon(Icons.add, size: 30), () => addMenu(addDay), color: const Color(0xFF6A7CFF), h: 60, w: 60, r: 30)),
        ]),
      ),
    );
  }
}

class Term extends StatefulWidget {
  const Term({super.key});
  @override
  State<Term> createState() => _TermState();
}

class _TermState extends State<Term> {
  DateTime start = DateTime.now();
  late DateTime end = addDays(start, 112);
  final classes = <Map<String, dynamic>>[];

  String label(DateTime d) {
    final j = Jalali.fromDateTime(d);
    return '${fa(j.day)} ${j.formatter.mN} ${fa(j.year)}';
  }

  Widget dateField(String name, DateTime value, void Function(DateTime) set) => Expanded(
      child: tap(Text('$name: ${label(value)}', style: const TextStyle(fontSize: 11)), () async {
        final picked = await pickJalali(context, value);
        if (picked != null) setState(() => set(picked));
      }));

  Future<void> addClass() async {
    final name = TextEditingController(), place = TextEditingController();
    final days = <int>{};
    var from = 480, to = 600, stars = 3;
    await showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
              Widget time(int v, void Function(int) done) => TextButton(
                  onPressed: () async {
                    final t = await showTimePicker(context: ctx, initialTime: TimeOfDay(hour: v ~/ 60, minute: v % 60));
                    if (t != null) set(() => done(t.hour * 60 + t.minute));
                  },
                  child: Text(clock(v)));
              return AlertDialog(
                title: const Text('کلاس'),
                content: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextField(controller: name, decoration: const InputDecoration(labelText: 'نام درس')),
                    TextField(controller: place, decoration: const InputDecoration(labelText: 'مکان')),
                    Wrap(spacing: 4, children: [
                      for (var i = 0; i < 7; i++)
                        FilterChip(label: Text(weekDays[i]), selected: days.contains(i), onSelected: (v) => set(() => v ? days.add(i) : days.remove(i)))
                    ]),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [time(from, (v) => from = v), const Text('تا'), time(to, (v) => to = v)]),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (var i = 1; i <= 5; i++)
                        GestureDetector(onTap: () => set(() => stars = i), child: Icon(i <= stars ? Icons.star : Icons.star_border, color: const Color(0xFFFFC98A)))
                    ]),
                  ]),
                ),
                actions: [
                  TextButton(
                      onPressed: () {
                        if (days.isEmpty || from < 480 || to <= from) return;
                        setState(() => classes.add({
                              'title': name.text.trim().isEmpty ? 'کلاس' : name.text.trim(),
                              'place': place.text.trim(), 'days': days, 'start': from, 'end': to, 'stars': stars,
                            }));
                        Navigator.pop(ctx);
                      },
                      child: const Text('افزودن')),
                ],
              );
            }));
  }

  void finish() {
    final out = <Map<String, dynamic>>[];
    final from = DateTime(start.year, start.month, start.day);
    for (final c in classes) {
      for (final day in c['days'] as Set<int>) {
        final first = addDays(from, (day - (from.weekday + 1) % 7 + 7) % 7);
        final span = DateTime.utc(end.year, end.month, end.day).difference(DateTime.utc(first.year, first.month, first.day)).inDays;
        if (span < 0) continue;
        out.add({
          'title': c['title'], 'place': c['place'], 'start': c['start'], 'end': c['end'], 'stars': c['stars'],
          'cat': 0, 'weeks': span ~/ 7 + 1, 'date': first.toIso8601String(), 'done': [],
        });
      }
    }
    Navigator.pop(context, out);
  }

  @override
  Widget build(BuildContext context) => Container(
      decoration: background,
      child: Scaffold(
          appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('برنامه‌ی ترم')),
          body: SafeArea(
              child: ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [dateField('شروع', start, (d) => start = d), const SizedBox(width: 8), dateField('پایان', end, (d) => end = d)]),
            const SizedBox(height: 16),
            for (final c in classes)
              Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: glass(cats[0].$2),
                  child: ListTile(
                      title: Text(c['title']),
                      subtitle: Text('${(c['days'] as Set<int>).map((i) => weekDays[i]).join(' و ')}  ${clock(c['start'])} تا ${clock(c['end'])}\n${c['place']}'),
                      trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => classes.remove(c))))),
            tap(const Text('+ افزودن کلاس'), addClass),
            const SizedBox(height: 16),
            tap(const Text('ثبت برنامه‌ی ترم'), () {
              if (classes.isNotEmpty) finish();
            }, color: violet, h: 54),
          ]))));
}

Future<DateTime?> pickJalali(BuildContext context, DateTime initial) {
  var shown = Jalali.fromDateTime(initial);
  shown = Jalali(shown.year, shown.month, 1);
  return showDialog<DateTime>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
            void move(int n) {
              final m = shown.year * 12 + shown.month - 1 + n;
              set(() => shown = Jalali(m ~/ 12, m % 12 + 1, 1));
            }

            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      IconButton(onPressed: () => move(-1), icon: const Icon(Icons.arrow_back_ios, size: 16)),
                      Text('${shown.formatter.mN} ${fa(shown.year)}'),
                      IconButton(onPressed: () => move(1), icon: const Icon(Icons.arrow_forward_ios, size: 16)),
                    ]),
                    for (var row = 0; row < 6; row++)
                      Row(children: [
                        for (var col = 0; col < 7; col++)
                          Expanded(
                              child: Builder(builder: (_) {
                            final n = row * 7 + col - shown.weekDay + 2;
                            if (n < 1 || n > shown.monthLength) return const SizedBox(height: 40);
                            return InkWell(
                                onTap: () => Navigator.pop(ctx, Jalali(shown.year, shown.month, n).toDateTime()),
                                child: SizedBox(height: 40, child: Center(child: Text(fa(n)))));
                          })),
                      ]),
                  ]),
                ),
              ),
            );
          }));
}

class Categories extends StatefulWidget {
  const Categories({super.key});
  @override
  State<Categories> createState() => _CategoriesState();
}

class _CategoriesState extends State<Categories> {
  Future<void> editCat([int? i]) async {
    final name = TextEditingController(text: i == null ? '' : catData[i][0]);
    int color = i == null ? palette[5] : catData[i][1], icon = i == null ? 5 : catData[i][2];
    await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, set) => Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
                  child: SingleChildScrollView(
                    child: Column(children: [
                      TextField(controller: name, decoration: const InputDecoration(labelText: 'نام دسته')),
                      const SizedBox(height: 16),
                      Wrap(spacing: 10, runSpacing: 10, children: [
                        for (final c in palette)
                          GestureDetector(
                              onTap: () => set(() => color = c),
                              child: CircleAvatar(radius: 17, backgroundColor: Color(c), child: c == color ? const Icon(Icons.check, color: Colors.black) : null))
                      ]),
                      const SizedBox(height: 16),
                      Wrap(children: [
                        for (var n = 0; n < iconSet.length; n++)
                          IconButton(onPressed: () => set(() => icon = n), icon: Icon(iconSet[n], color: n == icon ? Color(color) : Colors.white54))
                      ]),
                      const SizedBox(height: 12),
                      tap(const Text('ذخیره'), () {
                        if (name.text.trim().isEmpty) return;
                        final row = [name.text.trim(), color, icon];
                        setState(() {
                          if (i == null) {
                            catData.add(row);
                          } else {
                            catData[i] = row;
                          }
                        });
                        Navigator.pop(ctx);
                      }, color: Color(color)),
                    ]),
                  ),
                )));
  }

  @override
  Widget build(BuildContext context) => Container(
      decoration: background,
      child: Scaffold(
          appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('دسته‌ها')),
          body: SafeArea(
              child: ListView(padding: const EdgeInsets.all(16), children: [
            for (var i = 0; i < cats.length; i++)
              Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: glass(cats[i].$2),
                  child: ListTile(leading: Icon(cats[i].$3, color: cats[i].$2), title: Text(cats[i].$1), trailing: const Icon(Icons.edit_outlined), onTap: () => editCat(i))),
            tap(const Text('+ دسته‌ی جدید'), () => editCat()),
          ]))));
}
