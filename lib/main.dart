import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const QuranWarshApp());

class QuranWarshApp extends StatelessWidget {
  const QuranWarshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'المصحف الشريف - ورش',
      theme: ThemeData.dark(),
      home: const MushafPageScreen(),
    );
  }
}

class MushafPageScreen extends StatefulWidget {
  const MushafPageScreen({super.key});

  @override
  State<MushafPageScreen> createState() => _MushafPageScreenState();
}

class _MushafPageScreenState extends State<MushafPageScreen> {
  final PageController _pageController = PageController(initialPage: 0);
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentPage = 1;
  int? _bookmarkedPage;
  bool _showMenus = true;
  bool _isNightMode = false;
  bool _isPlaying = false;

  // قائمة مختصرة لبداية السور ورقم صفحتها في مصحف ورش
  final List<Map<String, dynamic>> _surahs = [
    {'num': 1, 'name': 'سورة الفاتحة', 'page': 1},
    {'num': 2, 'name': 'سورة البقرة', 'page': 2},
    {'num': 3, 'name': 'سورة آل عمران', 'page': 50},
    {'num': 17, 'name': 'سورة الإسراء', 'page': 282},
    {'num': 18, 'name': 'سورة الكهف', 'page': 293},
    {'num': 36, 'name': 'سورة يس', 'page': 440},
    {'num': 67, 'name': 'سورة الملك', 'page': 562},
    {'num': 112, 'name': 'سورة الإخلاص', 'page': 604},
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
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentPage = prefs.getInt('last_page') ?? 1;
      _bookmarkedPage = prefs.getInt('bookmark_page');
      _isNightMode = prefs.getBool('night_mode') ?? false;
    });
    _pageController.jumpToPage(_currentPage - 1);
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
      _pageController.jumpToPage(_bookmarkedPage! - 1);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد علامة محفوظة بعد')),
      );
    }
  }

  // نافذة اختيار السورة (الفهرس)
  void _showSurahIndex() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.builder(
          itemCount: _surahs.length,
          itemBuilder: (context, i) => ListTile(
            title: Text(_surahs[i]['name'], style: const TextStyle(color: Colors.white)),
            trailing: Text('صفحة ${_surahs[i]['page']}',
                style: const TextStyle(color: Colors.amber)),
            onTap: () {
              Navigator.pop(context);
              _pageController.jumpToPage(_surahs[i]['page'] - 1);
            },
          ),
        ),
      ),
    );
  }

  // نافذة اختيار الجزء (30 جزء)
  void _showJuzIndex() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.builder(
          itemCount: 30,
          itemBuilder: (context, i) {
            final juzNum = i + 1;
            final startPage = i == 0 ? 1 : (i * 20) + 2;
            return ListTile(
              title: Text('الجزء $juzNum', style: const TextStyle(color: Colors.white)),
              trailing: Text('صفحة $startPage', style: const TextStyle(color: Colors.amber)),
              onTap: () {
                Navigator.pop(context);
                _pageController.jumpToPage(startPage - 1);
              },
            );
          },
        ),
      ),
    );
  }

  // تشغيل تلاوة الشيخ ياسين الجزائري (مثال لسورة الفاتحة أو السورة الحالية)
  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      // رابط تلاوة الشيخ ياسين الجزائري برواية ورش
      await _audioPlayer.play(UrlSource('https://mp3quran.net'));
      setState(() => _isPlaying = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int juzNumber = ((_currentPage - 1) ~/ 20) + 1;
    final int hizbNumber = ((_currentPage - 1) ~/ 10) + 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _isNightMode ? Colors.black : const Color(0xFFFFFBF0),
        body: Stack(
          children: [
            // 1. عارض صفحات المصحف الشريف (604 صفحة)
            GestureDetector(
              onTap: () => setState(() => _showMenus = !_showMenus),
              child: PageView.builder(
                controller: _pageController,
                itemCount: 604,
                onPageChanged: (index) async {
                  setState(() => _currentPage = index + 1);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('last_page', _currentPage);
                },
                itemBuilder: (context, index) {
                  final pageStr = (index + 1).toString().padLeft(3, '0');
                  return ColorFiltered(
                    colorFilter: _isNightMode
                        ? const ColorFilter.matrix([
                            -1, 0, 0, 0, 255,
                            0, -1, 0, 0, 255,
                            0, 0, -1, 0, 255,
                            0, 0, 0, 1, 0,
                          ])
                        : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                    child: Center(
                      child: Image.network(
                        'https://mp3quran.net',
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const CircularProgressIndicator(color: Colors.amber);
                        },
                        errorBuilder: (_, __, ___) => const Text(
                          'يرجى الاتصال بالإنترنت لتحميل الصفحة',
                          style: TextStyle(color: Colors.red, fontSize: 16),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 2. الشريط العلوي
            if (_showMenus)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.only(top: 38, bottom: 10, left: 16, right: 16),
                  color: Colors.black.withOpacity(0.85),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('الجزء $juzNumber',
                          style: const TextStyle(color: Colors.white, fontSize: 16)),
                      Text('$_currentPage',
                          style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const Text('برواية ورش',
                          style: TextStyle(color: Colors.white, fontSize: 16)),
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
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.82),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.menu_book, color: Colors.white, size: 32),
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

            // 4. القائمة السفلية المطابقة للصورة
            if (_showMenus)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  color: Colors.black.withOpacity(0.88),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _menuBtn(Icons.bookmark_add, 'حفظ علامة', _saveBookmark),
                          _menuBtn(Icons.bookmark, 'انتقال الى العلامة', _goToBookmark),
                          _menuBtn(
                            _isNightMode ? Icons.wb_sunny : Icons.nightlight_round,
                            'إضاءة',
                            () async {
                              setState(() => _isNightMode = !_isNightMode);
                              final prefs = await SharedPreferences.getInstance();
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
                          _menuBtn(
                            _isPlaying ? Icons.pause_circle : Icons.play_circle,
                            _isPlaying ? 'إيقاف التلاوة' : 'ياسين الجزائري',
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
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 19),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
