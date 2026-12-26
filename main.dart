 import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const QuranWarshApp());
}

class QuranWarshApp extends StatelessWidget {
  const QuranWarshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'القرآن الكريم - رواية ورش',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF0A3622),
        scaffoldBackgroundColor: const Color(0xFFFDFBF7),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A3622),
          primary: const Color(0xFF0A3622),
          secondary: const Color(0xFFD4AF37),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A3622),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MushafScreen(),
      ),
    );
  }
}

class SurahInfo {
  final int number;
  final String name;
  final String englishName;
  final int numberOfAyahs;
  final String revelationType;

  SurahInfo({
    required this.number,
    required this.name,
    required this.englishName,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  factory SurahInfo.fromJson(Map<String, dynamic> json) {
    return SurahInfo(
      number: json['number'],
      name: json['name'],
      englishName: json['englishName'],
      numberOfAyahs: json['numberOfAyahs'],
      revelationType: json['revelationType'],
    );
  }
}

class Ayah {
  final int number;
  final int numberInSurah;
  final String text;
  final int page;

  Ayah({
    required this.number,
    required this.numberInSurah,
    required this.text,
    required this.page,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      number: json['number'],
      numberInSurah: json['numberInSurah'],
      text: json['text'],
      page: json['page'] ?? 1,
    );
  }
}

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoadingSurahs = true;
  bool _isLoadingAyahs = true;
  String? _errorMessage;

  List<SurahInfo> _surahs = [];
  List<Ayah> _currentAyahs = [];
  int _selectedSurahNumber = 1;
  String _selectedSurahName = 'سُورَةُ ٱلْفَاتِحَةِ';
  double _fontSize = 24.0;
  int? _bookmarkedSurah;

  @override
  void initState() {
    super.initState();
    _setupAudioListeners();
    _loadSavedData();
  }

  void _setupAudioListeners() {
    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedSurahNumber = prefs.getInt('last_surah') ?? 1;
      _fontSize = prefs.getDouble('font_size') ?? 24.0;
      _bookmarkedSurah = prefs.getInt('bookmarked_surah');
    });
    await _fetchSurahs();
    await _fetchSurahAyahs(_selectedSurahNumber);
  }

  Future<void> _saveLastSurah(int surahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_surah', surahNumber);
  }

  Future<void> _saveBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('bookmarked_surah', _selectedSurahNumber);
    setState(() {
      _bookmarkedSurah = _selectedSurahNumber;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ علامة الوقف عند $_selectedSurahName'),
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

  Future<void> _fetchSurahs() async {
    try {
      final response = await http.get(
        Uri.parse('https://alquran.cloud'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> surahsJson = data['data'];
        setState(() {
          _surahs = surahsJson.map((e) => SurahInfo.fromJson(e)).toList();
          _isLoadingSurahs = false;
        });
      } else {
        setState(() {
          _errorMessage = 'تعذر تحميل قائمة السور';
          _isLoadingSurahs = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'تأكد من اتصالك بالإنترنت';
        _isLoadingSurahs = false;
      });
    }
  }

  Future<void> _fetchSurahAyahs(int surahNumber) async {
    setState(() {
      _isLoadingAyahs = true;
      _errorMessage = null;
    });

    try {
      // جلب نص القرآن برواية ورش عن نافع
      final response = await http.get(
        Uri.parse('https://alquran.cloud'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> ayahsJson = data['data']['ayahs'];
        final String surahName = data['data']['name'];

        setState(() {
          _selectedSurahNumber = surahNumber;
          _selectedSurahName = surahName;
          _currentAyahs = ayahsJson.map((e) => Ayah.fromJson(e)).toList();
          _isLoadingAyahs = false;
        });
        await _saveLastSurah(surahNumber);
      } else {
        setState(() {
          _errorMessage = 'تعذر تحميل آيات السورة';
          _isLoadingAyahs = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ في الاتصال بالشبكة';
        _isLoadingAyahs = false;
      });
    }
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
    } else {
      // تلاوة برواية ورش (الشيخ ياسين الجزائري أو القارئ المتاح بصيغة MP3)
      final formattedNumber = _selectedSurahNumber.toString().padLeft(3, '0');
      final url = 'https://mp3quran.net';
      try {
        await _audioPlayer.play(UrlSource(url));
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر تشغيل التلاوة الصوتية حالياً')),
          );
        }
      }
    }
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
      backgroundColor: const Color(0xFFFDFBF7),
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
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                    child: _isLoadingSurahs
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: _surahs.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final surah = _surahs[index];
                              final isSelected = surah.number == _selectedSurahNumber;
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
                                  '${surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية'} • آياتها ${_toArabicNumbers(surah.numberOfAyahs)}',
                                ),
                                trailing: _bookmarkedSurah == surah.number
                                    ? const Icon(Icons.bookmark, color: Color(0xFFD4AF37))
                                    : null,
                                onTap: () async {
                                  Navigator.pop(context);
                                  if (_isPlaying) {
                                    await _audioPlayer.stop();
                                  }
                                  await _fetchSurahAyahs(surah.number);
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
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedSurahName,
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
              _bookmarkedSurah == _selectedSurahNumber
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: const Color(0xFFD4AF37),
            ),
            tooltip: 'حفظ علامة',
            onPressed: _saveBookmark,
          ),
          IconButton(
            icon: const Icon(Icons.text_decrease),
            tooltip: 'تصغير الخط',
            onPressed: () {
              if (_fontSize > 16) _updateFontSize(_fontSize - 2);
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            tooltip: 'تكبير الخط',
            onPressed: () {
              if (_fontSize < 38) _updateFontSize(_fontSize + 2);
            },
          ),
        ],
      ),
      body: _isLoadingAyahs
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF0A3622)),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _errorMessage!,
                        style: const TextStyle(fontSize: 18, color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _fetchSurahAyahs(_selectedSurahNumber),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFD4AF37),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (_selectedSurahNumber != 1 && _selectedSurahNumber != 9)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 16.0),
                            child: Text(
                              'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0A3622),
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
                              color: Colors.black87,
                            ),
                            children: _currentAyahs.map((ayah) {
                              String cleanText = ayah.text;
                              if (_selectedSurahNumber != 1 &&
                                  ayah.numberInSurah == 1) {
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
                                      color: const Color(0xFF0A3622),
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
        decoration: const BoxDecoration(
          color: Color(0xFF0A3622),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                tooltip: 'السورة السابقة',
                onPressed: _selectedSurahNumber > 1
                    ? () async {
                        if (_isPlaying) await _audioPlayer.stop();
                        await _fetchSurahAyahs(_selectedSurahNumber - 1);
                      }
                    : null,
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: const Color(0xFF0A3622),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: _toggleAudio,
                icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                label: Text(
                  _isPlaying ? 'إيقاف التلاوة' : 'استماع (ورش)',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                tooltip: 'السورة التالية',
                onPressed: _selectedSurahNumber < 114
                    ? () async {
                        if (_isPlaying) await _audioPlayer.stop();
                        await _fetchSurahAyahs(_selectedSurahNumber + 1);
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
