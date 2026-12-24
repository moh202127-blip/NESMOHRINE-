import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const QuranWarshApp());

class QuranWarshApp extends StatelessWidget {
  const QuranWarshApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'القرآن الكريم - رواية ورش',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff176b4d)),
      useMaterial3: true, fontFamily: 'Arial'),
    home: const HomePage(),
  );
}

const surahs = [
'الفاتحة','البقرة','آل عمران','النساء','المائدة','الأنعام','الأعراف','الأنفال','التوبة','يونس',
'هود','يوسف','الرعد','إبراهيم','الحجر','النحل','الإسراء','الكهف','مريم','طه',
'الأنبياء','الحج','المؤمنون','النور','الفرقان','الشعراء','النمل','القصص','العنكبوت','الروم',
'لقمان','السجدة','الأحزاب','سبأ','فاطر','يس','الصافات','ص','الزمر','غافر',
'فصلت','الشورى','الزخرف','الدخان','الجاثية','الأحقاف','محمد','الفتح','الحجرات','ق',
'الذاريات','الطور','النجم','القمر','الرحمن','الواقعة','الحديد','المجادلة','الحشر','الممتحنة',
'الصف','الجمعة','المنافقون','التغابن','الطلاق','التحريم','الملك','القلم','الحاقة','المعارج',
'نوح','الجن','المزمل','المدثر','القيامة','الإنسان','المرسلات','النبأ','النازعات','عبس',
'التكوير','الانفطار','المطففين','الانشقاق','البروج','الطارق','الأعلى','الغاشية','الفجر','البلد',
'الشمس','الليل','الضحى','الشرح','التين','العلق','القدر','البينة','الزلزلة','العاديات',
'القارعة','التكاثر','العصر','الهمزة','الفيل','قريش','الماعون','الكوثر','الكافرون','النصر',
'المسد','الإخلاص','الفلق','الناس'
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  final player = AudioPlayer();
  int selected = 0;
  bool loading = false;
  bool playing = false;
  int? lastRead;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => lastRead = p.getInt('last_surah'));
    });
    player.playerStateStream.listen((s) {
      if (mounted) setState(() => playing = s.playing);
    });
  }
  String audioUrl(int n) =>
      'https://server11.mp3quran.net/qari/${n.toString().padLeft(3, '0')}.mp3';
  Future<void> playSurah() async {
    setState(() => loading = true);
    try {
      await player.setUrl(audioUrl(selected + 1));
      await player.play();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_surah', selected);
      setState(() => lastRead = selected);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تشغيل التلاوة. تحقق من اتصال الإنترنت ومصدر الصوت.')));
    } finally { if (mounted) setState(() => loading = false); }
  }
  @override
  void dispose() { player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('القرآن الكريم - رواية ورش'), centerTitle: true,
      backgroundColor: const Color(0xff176b4d), foregroundColor: Colors.white),
    body: Directionality(textDirection: TextDirection.rtl, child: ListView(
      padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xff176b4d), Color(0xff0b4935)]),
          borderRadius: BorderRadius.circular(20)), child: const Column(children: [
          Icon(Icons.menu_book_rounded, color: Color(0xffffd778), size: 48),
          SizedBox(height: 12), Text('وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
            style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
          SizedBox(height: 8), Text('قراءة واستماع • رواية ورش عن نافع',
            style: TextStyle(color: Colors.white70, fontSize: 16))
        ])),
        const SizedBox(height: 20),
        if (lastRead != null) Card(child: ListTile(
          leading: const Icon(Icons.bookmark, color: Color(0xff176b4d)),
          title: const Text('آخر سورة استمعت إليها'),
          subtitle: Text(surahs[lastRead!]),
          trailing: TextButton(onPressed: () => setState(() => selected = lastRead!),
            child: const Text('متابعة')))),
        const SizedBox(height: 8),
        const Text('اختر السورة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(value: selected, isExpanded: true,
          decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'السورة'),
          items: List.generate(114, (i) => DropdownMenuItem(value: i,
            child: Text('${i + 1}. ${surahs[i]}'))),
          onChanged: (v) { if (v != null) setState(() => selected = v); }),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          Text('سورة ${surahs[selected]}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('التلاوة الصوتية برواية ورش', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: () async { await player.stop(); },
              icon: const Icon(Icons.stop_circle_outlined, size: 36)),
            const SizedBox(width: 20),
            FilledButton.icon(onPressed: loading ? null : (playing ? () => player.pause() : playSurah),
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              label: Text(loading ? 'جارٍ التحميل...' : playing ? 'إيقاف مؤقت' : 'استماع')),
          ])
        ]))),
        const SizedBox(height: 12),
        const Card(child: Padding(padding: EdgeInsets.all(16), child: Column(children: [
          Icon(Icons.info_outline, color: Color(0xff176b4d)),
          SizedBox(height: 8),
          Text('قسم عرض صفحات المصحف سيُربط بنص ورش المعتمد وصفحات المصحف بعد إدراج مصدر موثوق ومرخّص.',
            textAlign: TextAlign.center, style: TextStyle(height: 1.5)),
          SizedBox(height: 6),
          Text('التشغيل الصوتي الحالي يحتاج اتصالًا بالإنترنت. تنزيل الصوت دون إنترنت ميزة مرحلة لاحقة.',
            textAlign: TextAlign.center, style: TextStyle(height: 1.5, color: Colors.black54))
        ]))),
      ])),
  );
}
