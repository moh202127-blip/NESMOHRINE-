import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MushafWarshApp());
}

class MushafWarshApp extends StatelessWidget {
  const MushafWarshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'القرآن الكريم - ورش',
      theme: ThemeData(
        primaryColor: const Color(0xFF1B5E20),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

// شاشة الترحيب بالغلاف الأزرق والذهبي
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 600),
            pageBuilder: (_, __, ___) => const Directionality(
              textDirection: TextDirection.rtl,
              child: MushafScreen(),
            ),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D253F),
      body: SizedBox.expand(
        child: Image.asset(
          'assets/cover.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.menu_book_rounded, color: Color(0xFFD4AF37), size: 70),
                SizedBox(height: 16),
                Text(
                  'القرآن الكريم\nبرواية ورش عن نافع',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFD4AF37), fontSize: 26, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late PageController _pageController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentPage = 1;
  int _bookmarkedPage = 1;
  bool _showControls = true;
  bool _isNightMode = false;
  bool _isPlaying = false;
  int _selectedReciterIndex = 0;

  final List<Map<String, dynamic>> _surahs = [
    {"num": 1, "name": "الفاتحة", "page": 1},
    {"num": 2, "name": "البقرة", "page": 2},
    {"num": 3, "name": "آل عمران", "page": 50},
    {"num": 4, "name": "النساء", "page": 77},
    {"num": 5, "name": "المائدة", "page": 106},
    {"num": 6, "name": "الأنعام", "page": 128},
    {"num": 7, "name": "الأعراف", "page": 151},
    {"num": 8, "name": "الأنفال", "page": 177},
    {"num": 9, "name": "التوبة", "page": 187},
    {"num": 10, "name": "يونس", "page": 208},
    {"num": 11, "name": "هود", "page": 221},
    {"num": 12, "name": "يوسف", "page": 235},
    {"num": 13, "name": "الرعد", "page": 249},
    {"num": 14, "name": "إبراهيم", "page": 255},
    {"num": 15, "name": "الحجر", "page": 262},
    {"num": 16, "name": "النحل", "page": 267},
    {"num": 17, "name": "الإسراء", "page": 282},
    {"num": 18, "name": "الكهف", "page": 293},
    {"num": 19, "name": "مريم", "page": 305},
    {"num": 20, "name": "طه", "page": 312},
    {"num": 21, "name": "الأنبياء", "page": 322},
    {"num": 22, "name": "الحج", "page": 332},
    {"num": 23, "name": "المؤمنون", "page": 342},
    {"num": 24, "name": "النور", "page": 350},
    {"num": 25, "name": "الفرقان", "page": 359},
    {"num": 26, "name": "الشعراء", "page": 367},
    {"num": 27, "name": "النمل", "page": 377},
    {"num": 28, "name": "القصص", "page": 385},
    {"num": 29, "name": "العنكبوت", "page": 396},
    {"num": 30, "name": "الروم", "page": 404},
    {"num": 31, "name": "لقمان", "page": 411},
    {"num": 32, "name": "السجدة", "page": 415},
    {"num": 33, "name": "الأحزاب", "page": 418},
    {"num": 34, "name": "سبأ", "page": 428},
    {"num": 35, "name": "فاطر", "page": 434},
    {"num": 36, "name": "يس", "page": 440},
    {"num": 37, "name": "الصافات", "page": 446},
    {"num": 38, "name": "ص", "page": 453},
    {"num": 39, "name": "الزمر", "page": 458},
    {"num": 40, "name": "غافر", "page": 467},
    {"num": 41, "name": "فصلت", "page": 477},
    {"num": 42, "name": "الشورى", "page": 483},
    {"num": 43, "name": "الزخرف", "page": 489},
    {"num": 44, "name": "الدخان", "page": 496},
    {"num": 45, "name": "الجاثية", "page": 499},
    {"num": 46, "name": "الأحقاف", "page": 502},
    {"num": 47, "name": "محمد", "page": 507},
    {"num": 48, "name": "الفتح", "page": 511},
    {"num": 49, "name": "الحجرات", "page": 515},
    {"num": 50, "name": "ق", "page": 518},
    {"num": 51, "name": "الذاريات", "page": 520},
    {"num": 52, "name": "الطور", "page": 523},
    {"num": 53, "name": "النجم", "page": 526},
    {"num": 54, "name": "القمر", "page": 528},
    {"num": 55, "name": "الرحمن", "page": 531},
    {"num": 56, "name": "الواقعة", "page": 534},
    {"num": 57, "name": "الحديد", "page": 537},
    {"num": 58, "name": "المجادلة", "page": 542},
    {"num": 59, "name": "الحشر", "page": 545},
    {"num": 60, "name": "الممتحنة", "page": 549},
    {"num": 61, "name": "الصف", "page": 551},
    {"num": 62, "name": "الجمعة", "page": 553},
    {"num": 63, "name": "المنافقون", "page": 554},
    {"num": 64, "name": "التغابن", "page": 556},
    {"num": 65, "name": "الطلاق", "page": 558},
    {"num": 66, "name": "التحريم", "page": 560},
    {"num": 67, "name": "الملك", "page": 562},
    {"num": 68, "name": "القلم", "page": 564},
    {"num": 69, "name": "الحاقة", "page": 566},
    {"num": 70, "name": "المعارج", "page": 568},
    {"num": 71, "name": "نوح", "page": 570},
    {"num": 72, "name": "الجن", "page": 572},
    {"num": 73, "name": "المزمل", "page": 574},
    {"num": 74, "name": "المدثر", "page": 575},
    {"num": 75, "name": "القيامة", "page": 577},
    {"num": 76, "name": "الإنسان", "page": 578},
    {"num": 77, "name": "المرسلات", "page": 580},
    {"num": 78, "name": "النبأ", "page": 582},
    {"num": 79, "name": "النازعات", "page": 583},
    {"num": 80, "name": "عبس", "page": 585},
    {"num": 81, "name": "التكوير", "page": 586},
    {"num": 82, "name": "الانفطار", "page": 587},
    {"num": 83, "name": "المطففين", "page": 587},
    {"num": 84, "name": "الانشقاق", "page": 589},
    {"num": 85, "name": "البروج", "page": 590},
    {"num": 86, "name": "الطارق", "page": 591},
    {"num": 87, "name": "الأعلى", "page": 591},
    {"num": 88, "name": "الغاشية", "page": 592},
    {"num": 89, "name": "الفجر", "page": 593},
    {"num": 90, "name": "البلد", "page": 594},
    {"num": 91, "name": "الشمس", "page": 595},
    {"num": 92, "name": "الليل", "page": 595},
    {"num": 93, "name": "الضحى", "page": 596},
    {"num": 94, "name": "الشرح", "page": 596},
    {"num": 95, "name": "التين", "page": 597},
    {"num": 96, "name": "العلق", "page": 597},
    {"num": 97, "name": "القدر", "page": 598},
    {"num": 98, "name": "البينة", "page": 598},
    {"num": 99, "name": "الزلزلة", "page": 599},
    {"num": 100, "name": "العاديات", "page": 599},
    {"num": 101, "name": "القارعة", "page": 600},
    {"num": 102, "name": "التكاثر", "page": 600},
    {"num": 103, "name": "العصر", "page": 601},
    {"num": 104, "name": "الهمزة", "page": 601},
    {"num": 105, "name": "الفيل", "page": 601},
    {"num": 106, "name": "قريش", "page": 602},
    {"num": 107, "name": "الماعون", "page": 602},
    {"num": 108, "name": "الكوثر", "page": 602},
    {"num": 109, "name": "الكافرون", "page": 603},
    {"num": 110, "name": "النصر", "page": 603},
    {"num": 111, "name": "المسد", "page": 603},
    {"num": 112, "name": "الإخلاص", "page": 604},
    {"num": 113, "name": "الفلق", "page": 604},
    {"num": 114, "name": "الناس", "page": 604},
  ];

  final List<int> _juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582
  ];

    final List<Map<String, String>> _reciters = [
    {'name': 'ياسين الجزائري (ورش)', 'host': 'server11.mp3quran.net', 'path': '/yassin/'},
    {'name': 'عمر القزابري (ورش)', 'host': 'server9.mp3quran.net', 'path': '/kazabri/'},
    {'name': 'العيون الكوشي (ورش)', 'host': 'server11.mp3quran.net', 'path': '/koshi/'},
    {'name': 'عبد الباسط عبد الصمد (ورش)', 'host': 'server7.mp3quran.net', 'path': '/basit/warsh/'},
    {'name': 'رشيد بلعالية (ورش)', 'host': 'server11.mp3quran.net', 'path': '/blalya/'},
    {'name': 'إبراهيم الدوسري (ورش)', 'host': 'server10.mp3quran.net', 'path': '/ibrahim_dosri_warsh/'},
    {'name': 'مشاري راشد العفاسي', 'host': 'server8.mp3quran.net', 'path': '/afs/'},
    {'name': 'ماهر المعيقلي', 'host': 'server12.mp3quran.net', 'path': '/maher/'},
    {'name': 'عبد الرحمن السديس', 'host': 'server11.mp3quran.net', 'path': '/sds/'},
    {'name': 'سعد الغامدي', 'host': 'server7.mp3quran.net', 'path': '/s_gmd/'},
    {'name': 'ياسر الدوسري', 'host': 'server11.mp3quran.net', 'path': '/yasser/'},
    {'name': 'ناصر القطامي', 'host': 'server6.mp3quran.net', 'path': '/qtm/'},
    {'name': 'فارس عباد', 'host': 'server8.mp3quran.net', 'path': '/frs_a/'},
    {'name': 'أحمد العجمي', 'host': 'server10.mp3quran.net', 'path': '/ajm/'},
    {'name': 'إدريس أبكر', 'host': 'server6.mp3quran.net', 'path': '/abkr/'},
    {'name': 'سعود الشريم', 'host': 'server7.mp3quran.net', 'path': '/shur/'},
    {'name': 'محمد صديق المنشاوي', 'host': 'server10.mp3quran.net', 'path': '/minsh/'},
    {'name': 'محمود خليل الحصري', 'host': 'server13.mp3quran.net', 'path': '/husr/'},
    {'name': 'هزاع البلوشي', 'host': 'server11.mp3quran.net', 'path': '/hazza/'},
    {'name': 'إسلام صبحي', 'host': 'server14.mp3quran.net', 'path': '/islam/Rewayat-Hafs-A-n-Assem/'},
  ];

  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadSavedData();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state == PlayerState.playing);
      }
    });
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final lastPage = prefs.getInt('last_page') ?? 1;
    final bookmark = prefs.getInt('bookmark_page') ?? 1;
    setState(() {
      _currentPage = lastPage;
      _bookmarkedPage = bookmark;
    });
    _pageController.jumpToPage(lastPage - 1);
  }

  Future<void> _saveBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('bookmark_page', _currentPage);
    setState(() => _bookmarkedPage = _currentPage);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ العلامة عند الصفحة $_currentPage'),
          backgroundColor: const Color(0xFF1B5E20),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _goToBookmark() {
    _jumpToPage(_bookmarkedPage);
  }

  void _jumpToPage(int page) {
    final target = page.clamp(1, 604);
    _pageController.jumpToPage(target - 1);
    setState(() => _currentPage = target);
  }

  Map<String, dynamic> _getCurrentSurah() {
    Map<String, dynamic> current = _surahs.first;
    for (var s in _surahs) {
      if (_currentPage >= s['page']) {
        current = s;
      } else {
        break;
      }
    }
    return current;
  }

  int _getCurrentJuz() {
    int juz = 1;
    for (int i = 0; i < _juzStartPages.length; i++) {
      if (_currentPage >= _juzStartPages[i]) {
        juz = i + 1;
      } else {
        break;
      }
    }
    return juz;
  }

    Future<File> _getOfflinePageFile(int pageNumber) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/mushaf_page_$pageNumber.png');
    if (await file.exists()) {
      return file;
    }
    final url = Uri.parse(_getMushafPageUrl(pageNumber));
    final response = await http.get(url);
    if (response.statusCode == 200) {
      await file.writeAsBytes(response.bodyBytes);
    }
    return file;
  }

  }

    Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
      return;
    }
    final surahNum = _getCurrentSurah()['num'].toString().padLeft(3, '0');
    final reciter = _reciters[_selectedReciterIndex];
    final dir = await getApplicationDocumentsDirectory();
    final localFile = File('${dir.path}/reciter_${_selectedReciterIndex}_$surahNum.mp3');

    if (await localFile.exists()) {
      // التشغيل مباشرة من الهاتف بدون إنترنت
      await _audioPlayer.play(DeviceFileSource(localFile.path));
    } else {
      // التحميل لأول مرة وحفظه في الهاتف ثم التشغيل
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('جاري تحميل السورة للاستماع بدون نت...'), duration: Duration(seconds: 2)),
        );
      }
      final url = Uri.https(reciter['host']!, '${reciter['path']}$surahNum.mp3');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        await localFile.writeAsBytes(response.bodyBytes);
        await _audioPlayer.play(DeviceFileSource(localFile.path));
      }
    }
  }

    }
    final surahNum = _getCurrentSurah()['num'].toString().padLeft(3, '0');
    final reciter = _reciters[_selectedReciterIndex];
    final url = Uri.https(reciter['host']!, '/${reciter['path']}/$surahNum.mp3').toString();
    await _audioPlayer.play(UrlSource(url));
  }

  void _showSurahIndexDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _surahs.length,
          separatorBuilder: (_, __) => const Divider(color: Colors.white24, height: 1),
          itemBuilder: (_, index) {
            final s = _surahs[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF1B5E20),
                child: Text('${s['num']}', style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
              title: Text('سورة ${s['name']}', style: const TextStyle(color: Colors.white, fontSize: 16)),
              trailing: Text('ص ${s['page']}', style: const TextStyle(color: Colors.amber)),
              onTap: () {
                Navigator.pop(context);
                _jumpToPage(s['page']);
              },
            );
          },
        ),
      ),
    );
  }

  void _showJuzDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 30,
          separatorBuilder: (_, __) => const Divider(color: Colors.white24, height: 1),
          itemBuilder: (_, index) {
            return ListTile(
              title: Text('الجزء ${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 16)),
              trailing: Text('ص ${_juzStartPages[index]}', style: const TextStyle(color: Colors.amber)),
              onTap: () {
                Navigator.pop(context);
                _jumpToPage(_juzStartPages[index]);
              },
            );
          },
        ),
      ),
    );
  }

  void _showGoToPageDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('الانتقال إلى صفحة', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'أدخل رقم الصفحة (1 - 604)',
              hintStyle: TextStyle(color: Colors.white54),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
              onPressed: () {
                final p = int.tryParse(controller.text);
                if (p != null && p >= 1 && p <= 604) {
                  Navigator.pop(context);
                  _jumpToPage(p);
                }
              },
              child: const Text('انتقال', style: TextStyle(color: Colors.white)),
            ),
          ],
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
    final surah = _getCurrentSurah();
    final juz = _getCurrentJuz();

    return Scaffold(
      backgroundColor: _isNightMode ? Colors.black : const Color(0xFFFFFDF7),
      body: Stack(
        children: [
          GestureDetector(
            onTap: () => setState(() => _showControls = !_showControls),
            child: PageView.builder(
              controller: _pageController,
              itemCount: 604,
              onPageChanged: (index) async {
                setState(() => _currentPage = index + 1);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('last_page', index + 1);
              },
              
        itemBuilder: (context, index) {
          final pageNum = index + 1;
          Widget pageImage = FutureBuilder<File>(
            future: _getOfflinePageFile(pageNum),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!.existsSync()) {
                return Image.file(snapshot.data!, fit: BoxFit.contain);
              }
              if (snapshot.hasError) {
                return const Center(child: Text('تأكد من الاتصال لتحميل الصفحة لأول مرة'));
              }
              return const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
            },
          );

                if (_isNightMode) {
                  pageImage = ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      -1, 0, 0, 0, 255,
                      0, -1, 0, 0, 255,
                      0, 0, -1, 0, 255,
                      0, 0, 0, 1, 0,
                    ]),
                    child: pageImage,
                  );
                }

                return SafeArea(
                  child: Stack(
                    children: [
                      Center(child: pageImage),
                      if (_bookmarkedPage == pageNum)
                        const Positioned(
                          top: 0,
                          left: 24,
                          child: Icon(Icons.bookmark, color: Colors.redAccent, size: 36),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),

          if (_showControls)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 8,
                  bottom: 10,
                  left: 16,
                  right: 16,
                ),
                color: Colors.black.withOpacity(0.82),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('الجزء $juz', style: const TextStyle(color: Colors.white, fontSize: 14)),
                    Text(
                      '$_currentPage',
                      style: const TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text('سورة ${surah['name']}', style: const TextStyle(color: Colors.white, fontSize: 14)),
                  ],
                ),
              ),
            ),

          if (_showControls)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                color: Colors.black.withOpacity(0.88),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          icon: Icon(
                            _isNightMode ? Icons.wb_sunny : Icons.nightlight_round,
                            color: Colors.white,
                          ),
                          onPressed: () => setState(() => _isNightMode = !_isNightMode),
                        ),
                        InkWell(
                          onTap: _saveBookmark,
                          child: const Row(
                            children: [
                              Icon(Icons.bookmark_add_outlined, color: Colors.white, size: 20),
                              SizedBox(width: 6),
                              Text('حفظ علامة', style: TextStyle(color: Colors.white, fontSize: 14)),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: _goToBookmark,
                          child: const Row(
                            children: [
                              Icon(Icons.bookmark, color: Colors.amber, size: 20),
                              SizedBox(width: 6),
                              Text('انتقال إلى العلامة', style: TextStyle(color: Colors.white, fontSize: 14)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _bottomMenuButton(Icons.list, 'الفهرس', _showSurahIndexDialog),
                        _bottomMenuButton(Icons.pie_chart_outline, 'الأجزاء', _showJuzDialog),
                        _bottomMenuButton(Icons.menu_book, 'الصفحات', _showGoToPageDialog),
                      ],
                    ),
                    const Divider(color: Colors.white24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DropdownButton<int>(
                          value: _selectedReciterIndex,
                          dropdownColor: Colors.grey[900],
                          underline: const SizedBox(),
                          style: const TextStyle(color: Colors.amber, fontSize: 13),
                          items: List.generate(_reciters.length, (i) {
                            return DropdownMenuItem(value: i, child: Text('الشيخ ${_reciters[i]['name']}'));
                          }),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedReciterIndex = val);
                              if (_isPlaying) {
                                _audioPlayer.stop().then((_) => _toggleAudio());
                              }
                            }
                          },
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B5E20),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _toggleAudio,
                          icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow, size: 18),
                          label: Text(_isPlaying ? 'إيقاف التلاوة' : 'استماع للسورة'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bottomMenuButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

          
    

 
 
                      
