import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const QuranWarshApp());
}

class QuranWarshApp extends StatefulWidget {
  const QuranWarshApp({super.key});

  @override
  State<QuranWarshApp> createState() => _QuranWarshAppState();
}

class _QuranWarshAppState extends State<QuranWarshApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'القرآن الكريم - رواية ورش',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        primaryColor: const Color(0xFF0A3622),
        scaffoldBackgroundColor:
            _isDarkMode ? const Color(0xFF121212) : const Color(0xFFFDFBF7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A3622),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
        useMaterial3: true,
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MushafScreen(
          isDarkMode: _isDarkMode,
          onToggleTheme: _toggleTheme,
        ),
      ),
    );
  }
}

class Ayah {
  final int numberInSurah;
  final String text;
  final int page;
  final int juz;

  Ayah({
    required this.numberInSurah,
    required this.text,
    required this.page,
    required this.juz,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      numberInSurah: json['numberInSurah'],
      text: json['text'],
      page: json['page'] ?? 1,
      juz: json['juz'] ?? 1,
    );
  }
}

class Surah {
  final int number;
  final String name;
  final String revelationType;
  final List<Ayah> ayahs;

  Surah({
    required this.number,
    required this.name,
    required this.revelationType,
    required this.ayahs,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    var list = json['ayahs'] as List;
    return Surah(
      number: json['number'],
      name: json['name'],
      revelationType: json['revelationType'],
      ayahs: list.map((i) => Ayah.fromJson(i)).toList(),
    );
  }
}

class MushafScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const MushafScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  String? _errorMessage;

  List<Surah> _allSurahs = [];
  int _selectedSurahIndex = 0;
  double _fontSize = 24.0;
  int? _bookmarkedSurahNumber;

  @override
  void initState() {
    super.initState();
    _loadQuranData();
  }

  Future<void> _loadQuranData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedSurah = prefs.getInt('last_surah') ?? 1;
      final savedFontSize = prefs.getDouble('font_size') ?? 24.0;
      final savedBookmark = prefs.getInt('bookmarked_surah');

      final String jsonString =
          await rootBundle.loadString('assets/quran_warsh.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List<dynamic> surahsJson = jsonData['data']['surahs'];

      final loadedSurahs =
          surahsJson.map((e) => Surah.fromJson(e)).toList();

      setState(() {
        _allSurahs = loadedSurahs;
        _selectedSurahIndex =
            (savedSurah - 1).clamp(0, loadedSurahs.length - 1);
        _fontSize = savedFontSize;
        _bookmarkedSurahNumber = savedBookmark;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'تعذر تحميل بيانات المصحف المحلية';
        _isLoading = false;
      });
    }
  }

  Future<void> _selectSurah(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_surah', _allSurahs[index].number);
    setState(() {
      _selectedSurahIndex = index;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Future<void> _saveBookmark() async {
    final currentSurah = _allSurahs[_selectedSurahIndex];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('bookmarked_surah', currentSurah.number);
    setState(() {
      _bookmarkedSurahNumber = currentSurah.number;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ علامة الوقف عند ${currentSurah.name}'),
          backgroundColor: const Color(0xFF0A3622),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _updateFontSize(double newSize) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size', newSize);
    setState(() {
      _fontSize = newSize;
    });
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

  void _showSurahDrawer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            initialChildSize: 0.75,
            minChildSize: 0.5,
            maxChildSize: 0.9,
            expand: false,
            builder: (context, scrollController) {
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFF0A3622),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book, color: Color(0xFFD4AF37)),
                        SizedBox(width: 8),
                        Text(
                          'فهرس السور (رواية ورش)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: _allSurahs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final surah = _allSurahs[index];
                        final isSelected = index == _selectedSurahIndex;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? const Color(0xFFD4AF37)
                                : const Color(0xFF0A3622),
                            child: Text(
                              _toArabicNumbers(surah.number),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          title: Text(
                            surah.name,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Text(
                            '${surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية'} • آياتها ${_toArabicNumbers(surah.ayahs.length)}',
                          ),
                          trailing: _bookmarkedSurahNumber == surah.number
                              ? const Icon(Icons.bookmark,
                                  color: Color(0xFFD4AF37))
                              : null,
                          onTap: () {
                            Navigator.pop(context);
                            _selectSurah(index);
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF0A3622)),
        ),
      );
    }

    if (_errorMessage != null || _allSurahs.isEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            _errorMessage ?? 'لا توجد بيانات متاحة',
            style: const TextStyle(fontSize: 18, color: Colors.red),
          ),
        ),
      );
    }

    final currentSurah = _allSurahs[_selectedSurahIndex];
    final firstAyah = currentSurah.ayahs.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          currentSurah.name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.list_alt),
          tooltip: 'فهرس السور',
          onPressed: () => _showSurahDrawer(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
            ),
            tooltip: 'الوضع الليلي',
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: Icon(
              _bookmarkedSurahNumber == currentSurah.number
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: const Color(0xFFD4AF37),
            ),
            tooltip: 'حفظ علامة',
            onPressed: _saveBookmark,
          ),
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: () {
              if (_fontSize > 16) _updateFontSize(_fontSize - 2);
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: () {
              if (_fontSize < 38) _updateFontSize(_fontSize + 2);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFD4AF37),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A3622).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الجزء ${_toArabicNumbers(firstAyah.juz)}',
                      style: TextStyle(
                        color: widget.isDarkMode
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFF0A3622),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'الصفحة ${_toArabicNumbers(firstAyah.page)}',
                      style: TextStyle(
                        color: widget.isDarkMode
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFF0A3622),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (currentSurah.number != 1 && currentSurah.number != 9)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: widget.isDarkMode
                          ? const Color(0xFFD4AF37)
                          : const Color(0xFF0A3622),
                    ),
                  ),
                ),
              RichText(
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: _fontSize,
                    height: 1.9,
                    color: widget.isDarkMode ? Colors.white : Colors.black87,
                  ),
                  children: currentSurah.ayahs.map((ayah) {
                    String cleanText = ayah.text;
                    if (currentSurah.number != 1 && ayah.numberInSurah == 1) {
                      cleanText = cleanText.replaceFirst(
                        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ ',
                        '',
                      );
                    }
                    return TextSpan(
                      children: [
                        TextSpan(text: '$cleanText '),
                        TextSpan(
                          text: '﴿${_toArabicNumbers(ayah.numberInSurah)}﴾ ',
                          style: TextStyle(
                            color: widget.isDarkMode
                                ? const Color(0xFFD4AF37)
                                : const Color(0xFF0A3622),
                            fontWeight: FontWeight.bold,
                            fontSize: _fontSize * 0.85,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: const Color(0xFF0A3622),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: const Color(0xFF0A3622),
                ),
                onPressed: _selectedSurahIndex > 0
                    ? () => _selectSurah(_selectedSurahIndex - 1)
                    : null,
                icon: const Icon(Icons.arrow_back_ios, size: 16),
                label: const Text('السابقة',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(
                '${_toArabicNumbers(currentSurah.number)} / ١١٤',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: const Color(0xFF0A3622),
                ),
                onPressed: _selectedSurahIndex < _allSurahs.length - 1
                    ? () => _selectSurah(_selectedSurahIndex + 1)
                    : null,
                icon: const Text('التالية',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                label: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

