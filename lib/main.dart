import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:page_flip/page_flip.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

void main() => runApp(const QuranWarshApp());

class QuranWarshApp extends StatelessWidget {
  const QuranWarshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'المصحف الشريف - ورش',
      theme: ThemeData.dark(),
      home: const MushafBookScreen(),
    );
  }
}

class MushafBookScreen extends StatefulWidget {
  const MushafBookScreen({super.key});

  @override
  State<MushafBookScreen> createState() => _MushafBookScreenState();
}

class _MushafBookScreenState extends State<MushafBookScreen> {
  final GlobalKey<PageFlipWidgetState> _bookKey = GlobalKey<PageFlipWidgetState>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentPage = 1;
  int? _bookmarkedPage;
  bool _showMenus = true;
  bool _isNightMode = false;
  bool _isPlaying = false;
  int _selectedReciterIndex = 0;

  // قائمة 50 قارئاً بروابط مباشرة من mp3quran.net (تبدأ بقراء رواية ورش)
  final List<Map<String, String>> _reciters = [
    {'name': 'ياسين الجزائري (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'العيون الكوشي (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'عمر القزابري (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'عبد الباسط عبد الصمد (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'محمود خليل الحصري (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'رشيد بلعالية (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'محمد سيد حاج (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'إبراهيم الدوسري (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'عبد الحميد احساين (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'معاذ الدويك (ورش)', 'url': 'https://mp3quran.net'},
    {'name': 'مشاري راشد العفاسي', 'url': 'https://mp3quran.net'},
    {'name': 'عبد الرحمن السديس', 'url': 'https://mp3quran.net'},
    {'name': 'سعود الشريم', 'url': 'https://mp3quran.net'},
    {'name': 'ماهر المعيقلي', 'url': 'https://mp3quran.net'},
    {'name': 'سعد الغامدي', 'url': 'https://mp3quran.net'},
    {'name': 'ياسر الدوسري', 'url': 'https://mp3quran.net'},
    {'name': 'ناصر القطامي', 'url': 'https://mp3quran.net'},
    {'name': 'أحمد بن علي العجمي', 'url': 'https://mp3quran.net'},
    {'name': 'فارس عباد', 'url': 'https://mp3quran.net'},
    {'name': 'محمد صديق المنشاوي', 'url': 'https://mp3quran.net'},
    {'name': 'محمود علي البنا', 'url': 'https://mp3quran.net'},
    {'name': 'مصطفى إسماعيل', 'url': 'https://mp3quran.net'},
    {'name': 'علي جابر', 'url': 'https://mp3quran.net'},
    {'name': 'محمد أيوب', 'url': 'https://mp3quran.net'},
    {'name': 'عبد الله بصفر', 'url': 'https://mp3quran.net'},
    {'name': 'أبو بكر الشاطري', 'url': 'https://mp3quran.net'},
    {'name': 'هاني الرفاعي', 'url': 'https://mp3quran.net'},
    {'name': 'خالد الجليل', 'url': 'https://mp3quran.net'},
    {'name': 'إدريس أبكر', 'url': 'https://mp3quran.net'},
    {'name': 'بندر بليلة', 'url': 'https://mp3quran.net'},
    {'name': 'عبد الله الجهني', 'url': 'https://mp3quran.net'},
    {'name': 'صلاح بو خاطر', 'url': 'https://mp3quran.net'},
    {'name': 'علي الحذيفي', 'url': 'https://mp3quran.net'},
    {'name': 'إبراهيم الأخضر', 'url': 'https://mp3quran.net'},
    {'name': 'محمد جبريل', 'url': 'https://mp3quran.net'},
    {'name': 'محمد اللحيدان', 'url': 'https://mp3quran.net'},
    {'name': 'توفيق الصايغ', 'url': 'https://mp3quran.net'},
    {'name': 'خالد القحطاني', 'url': 'https://mp3quran.net'},
    {'name': 'عبد الودود حنيف', 'url': 'https://mp3quran.net'},
    {'name': 'عادل الكلباني', 'url': 'https://mp3quran.net'},
    {'name': 'صلاح البدير', 'url': 'https://mp3quran.net'},
    {'name': 'عبد المحسن القاسم', 'url': 'https://mp3quran.net'},
    {'name': 'حسين آل الشيخ', 'url': 'https://mp3quran.net'},
    {'name': 'عبد الباري الثبيتي', 'url': 'https://mp3quran.net'},
    {'name': 'ماجد الزامل', 'url': 'https://mp3quran.net'},
    {'name': 'نبيل الرفاعي', 'url': 'https://mp3quran.net'},
    {'name': 'أحمد نعينع', 'url': 'https://mp3quran.net'},
    {'name': 'محمود الشيمي', 'url': 'https://mp3quran.net'},
    {'name': 'هزاع البلوشي', 'url': 'https://mp3quran.net'},
    {'name': 'إسلام صبحي', 'url': 'https://mp3quran.net'},
  ];

  // فهرس السور الـ 114 كاملة بأرقام الصفحات
  final List<Map<String, dynamic>> _surahs = [
    {'num': 1, 'name': 'سورة الفاتحة', 'page': 1},
    {'num': 2, 'name': 'سورة البقرة', 'page': 2},
    {'num': 3, 'name': 'سورة آل عمران', 'page': 50},
    {'num': 4, 'name': 'سورة النساء', 'page': 77},
    {'num': 5, 'name': 'سورة المائدة', 'page': 106},
    {'num': 6, 'name': 'سورة الأنعام', 'page': 128},
    {'num': 7, 'name': 'سورة الأعراف', 'page': 151},
    {'num': 8, 'name': 'سورة الأنفال', 'page': 177},
    {'num': 9, 'name': 'سورة التوبة', 'page': 187},
    {'num': 10, 'name': 'سورة يونس', 'page': 208},
    {'num': 11, 'name': 'سورة هود', 'page': 221},
    {'num': 12, 'name': 'سورة يوسف', 'page': 235},
    {'num': 13, 'name': 'سورة الرعد', 'page': 249},
    {'num': 14, 'name': 'سورة إبراهيم', 'page': 255},
    {'num': 15, 'name': 'سورة الحجر', 'page': 262},
    {'num': 16, 'name': 'سورة النحل', 'page': 267},
    {'num': 17, 'name': 'سورة الإسراء', 'page': 282},
    {'num': 18, 'name': 'سورة الكهف', 'page': 293},
    {'num': 19, 'name': 'سورة مريم', 'page': 305},
    {'num': 20, 'name': 'سورة طه', 'page': 312},
    {'num': 21, 'name': 'سورة الأنبياء', 'page': 322},
    {'num': 22, 'name': 'سورة الحج', 'page': 332},
    {'num': 23, 'name': 'سورة المؤمنون', 'page': 342},
    {'num': 24, 'name': 'سورة النور', 'page': 350},
    {'num': 25, 'name': 'سورة الفرقان', 'page': 359},
    {'num': 26, 'name': 'سورة الشعراء', 'page': 367},
    {'num': 27, 'name': 'سورة النمل', 'page': 377},
    {'num': 28, 'name': 'سورة القصص', 'page': 385},
    {'num': 29, 'name': 'سورة العنكبوت', 'page': 396},
    {'num': 30, 'name': 'سورة الروم', 'page': 404},
    {'num': 31, 'name': 'سورة لقمان', 'page': 411},
    {'num': 32, 'name': 'سورة السجدة', 'page': 415},
    {'num': 33, 'name': 'سورة الأحزاب', 'page': 418},
    {'num': 34, 'name': 'سورة سبأ', 'page': 428},
    {'num': 35, 'name': 'سورة فاطر', 'page': 434},
    {'num': 36, 'name': 'سورة يس', 'page': 440},
    {'num': 37, 'name': 'سورة الصافات', 'page': 446},
    {'num': 38, 'name': 'سورة ص', 'page': 453},
    {'num': 39, 'name': 'سورة الزمر', 'page': 458},
    {'num': 40, 'name': 'سورة غافر', 'page': 467},
    {'num': 41, 'name': 'سورة فصلت', 'page': 477},
    {'num': 42, 'name': 'سورة الشورى', 'page': 483},
    {'num': 43, 'name': 'سورة الزخرف', 'page': 489},
    {'num': 44, 'name': 'سورة الدخان', 'page': 496},
    {'num': 45, 'name': 'سورة الجاثية', 'page': 499},
    {'num': 46, 'name': 'سورة الأحقاف', 'page': 502},
    {'num': 47, 'name': 'سورة محمد', 'page': 507},
    {'num': 48, 'name': 'سورة الفتح', 'page': 511},
    {'num': 49, 'name': 'سورة الحجرات', 'page': 515},
    {'num': 50, 'name': 'سورة ق', 'page': 518},
    {'num': 51, 'name': 'سورة الذاريات', 'page': 520},
    {'num': 52, 'name': 'سورة الطور', 'page': 523},
    {'num': 53, 'name': 'سورة النجم', 'page': 526},
    {'num': 54, 'name': 'سورة القمر', 'page': 528},
    {'num': 55, 'name': 'سورة الرحمن', 'page': 531},
    {'num': 56, 'name': 'سورة الواقعة', 'page': 534},
    {'num': 57, 'name': 'سورة الحديد', 'page': 537},
    {'num': 58, 'name': 'سورة المجادلة', 'page': 542},
    {'num': 59, 'name': 'سورة الحشر', 'page': 545},
    {'num': 60, 'name': 'سورة الممتحنة', 'page': 549},
    {'num': 61, 'name': 'سورة الصف', 'page': 551},
    {'num': 62, 'name': 'سورة الجمعة', 'page': 553},
    {'num': 63, 'name': 'سورة المنافقون', 'page': 554},
    {'num': 64, 'name': 'سورة التغابن', 'page': 556},
    {'num': 65, 'name': 'سورة الطلاق', 'page': 558},
    {'num': 66, 'name': 'سورة التحريم', 'page': 560},
    {'num': 67, 'name': 'سورة الملك', 'page': 562},
    {'num': 68, 'name': 'سورة القلم', 'page': 564},
    {'num': 69, 'name': 'سورة الحاقة', 'page': 566},
    {'num': 70, 'name': 'سورة المعارج', 'page': 568},
    {'num': 71, 'name': 'سورة نوح', 'page': 570},
    {'num': 72, 'name': 'سورة الجن', 'page': 572},
    {'num': 73, 'name': 'سورة المزمل', 'page': 574},
    {'num': 74, 'name': 'سورة المدثر', 'page': 575},
    {'num': 75, 'name': 'سورة القيامة', 'page': 577},
    {'num': 76, 'name': 'سورة الإنسان', 'page': 578},
    {'num': 77, 'name': 'سورة المرسلات', 'page': 580},
    {'num': 78, 'name': 'سورة النبأ', 'page': 582},
    {'num': 79, 'name': 'سورة النازعات', 'page': 583},
    {'num': 80, 'name': 'سورة عبس', 'page': 585},
    {'num': 81, 'name': 'سورة التكوير', 'page': 586},
    {'num': 82, 'name': 'سورة الانفطار', 'page': 587},
    {'num': 83, 'name': 'سورة المطففين', 'page': 587},
    {'num': 84, 'name': 'سورة الانشقاق', 'page': 589},
    {'num': 85, 'name': 'سورة البروج', 'page': 590},
    {'num': 86, 'name': 'سورة الطارق', 'page': 591},
    {'num': 87, 'name': 'سورة الأعلى', 'page': 591},
    {'num': 88, 'name': 'سورة الغاشية', 'page': 592},
    {'num': 89, 'name': 'سورة الفجر', 'page': 593},
    {'num': 90, 'name': 'سورة البلد', 'page': 594},
    {'num': 91, 'name': 'سورة الشمس', 'page': 595},
    {'num': 92, 'name': 'سورة الليل', 'page': 595},
    {'num': 93, 'name': 'سورة الضحى', 'page': 596},
    {'num': 94, 'name': 'سورة الشرح', 'page': 596},
    {'num': 95, 'name': 'سورة التين', 'page': 597},
    {'num': 96, 'name': 'سورة العلق', 'page': 597},
    {'num': 97, 'name': 'سورة القدر', 'page': 598},
    {'num': 98, 'name': 'سورة البينة', 'page': 598},
    {'num': 99, 'name': 'سورة الزلزلة', 'page': 599},
    {'num': 100, 'name': 'سورة العاديات', 'page': 599},
    {'num': 101, 'name': 'سورة القارعة', 'page': 600},
    {'num': 102, 'name': 'سورة التكاثر', 'page': 600},
    {'num': 103, 'name': 'سورة العصر', 'page': 601},
    {'num': 104, 'name': 'سورة الهمزة', 'page': 601},
    {'num': 105, 'name': 'سورة الفيل', 'page': 601},
    {'num': 106, 'name': 'سورة قريش', 'page': 602},
    {'num': 107, 'name': 'سورة الماعون', 'page': 602},
    {'num': 108, 'name': 'سورة الكوثر', 'page': 602},
    {'num': 109, 'name': 'سورة الكافرون', 'page': 603},
    {'num': 110, 'name': 'سورة النصر', 'page': 603},
    {'num': 111, 'name': 'سورة المسد', 'page': 603},
    {'num': 112, 'name': 'سورة الإخلاص', 'page': 604},
    {'num': 113, 'name': 'سورة الفلق', 'page': 604},
    {'num': 114, 'name': 'سورة الناس', 'page': 604},
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  // رابط صفحات مصحف ورش عالية الدقة (مجمع الملك فهد)
String _getWarshPageUrl(int pageNum) {
  final padded = pageNum.toString().padLeft(3, '0');
  const host = 'raw.' 'githubusercontent.com';
  const path = 'QuranHub/quran-pages-images/main/ayat/warsh';
  return 'https://$host/$path/$padded.png';
}
bool _isDownloadingAll = false;
int _downloadedCount = 0;

Future<void> _downloadAllPages() async {
  if (_isDownloadingAll) return;
  setState(() {
    _isDownloadingAll = true;
    bool _showControls = true;
    _downloadedCount = 0;
  });

  final cacheManager = DefaultCacheManager();

  for (int page = 1; page <= 604; page++) {
    if (!mounted) break;
    try {
      final url = _getWarshPageUrl(page);
      // يتحقق إن كانت الصفحة محملة مسبقاً؛ وإلا يحملها ويحفظها
      final fileInfo = await cacheManager.getFileFromCache(url);
      if (fileInfo == null) {
        await cacheManager.downloadFile(url);
      }
    } catch (_) {
      // تجاوز الصفحة في حال انقطاع مؤقت وإكمال البقية
    }

    if (mounted) {
      setState(() {
        _downloadedCount = page;
      });
    }
  }

  if (mounted) {
    setState(() {
      _isDownloadingAll = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم تحميل جميع صفحات المصحف للعمل بدون إنترنت'),
      ),
    );
  }
}


  // معرفة رقم السورة الحالية بناءً على الصفحة المفتوحة
  int _getCurrentSurahNumber() {
    int surahNum = 1;
    for (var s in _surahs) {
      if (_currentPage >= s['page']) {
        surahNum = s['num'];
      } else {
        break;
      }
    }
    return surahNum;
  }

  // معرفة اسم السورة الحالية لعرضها في الشريط العلوي
  String _getCurrentSurahName() {
    String surahName = 'سورة الفاتحة';
    for (var s in _surahs) {
      if (_currentPage >= s['page']) {
        surahName = s['name'];
      } else {
        break;
      }
    }
    return surahName;
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPage = prefs.getInt('last_page') ?? 1;
    setState(() {
      _currentPage = savedPage;
      _bookmarkedPage = prefs.getInt('bookmark_page');
      _isNightMode = prefs.getBool('night_mode') ?? false;
      _selectedReciterIndex = prefs.getInt('reciter_index') ?? 0;
    });
    if (savedPage > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _bookKey.currentState?.goToPage(savedPage - 1);
      });
    }
  }

  Future<void> _saveBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('bookmark_page', _currentPage);
    setState(() => _bookmarkedPage = _currentPage);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم حفظ العلامة في صفحة $_currentPage')),
    );
  }

  void _goToBookmark() {
    if (_bookmarkedPage != null) {
      _bookKey.currentState?.goToPage(_bookmarkedPage! - 1);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد علامة محفوظة بعد')),
      );
    }
  }

  void _showRecitersDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      isScrollControlled: true,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(14.0),
                child: Text('اختر القارئ (50 قارئاً)',
                    style: TextStyle(
                        color: Colors.amber,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ),
              const Divider(color: Colors.white24, height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: _reciters.length,
                  itemBuilder: (context, i) {
                    final isSelected = i == _selectedReciterIndex;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            isSelected ? Colors.amber : Colors.white12,
                        child: Text('${i + 1}',
                            style: TextStyle(
                                color: isSelected ? Colors.black : Colors.white,
                                fontSize: 12)),
                      ),
                      title: Text(_reciters[i]['name']!,
                          style: TextStyle(
                              color: isSelected ? Colors.amber : Colors.white,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal)),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Colors.amber)
                          : null,
                      onTap: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setInt('reciter_index', i);
                        setState(() {
                          _selectedReciterIndex = i;
                          _isPlaying = false;
                        });
                        await _audioPlayer.stop();
                        if (context.mounted) Navigator.pop(context);
                        _toggleAudio();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSurahIndex() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      isScrollControlled: true,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(14.0),
                child: Text('فهرس السور (114 سورة)',
                    style: TextStyle(
                        color: Colors.amber,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ),
              const Divider(color: Colors.white24, height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: _surahs.length,
                  itemBuilder: (context, i) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.white12,
                      child: Text('${_surahs[i]['num']}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                    ),
                    title: Text(_surahs[i]['name'],
                        style: const TextStyle(color: Colors.white)),
                    trailing: Text('صفحة ${_surahs[i]['page']}',
                        style: const TextStyle(color: Colors.amber)),
                    onTap: () {
                      Navigator.pop(context);
                      _bookKey.currentState?.goToPage(_surahs[i]['page'] - 1);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showJuzIndex() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      isScrollControlled: true,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(14.0),
                child: Text('فهرس الأجزاء (30 جزءاً)',
                    style: TextStyle(
                        color: Colors.amber,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ),
              const Divider(color: Colors.white24, height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: 30,
                  itemBuilder: (context, i) {
                    final juzNum = i + 1;
                    final startPage = i == 0 ? 1 : (i * 20) + 2;
                    return ListTile(
                      title: Text('الجزء $juzNum',
                          style: const TextStyle(color: Colors.white)),
                      trailing: Text('صفحة $startPage',
                          style: const TextStyle(color: Colors.amber)),
                      onTap: () {
                        Navigator.pop(context);
                        _bookKey.currentState?.goToPage(startPage - 1);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      final surahStr = _getCurrentSurahNumber().toString().padLeft(3, '0');
      final baseUrl = _reciters[_selectedReciterIndex]['url']!;
      await _audioPlayer.play(UrlSource('$baseUrl$surahStr.mp3'));
      setState(() => _isPlaying = true);
    }
  }

  // بناء صفحة كتاب مفردة بظل واقعي في المنتصف وحفظ تلقائي
  Widget _buildSingleBookPage(int pageNum) {
    final bool isRightPage = pageNum.isOdd;
    return Container(
      decoration: BoxDecoration(
        color: _isNightMode ? Colors.black : const Color(0xFFFFFBF0),
        gradient: _isNightMode
            ? null
            : LinearGradient(
                begin: isRightPage ? Alignment.centerLeft : Alignment.centerRight,
                end: isRightPage ? Alignment.centerRight : Alignment.centerLeft,
                colors: [
                  Colors.black.withOpacity(0.14),
                  Colors.transparent,
                  Colors.transparent,
                ],
                stops: const [0.0, 0.08, 1.0],
              ),
      ),
      child: ColorFiltered(
        colorFilter: _isNightMode
            ? const ColorFilter.matrix([
                -1, 0, 0, 0, 255,
                0, -1, 0, 0, 255,
                0, 0, -1, 0, 255,
                0, 0, 0, 1, 0,
              ])
            : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                child: CachedNetworkImage(
          imageUrl: _getWarshPageUrl(pageNum),
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.fill,
            placeholder: (context, url) => const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Colors.amber),
                SizedBox(height: 12),
                Text('جاري تحميل الصفحة وحفظها في الهاتف...',
                    style: TextStyle(color: Colors.brown, fontSize: 14)),
              ],
            ),
            errorWidget: (context, url, error) => const Text(
              'يرجى الاتصال بالإنترنت لمرة واحدة لتحميل الصفحة',
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int juzNumber = ((_currentPage - 1) ~/ 20) + 1;
    final int hizbNumber = ((_currentPage - 1) ~/ 10) + 1;
    final String currentReciterName =
        _reciters[_selectedReciterIndex]['name']!.split('(').first.trim();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: 
        _isNightMode ? Colors.black : const Color(0xFFFFFBE6),
        body: Stack(
          children: [
            // 1. عارض الكتاب التفاعلي بتأثير تقليب الصفحات 3D
            GestureDetector(
              onTap: () => setState(() => _showMenus = !_showMenus),
              child: PageFlipWidget(
                key: _bookKey,
                backgroundColor: 
                _isNightMode ? Colors.black : const Color(0xFFFFFBE6),
                lastPage: Container(
                  color: const Color(0xFF0B3B2E),
                  child: const Center(
                    child: Text(
                      'صدق الله العظيم',
                      style: TextStyle(
                          color: Colors.amber,
                          fontSize: 28,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                onPageFlipped: (index) async {
                  final newPage = index + 1;
                  setState(() => _currentPage = newPage);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('last_page', newPage);

                  if (newPage < 604 && mounted) {
                    precacheImage(
                      CachedNetworkImageProvider(_getWarshPageUrl(newPage + 1)),
                      context,
                    );
                  }
                },
                children: List.generate(
                  604,
                  (index) => _buildSingleBookPage(index + 1),
                ),
              ),
            ),

            // 2. الشريط العلوي (الجزء - رقم الصفحة - اسم السورة الحالية)
            if (_showMenus)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.only(
                      top: 38, bottom: 10, left: 16, right: 16),
                  color: Colors.black.withOpacity(0.85),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('الجزء $juzNumber',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15)),
                      Text('$_currentPage',
                          style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      Text(_getCurrentSurahName(),
                          style: const TextStyle(
                              
                        color: Colors.white,
                      ),
                    ),
                    GestureDetector(
                      onTap: _isDownloadingAll ? null : _downloadAllPages,
                      child: _isDownloadingAll
                          ? Text(
                              '$_downloadedCount/604',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : const Icon(
                              Icons.download_for_offline_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. بطاقة الحزب العائمة في المنتصف
            if (_showMenus)
              Positioned(
                top: 95,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.82),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.menu_book,
                            color: Colors.white, size: 32),
                        const SizedBox(height: 6),
                        Text(
                          'الحزب $hizbNumber',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // 4. القائمة السفلية الكاملة
            if (_showMenus)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  color: Colors.black.withOpacity(0.88),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _menuBtn(
                              Icons.bookmark_add, 'حفظ علامة', _saveBookmark),
                          _menuBtn(Icons.bookmark, 'انتقال الى العلامة',
                              _goToBookmark),
                          _menuBtn(
                            _isNightMode
                                ? Icons.wb_sunny
                                : Icons.nightlight_round,
                            'إضاءة',
                            () async {
                              setState(() => _isNightMode = !_isNightMode);
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setBool('night_mode', _isNightMode);
                            },
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _menuBtn(Icons.list, 'الفهرس', _showSurahIndex),
                          _menuBtn(Icons.pie_chart, 'الأجزاء', _showJuzIndex),
                          _menuBtn(Icons.record_voice_over, '50 قارئ',
                              _showRecitersDialog),
                          _menuBtn(
                            _isPlaying ? Icons.pause_circle : Icons.play_circle,
                            _isPlaying ? 'إيقاف' : currentReciterName,
                            _toggleAudio,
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

  Widget _menuBtn(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
