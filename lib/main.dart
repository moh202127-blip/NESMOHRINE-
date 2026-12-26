 import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تفعيل تدوير الشاشة في كل الاتجاهات
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const MyApp());
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MushafWarshProApp());
}

class Reciter {
  final String id;
  final String name;
  final String riwayah;
  final String serverUrl;

  const Reciter({
    required this.id,
    required this.name,
    required this.riwayah,
    required this.serverUrl,
  });
}

const List<Reciter> top50Reciters = [
  Reciter(id: 'yassin', name: 'ياسين الجزائري', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'kouchi', name: 'العيون الكوشي', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'qazabri', name: 'عمر القزابري', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'husr_warsh', name: 'محمود خليل الحصري', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'abdelbaset_warsh', name: 'عبد الباسط عبد الصمد', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ibrahim_dosari', name: 'إبراهيم الدوسري', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'rashid_belalya', name: 'رشيد بلعالية', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'mishary', name: 'مشاري راشد العفاسي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'sudais', name: 'عبد الرحمن السديس', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'shuraim', name: 'سعود الشريم', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'maher', name: 'ماهر المعيقلي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'minshawi', name: 'محمد صديق المنشاوي', riwayah: 'حفص - مجود', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'minshawi_m', name: 'محمد صديق المنشاوي', riwayah: 'حفص - مرتل', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'husary', name: 'محمود خليل الحصري', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'abdelbaset', name: 'عبد الباسط عبد الصمد', riwayah: 'حفص - مرتل', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'abdelbaset_m', name: 'عبد الباسط عبد الصمد', riwayah: 'حفص - مجود', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ajmy', name: 'أحمد بن علي العجمي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ghamdi', name: 'سعد الغامدي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'dosari', name: 'ياسر الدوسري', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'qatami', name: 'ناصر القطامي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'juhany', name: 'عبد الله عواد الجهني', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'hudhaify', name: 'علي بن عبد الرحمن الحذيفي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'tablawi', name: 'محمد محمود الطبلاوي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'mustafa_ismail', name: 'مصطفى إسماعيل', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'banna', name: 'محمود علي البنا', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ayyub', name: 'محمد أيوب', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'jibril', name: 'محمد جبريل', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'shatri', name: 'أبو بكر الشاطري', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'fares', name: 'فارس عباد', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'idrees', name: 'إدريس أبكر', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'luhaidan', name: 'محمد اللحيدان', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'baleela', name: 'بندر بليلة', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'dosari_abd', name: 'عبد الله كامل', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'khaled_jalil', name: 'خالد الجليل', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'mansoor', name: 'منصور السالمي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'hazza', name: 'هزاع البلوشي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'islam_sobhi', name: 'إسلام صبحي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'raad', name: 'رعد محمد الكردي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'salah_bukhatir', name: 'صلاح بو خاطر', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'salah_budair', name: 'صلاح البدير', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'abdullah_basfar', name: 'عبد الله بصفر', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'abdullah_matrood', name: 'عبد الله المطرود', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ali_jaber', name: 'علي جابر', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'hani_rifai', name: 'هاني الرفاعي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'tawfeeq', name: 'توفيق الصايغ', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'khalifa', name: 'خليفة الطنيجي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'akram', name: 'أكرم العلاقمي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'sahl', name: 'سهل ياسين', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'zaki', name: 'زكي داغستاني', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'muhaisny', name: 'محمد المحيسني', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
];

class AyahItem {
  final int surahNumber;
  final String surahName;
  final int totalAyahsInSurah;
  final int numberInSurah;
  final String text;
  final int page;
  final int juz;

  AyahItem({
    required this.surahNumber,
    required this.surahName,
    required this.totalAyahsInSurah,
    required this.numberInSurah,
    required this.text,
    required this.page,
    required this.juz,
  });
}

class SurahSummary {
  final int number;
  final String name;
  final int totalAyahs;
  final int startPage;
  final String revelationType;

  SurahSummary({
    required this.number,
    required this.name,
    required this.totalAyahs,
    required this.startPage,
    required this.revelationType,
  });
}

class MushafWarshProApp extends StatelessWidget {
  const MushafWarshProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'المصحف الشريف - رواية ورش',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MushafPageViewerScreen(),
      ),
    );
  }
}

class MushafPageViewerScreen extends StatefulWidget {
  const MushafPageViewerScreen({super.key});

  @override
  State<MushafPageViewerScreen> createState() => _MushafPageViewerScreenState();
}

class _MushafPageViewerScreenState extends State<MushafPageViewerScreen> {
  late PageController _pageController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isLoading = true;
  bool _showOverlayMenu = false;
  bool _isNightMode = false;
  bool _isPlaying = false;
  bool _isDownloading = false;
  bool _isDownloadedOffline = false;
  String? _errorMessage;

  Map<int, List<AyahItem>> _pagesMap = {};
  List<SurahSummary> _surahsList = [];
  Map<int, int> _juzStartPage = {};

  int _currentPage = 1;
  double _pageOffset = 0.0;
  int _bookmarkedPage = 1;
  int _selectedReciterIndex = 0;
  double _fontSize = 25.0;

  @override
  void initState() {
    super.initState();
    _setupAudio();
    _loadMushafPages();
  }

  void _setupAudio() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state == PlayerState.playing);
      }
    });
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    });
  }

  Future<void> _loadMushafPages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPage = prefs.getInt('last_page') ?? 1;
      final savedBookmark = prefs.getInt('bookmarked_page') ?? 1;
      final savedReciter = prefs.getInt('last_reciter') ?? 0;
      final savedNightMode = prefs.getBool('night_mode') ?? false;
      final savedFontSize = prefs.getDouble('mushaf_font_size') ?? 25.0;

      final String jsonString =
          await rootBundle.loadString('assets/quran_warsh.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> surahsJson = jsonData['data']['surahs'];

      Map<int, List<AyahItem>> tempPages = {};
      List<SurahSummary> tempSurahs = [];
      Map<int, int> tempJuz = {};

      for (var s in surahsJson) {
        int sNum = s['number'];
        String sName = s['name'];
        String revType = s['revelationType'];
        List<dynamic> ayahs = s['ayahs'];

        if (ayahs.isNotEmpty) {
          tempSurahs.add(SurahSummary(
            number: sNum,
            name: sName,
            totalAyahs: ayahs.length,
            startPage: ayahs.first['page'] ?? 1,
            revelationType: revType,
          ));
        }

        for (var a in ayahs) {
          int pageNum = a['page'] ?? 1;
          int juzNum = a['juz'] ?? 1;
          if (!tempJuz.containsKey(juzNum)) {
            tempJuz[juzNum] = pageNum;
          }

          tempPages.putIfAbsent(pageNum, () => []).add(AyahItem(
                surahNumber: sNum,
                surahName: sName,
                totalAyahsInSurah: ayahs.length,
                numberInSurah: a['numberInSurah'],
                text: a['text'],
                page: pageNum,
                juz: juzNum,
              ));
        }
      }

      int validStartPage = savedPage.clamp(1, 604);
      _pageController = PageController(initialPage: validStartPage - 1);
      _pageOffset = (validStartPage - 1).toDouble();
      _pageController.addListener(() {
        if (mounted && _pageController.hasClients) {
          setState(() {
            _pageOffset = _pageController.page ?? 0.0;
          });
        }
      });

      setState(() {
        _pagesMap = tempPages;
        _surahsList = tempSurahs;
        _juzStartPage = tempJuz;
        _currentPage = validStartPage;
        _bookmarkedPage = savedBookmark;
        _selectedReciterIndex = savedReciter.clamp(0, top50Reciters.length - 1);
        _isNightMode = savedNightMode;
        _fontSize = savedFontSize.clamp(18.0, 42.0);
        _isLoading = false;
      });
      await _checkIfSurahDownloaded();
    } catch (e) {
      setState(() {
        _errorMessage = 'تعذر تحميل بيانات المصحف المحلية';
        _isLoading = false;
      });
    }
  }

  Future<void> _changeFontSize(double delta) async {
    final newSize = (_fontSize + delta).clamp(18.0, 42.0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('mushaf_font_size', newSize);
    setState(() => _fontSize = newSize);
  }

  int _getCurrentSurahNumber() {
    final ayahs = _pagesMap[_currentPage];
    if (ayahs != null && ayahs.isNotEmpty) {
      return ayahs.first.surahNumber;
    }
    return 1;
  }

  String _getCurrentSurahName() {
    final ayahs = _pagesMap[_currentPage];
    if (ayahs != null && ayahs.isNotEmpty) {
      return ayahs.last.surahName;
    }
    return 'سُورَةُ ٱلْفَاتِحَةِ';
  }

  int _getCurrentJuz() {
    final ayahs = _pagesMap[_currentPage];
    if (ayahs != null && ayahs.isNotEmpty) {
      return ayahs.first.juz;
    }
    return 1;
  }

  Future<String> _getLocalAudioPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final reciter = top50Reciters[_selectedReciterIndex];
    final surahNum = _getCurrentSurahNumber().toString().padLeft(3, '0');
    return '${dir.path}/${reciter.id}_$surahNum.mp3';
  }

  Future<void> _checkIfSurahDownloaded() async {
    final path = await _getLocalAudioPath();
    final exists = await File(path).exists();
    if (mounted) {
      setState(() => _isDownloadedOffline = exists);
    }
  }

  Future<void> _downloadCurrentSurah() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final reciter = top50Reciters[_selectedReciterIndex];
      final surahNum = _getCurrentSurahNumber().toString().padLeft(3, '0');
      final url = '${reciter.serverUrl}/$surahNum.mp3';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final path = await _getLocalAudioPath();
        await File(path).writeAsBytes(response.bodyBytes);
        if (mounted) {
          setState(() {
            _isDownloadedOffline = true;
            _isDownloading = false;
          });
          _showSnack('تم تحميل السورة بنجاح! تعمل الآن بدون إنترنت');
        }
      } else {
        throw Exception();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDownloading = false);
        _showSnack('تأكد من الاتصال بالإنترنت لتحميل التلاوة أول مرة');
      }
    }
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
      return;
    }

    try {
      final localPath = await _getLocalAudioPath();
      if (await File(localPath).exists()) {
        await _audioPlayer.play(DeviceFileSource(localPath));
      } else {
        final reciter = top50Reciters[_selectedReciterIndex];
        final surahNum = _getCurrentSurahNumber().toString().padLeft(3, '0');
        final url = '${reciter.serverUrl}/$surahNum.mp3';
        await _audioPlayer.play(UrlSource(url));
      }
    } catch (e) {
      _showSnack('يرجى تحميل السورة مسبقاً أو الاتصال بالإنترنت');
    }
  }

  void _jumpToPage(int page) async {
    int target = page.clamp(1, 604);
    if (_isPlaying) await _audioPlayer.stop();
    _pageController.animateToPage(
      target - 1,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, textDirection: TextDirection.rtl),
        backgroundColor: const Color(0xFF1B1B1B),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _toArabicNumbers(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String numStr = number.toString();
    for (int i = 0; i < english.length; i++) {
      numStr = numStr.replaceAll(english[i], arabic[i]);
    }
    return numStr;
  }

  String _juzArabicName(int juz) {
    const names = [
      '', 'الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس',
      'السابع', 'الثامن', 'التاسع', 'العاشر', 'الحادي عشر', 'الثاني عشر',
      'الثالث عشر', 'الرابع عشر', 'الخامس عشر', 'السادس عشر', 'السابع عشر',
      'الثامن عشر', 'التاسع عشر', 'العشرون', 'الحادي والعشرون', 'الثاني والعشرون',
      'الثالث والعشرون', 'الرابع والعشرون', 'الخامس والعشرون', 'السادس والعشرون',
      'السابع والعشرون', 'الثامن والعشرون', 'التاسع والعشرون', 'الثلاثون'
    ];
    return (juz >= 1 && juz <= 30) ? names[juz] : _toArabicNumbers(juz);
  }

  String _cleanAyahText(AyahItem ayah) {
    String text = ayah.text.replaceAll('\n', ' ').replaceAll('\r', ' ').trim();
    if (ayah.surahNumber != 1 && ayah.numberInSurah == 1) {
      final basmalahRegex =
          RegExp(r'^بِسْمِ\s+ٱللَّهِ\s+ٱلرَّحْمَٰنِ\s+ٱلرَّحِيمِ\s*');
      text = text.replaceFirst(basmalahRegex, '');
      if (text.startsWith('بِسْمِ')) {
        int index = text.indexOf('ٱلرَّحِيمِ');
        if (index != -1) {
          text = text.substring(index + 'ٱلرَّحِيمِ'.length).trim();
        }
      }
    }
    return text;
  }

  List<InlineSpan> _buildHighlightedAyahSpans(String text, Color defaultColor) {
    final redColor =
        _isNightMode ? const Color(0xFFFF6B6B) : const Color(0xFFB71C1C);
    final words = text.split(' ');
    List<InlineSpan> spans = [];

    for (int i = 0; i < words.length; i++) {
      final w = words[i];
      if (w.isEmpty) continue;
      bool isDivineName = w.contains('ٱللَّهِ') ||
          w.contains('ٱللَّهُ') ||
          w.contains('ٱللَّهَ') ||
          w.contains('لِلَّهِ') ||
          w.contains('بِٱللَّهِ') ||
          w.contains('رَبِّ') ||
          w.contains('رَبَّنَا') ||
          w.contains('رَبُّ');

      spans.add(TextSpan(
        text: '$w ',
        style: TextStyle(
          fontFamily: 'MushafFont',
          color: isDivineName ? redColor : defaultColor,
        ),
      ));
    }
    return spans;
  }

  void _openSurahsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(14.0),
              child: Text(
                'فهرس السور (رواية ورش)',
                style: TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: _surahsList.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white12, height: 1),
                itemBuilder: (context, index) {
                  final s = _surahsList[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF2E5A36),
                      child: Text(_toArabicNumbers(s.number),
                          style: const TextStyle(color: Colors.white)),
                    ),
                    title: Text(s.name,
                        style: const TextStyle(
                            fontFamily: 'MushafFont',
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${s.revelationType == 'Meccan' ? 'مكية' : 'مدنية'} • آياتها ${_toArabicNumbers(s.totalAyahs)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: Text('صفحة ${_toArabicNumbers(s.startPage)}',
                        style: const TextStyle(color: Color(0xFFD4AF37))),
                    onTap: () {
                      Navigator.pop(context);
                      _jumpToPage(s.startPage);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openJuzModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(14.0),
              child: Text(
                'أجزاء القرآن الكريم',
                style: TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: 30,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white12, height: 1),
                itemBuilder: (context, index) {
                  int juzNum = index + 1;
                  int page = _juzStartPage[juzNum] ?? 1;
                  return ListTile(
                    title: Text('الجزء ${_juzArabicName(juzNum)}',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 17)),
                    trailing: Text('صفحة ${_toArabicNumbers(page)}',
                        style: const TextStyle(color: Color(0xFFD4AF37))),
                    onTap: () {
                      Navigator.pop(context);
                      _jumpToPage(page);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openPagesModal() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text('الانتقال إلى صفحة',
              style: TextStyle(color: Color(0xFFD4AF37))),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white, fontSize: 18),
            decoration: const InputDecoration(
              hintText: 'أدخل رقم الصفحة (1 - 604)',
              hintStyle: TextStyle(color: Colors.white54),
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFD4AF37))),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37)),
              onPressed: () {
                int? p = int.tryParse(controller.text);
                Navigator.pop(context);
                if (p != null && p >= 1 && p <= 604) {
                  _jumpToPage(p);
                } else {
                  _showSnack('يرجى إدخال رقم صفحة صحيح بين 1 و 604');
                }
              },
              child: const Text('انتقال',
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _openSearchModal() {
    String query = '';
    List<AyahItem> results = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A1A),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          void search(String text) {
            query = text.trim();
            if (query.length < 2) {
              setModalState(() => results = []);
              return;
            }
            List<AyahItem> found = [];
            _pagesMap.forEach((_, ayahs) {
              for (var a in ayahs) {
                if (a.text.contains(query)) {
                  found.add(a);
                }
              }
            });
            setModalState(() => results = found.take(50).toList());
          }

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    onChanged: search,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن كلمة أو آية في المصحف...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon:
                          const Icon(Icons.search, color: Color(0xFFD4AF37)),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: results.isEmpty
                        ? Center(
                            child: Text(
                              query.isEmpty
                                  ? 'اكتب كلمة للبحث في القرآن الكريم بدون نت'
                                  : 'لا توجد نتائج مطابقة',
                              style: const TextStyle(color: Colors.white60),
                            ),
                          )
                        : ListView.separated(
                            itemCount: results.length,
                            separatorBuilder: (_, __) =>
                                const Divider(color: Colors.white12),
                            itemBuilder: (context, index) {
                              final item = results[index];
                              return ListTile(
                                title: Text(
                                  item.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontFamily: 'MushafFont',
                                      color: Colors.white,
                                      fontSize: 18),
                                ),
                                subtitle: Text(
                                  '${item.surahName} • آية ${_toArabicNumbers(item.numberInSurah)} • صفحة ${_toArabicNumbers(item.page)}',
                                  style:
                                      const TextStyle(color: Color(0xFFD4AF37)),
                                ),
                                onTap: () {
                                  Navigator.pop(context);
                                  _jumpToPage(item.page);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openRecitersModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(14.0),
              child: Text(
                'أفضل 50 قارئاً للقرآن الكريم',
                style: TextStyle(
                    color: Color(0xFFD4AF37),
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: top50Reciters.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white12, height: 1),
                itemBuilder: (context, index) {
                  final r = top50Reciters[index];
                  final selected = index == _selectedReciterIndex;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: selected
                          ? const Color(0xFFD4AF37)
                          : const Color(0xFF2E5A36),
                      child: Text(_toArabicNumbers(index + 1),
                          style: TextStyle(
                              color: selected ? Colors.black : Colors.white)),
                    ),
                    title: Text(r.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    subtitle: Text('برواية: ${r.riwayah}',
                        style: const TextStyle(color: Colors.white70)),
                    trailing: selected
                        ? const Icon(Icons.check_circle,
                            color: Color(0xFFD4AF37))
                        : null,
                    onTap: () async {
                      Navigator.pop(context);
                      if (_isPlaying) await _audioPlayer.stop();
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setInt('last_reciter', index);
                      setState(() => _selectedReciterIndex = index);
                      await _checkIfSurahDownloaded();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahOrnamentHeader(AyahItem firstAyah) {
    final bgColor =
        _isNightMode ? const Color(0xFF252525) : const Color(0xFFF3E8D2);
    final borderColor =
        _isNightMode ? const Color(0xFFD4AF37) : const Color(0xFF6D4C41);
    final textColor = _isNightMode ? Colors.white : const Color(0xFF1B1B1B);

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6, bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isNightMode ? Colors.black26 : const Color(0xFFFDF8EE),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Column(
                  children: [
                    Text('ترتيبها',
                        style: TextStyle(fontSize: 9, color: textColor)),
                    Text(
                      _toArabicNumbers(firstAyah.surahNumber),
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor),
                    ),
                  ],
                ),
              ),
              Text(
                firstAyah.surahName,
                style: TextStyle(
                  fontFamily: 'MushafFont',
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isNightMode ? Colors.black26 : const Color(0xFFFDF8EE),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Column(
                  children: [
                    Text('آياتها',
                        style: TextStyle(fontSize: 9, color: textColor)),
                    Text(
                      _toArabicNumbers(firstAyah.totalAyahsInSurah),
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (firstAyah.surahNumber != 1 && firstAyah.surahNumber != 9)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'MushafFont',
                fontSize: _fontSize + 2,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSingleMushafPage(int pageNumber) {
    final ayahs = _pagesMap[pageNumber] ?? [];
    final bgColor =
        _isNightMode ? const Color(0xFF141414) : const Color(0xFFFDF8EE);
    final textColor =
        _isNightMode ? const Color(0xFFECECEC) : const Color(0xFF111111);
    final ayahBadgeColor =
        _isNightMode ? const Color(0xFFD4AF37) : const Color(0xFF5D4037);

    List<Widget> pageContentWidgets = [];
    List<InlineSpan> currentTextSpans = [];

    void flushSpans() {
      if (currentTextSpans.isNotEmpty) {
        pageContentWidgets.add(
          RichText(
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
            text: TextSpan(
              style: TextStyle(
                fontFamily: 'MushafFont',
                fontSize: _fontSize,
                height: 1.85,
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
              children: List.from(currentTextSpans),
            ),
          ),
        );
        currentTextSpans.clear();
      }
    }

    for (var ayah in ayahs) {
      if (ayah.numberInSurah == 1) {
        flushSpans();
        pageContentWidgets.add(_buildSurahOrnamentHeader(ayah));
      }

      final cleanText = _cleanAyahText(ayah);
      currentTextSpans.addAll(_buildHighlightedAyahSpans(cleanText, textColor));
      currentTextSpans.add(
        TextSpan(
          text: '﴿${_toArabicNumbers(ayah.numberInSurah)}﴾ ',
          style: TextStyle(
            fontFamily: 'MushafFont',
            color: ayahBadgeColor,
            fontWeight: FontWeight.bold,
            fontSize: _fontSize * 0.88,
          ),
        ),
      );
    }
    flushSpans();

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
        border: Border(
          left: BorderSide(
            color:
                _isNightMode ? Colors.white12 : const Color(0xFFD7CCC8),
            width: 1.5,
          ),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: pageContentWidgets,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFDF8EE),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF5D4037)),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFDF8EE),
        body: Center(
          child: Text(_errorMessage!,
              style: const TextStyle(fontSize: 18, color: Colors.red)),
        ),
      );
    }

    final currentReciter = top50Reciters[_selectedReciterIndex];

    return Scaffold(
      backgroundColor:
          _isNightMode ? const Color(0xFF141414) : const Color(0xFFFDF8EE),
      body: GestureDetector(
        onTap: () => setState(() => _showOverlayMenu = !_showOverlayMenu),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: 604,
              onPageChanged: (index) async {
                int newPage = index + 1;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('last_page', newPage);
                setState(() => _currentPage = newPage);
                await _checkIfSurahDownloaded();
              },
              itemBuilder: (context, index) {
                double delta = index - _pageOffset;
                double clampedDelta = delta.clamp(-1.0, 1.0);
                double rotationAngle = clampedDelta * (math.pi / 2.2);

                return Transform(
                  alignment: delta >= 0
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(rotationAngle),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildSingleMushafPage(index + 1),
                      if (delta.abs() > 0.01)
                        IgnorePointer(
                          child: Container(
                            color: Colors.black.withOpacity(
                                (delta.abs() * 0.45).clamp(0.0, 0.45)),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

            if (_showOverlayMenu)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 6,
                    bottom: 8,
                    left: 14,
                    right: 14,
                  ),
                  color: Colors.black.withOpacity(0.85),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'الجزء ${_juzArabicName(_getCurrentJuz())}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _toArabicNumbers(_currentPage),
                        style: const TextStyle(
                            color: Color(0xFFD4AF37),
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _getCurrentSurahName(),
                        style: const TextStyle(
                            fontFamily: 'MushafFont',
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),

            if (_showOverlayMenu)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.black.withOpacity(0.90),
                  padding: EdgeInsets.only(
                    top: 6,
                    bottom: MediaQuery.of(context).padding.bottom + 6,
                    left: 8,
                    right: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.search,
                                color: Colors.white, size: 22),
                            onPressed: _openSearchModal,
                          ),
                          InkWell(
                            onTap: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setInt(
                                  'bookmarked_page', _currentPage);
                              setState(() => _bookmarkedPage = _currentPage);
                              _showSnack(
                                  'تم حفظ العلامة عند صفحة ${_toArabicNumbers(_currentPage)}');
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.bookmark_add,
                                    color: Colors.white, size: 19),
                                SizedBox(width: 3),
                                Text('حفظ علامة',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 12.5)),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => _jumpToPage(_bookmarkedPage),
                            child: const Row(
                              children: [
                                Icon(Icons.bookmark,
                                    color: Color(0xFFD4AF37), size: 19),
                                SizedBox(width: 3),
                                Text('انتقال للعلامة',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 12.5)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: () => _changeFontSize(-1.5),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.white38),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('A-',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => _changeFontSize(1.5),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: const Color(0xFFD4AF37)),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('A+',
                                      style: TextStyle(
                                          color: Color(0xFFD4AF37),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: Icon(
                              _isNightMode
                                  ? Icons.wb_sunny
                                  : Icons.nightlight_round,
                              color: Colors.white,
                              size: 21,
                            ),
                            onPressed: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              setState(() => _isNightMode = !_isNightMode);
                              await prefs.setBool('night_mode', _isNightMode);
                            },
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white24, height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          InkWell(
                            onTap: _openSurahsModal,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(Icons.format_list_bulleted,
                                      color: Colors.white, size: 20),
                                  SizedBox(width: 6),
                                  Text('الفهرس',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 14)),
                                ],
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: _openJuzModal,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(Icons.pie_chart_outline,
                                      color: Colors.white, size: 20),
                                  SizedBox(width: 6),
                                  Text('الأجزاء',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 14)),
                                ],
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: _openPagesModal,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(Icons.auto_stories,
                                      color: Colors.white, size: 20),
                                  SizedBox(width: 6),
                                  Text('الصفحات',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 14)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white24, height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: _openRecitersModal,
                              child: Row(
                                children: [
                                  const Icon(Icons.record_voice_over,
                                      color: Color(0xFFD4AF37), size: 20),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      currentReciter.name,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 13.5),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AF37),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                            ),
                            onPressed: _toggleAudio,
                            icon: Icon(
                                _isPlaying ? Icons.stop : Icons.play_arrow,
                                size: 19),
                            label: Text(
                              _isPlaying
                                  ? 'إيقاف'
                                  : (_isDownloadedOffline
                                      ? 'تشغيل (بدون نت)'
                                      : 'استماع'),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12.5),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: _isDownloading
                                ? const SizedBox(
                                    width: 19,
                                    height: 19,
                                    child: CircularProgressIndicator(
                                        color: Color(0xFFD4AF37),
                                        strokeWidth: 2),
                                  )
                                : Icon(
                                    _isDownloadedOffline
                                        ? Icons.offline_pin
                                        : Icons.download_for_offline,
                                    color: _isDownloadedOffline
                                        ? Colors.lightGreenAccent
                                        : Colors.white,
                                  ),
                            tooltip: 'تحميل السورة بدون نت',
                            onPressed: _isDownloadedOffline
                                ? null
                                : _downloadCurrentSurah,
                          ),
                        ],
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
             
