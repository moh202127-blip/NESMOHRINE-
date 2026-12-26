import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const QuranWarshApp());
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

// قائمة أفضل 50 قارئاً (تشمل كبار قراء ورش وحفص)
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

class QuranWarshApp extends StatefulWidget {
  const QuranWarshApp({super.key});

  @override
  State<QuranWarshApp> createState() => _QuranWarshAppState();
}

class _QuranWarshAppState extends State<QuranWarshApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'القرآن الكريم - ورش و 50 قارئ',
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
        child: MushafMainScreen(
          isDarkMode: _isDarkMode,
          onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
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

class MushafMainScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const MushafMainScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<MushafMainScreen> createState() => _MushafMainScreenState();
}

class _MushafMainScreenState extends State<MushafMainScreen> {
  final ScrollController _scrollController = ScrollController();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isLoading = true;
  bool _isPlaying = false;
  bool _isDownloading = false;
  bool _isDownloadedOffline = false;
  String? _errorMessage;

  List<Surah> _allSurahs = [];
  int _selectedSurahIndex = 0;
  int _selectedReciterIndex = 0;
  double _fontSize = 24.0;
  int? _bookmarkedSurahNumber;

  @override
  void initState() {
    super.initState();
    _setupAudio();
    _initData();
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

  Future<void> _initData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedSurah = prefs.getInt('last_surah') ?? 1;
      final savedReciter = prefs.getInt('last_reciter') ?? 0;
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
        _selectedReciterIndex =
            savedReciter.clamp(0, top50Reciters.length - 1);
        _fontSize = savedFontSize;
        _bookmarkedSurahNumber = savedBookmark;
        _isLoading = false;
      });
      await _checkIfAudioDownloaded();
    } catch (e) {
      setState(() {
        _errorMessage = 'تعذر تحميل بيانات المصحف المحلية';
        _isLoading = false;
      });
    }
  }

  Future<String> _getLocalAudioPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final reciter = top50Reciters[_selectedReciterIndex];
    final surahNum =
        _allSurahs[_selectedSurahIndex].number.toString().padLeft(3, '0');
    return '${dir.path}/${reciter.id}_$surahNum.mp3';
  }

  Future<void> _checkIfAudioDownloaded() async {
    if (_allSurahs.isEmpty) return;
    final path = await _getLocalAudioPath();
    final exists = await File(path).exists();
    if (mounted) {
      setState(() => _isDownloadedOffline = exists);
    }
  }

  Future<void> _downloadSurahForOffline() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final reciter = top50Reciters[_selectedReciterIndex];
      final surahNum =
          _allSurahs[_selectedSurahIndex].number.toString().padLeft(3, '0');
      final url = '${reciter.serverUrl}/$surahNum.mp3';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final path = await _getLocalAudioPath();
        final file = File(path);
        await file.writeAsBytes(response.bodyBytes);
        if (mounted) {
          setState(() {
            _isDownloadedOffline = true;
            _isDownloading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم تحميل السورة بنجاح! تعمل الآن بدون إنترنت'),
              backgroundColor: Color(0xFF0A3622),
            ),
          );
        }
      } else {
        throw Exception('فشل التحميل');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDownloading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تأكد من الاتصال بالإنترنت لتحميل السورة أول مرة'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _togglePlayAudio() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
      return;
    }

    try {
      final localPath = await _getLocalAudioPath();
      if (await File(localPath).exists()) {
        // تشغيل من ذاكرة الهاتف بدون إنترنت
        await _audioPlayer.play(DeviceFileSource(localPath));
      } else {
        // تشغيل مباشر عبر الإنترنت
        final reciter = top50Reciters[_selectedReciterIndex];
        final surahNum =
            _allSurahs[_selectedSurahIndex].number.toString().padLeft(3, '0');
        final url = '${reciter.serverUrl}/$surahNum.mp3';
        await _audioPlayer.play(UrlSource(url));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر التشغيل: يرجى تحميل السورة مسبقاً أو الاتصال بالإنترنت'),
          ),
        );
      }
    }
  }

  Future<void> _selectSurah(int index) async {
    if (_isPlaying) await _audioPlayer.stop();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_surah', _allSurahs[index].number);
    setState(() {
      _selectedSurahIndex = index;
    });
    await _checkIfAudioDownloaded();
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Future<void> _selectReciter(int index) async {
    if (_isPlaying) await _audioPlayer.stop();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_reciter', index);
    setState(() {
      _selectedReciterIndex = index;
    });
    await _checkIfAudioDownloaded();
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

  void _showRecitersSheet() {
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
                        Icon(Icons.record_voice_over, color: Color(0xFFD4AF37)),
                        SizedBox(width: 8),
                        Text(
                          'اختر القارئ (أفضل 50 قارئاً)',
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
                      itemCount: top50Reciters.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final reciter = top50Reciters[index];
                        final isSelected = index == _selectedReciterIndex;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? const Color(0xFFD4AF37)
                                : const Color(0xFF0A3622),
                            child: Text(
                              _toArabicNumbers(index + 1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          title: Text(
                            reciter.name,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 17,
                            ),
                          ),
                          subtitle: Text('برواية: ${reciter.riwayah}'),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle,
                                  color: Color(0xFF0A3622))
                              : null,
                          onTap: () {
                            Navigator.pop(context);
                            _selectReciter(index);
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

  void _showSurahDrawer() {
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
                          'فهرس السور (رواية ورش - بدون نت)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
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
    _audioPlayer.dispose();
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
          child: Text(_errorMessage ?? 'لا توجد بيانات',
              style: const TextStyle(fontSize: 18, color: Colors.red)),
        ),
      );
    }

    final currentSurah = _allSurahs[_selectedSurahIndex];
    final currentReciter = top50Reciters[_selectedReciterIndex];
    final firstAyah = currentSurah.ayahs.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          currentSurah.name,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.list_alt),
          tooltip: 'فهرس السور',
          onPressed: _showSurahDrawer,
        ),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: Icon(
              _bookmarkedSurahNumber == currentSurah.number
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: const Color(0xFFD4AF37),
            ),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setInt('bookmarked_surah', currentSurah.number);
              setState(() => _bookmarkedSurahNumber = currentSurah.number);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text('تم حفظ علامة الوقف عند ${currentSurah.name}')),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: () {
              if (_fontSize > 16) setState(() => _fontSize -= 2);
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: () {
              if (_fontSize < 38) setState(() => _fontSize += 2);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط اختيار القارئ من قائمة الـ 50 قارئ
          InkWell(
            onTap: _showRecitersSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFF0A3622).withOpacity(0.1),
              child: Row(
                children: [
                  const Icon(Icons.person_pin, color: Color(0xFF0A3622)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'القارئ: ${currentReciter.name} (${currentReciter.riwayah})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Text(
                    'تغيير القارئ ▾',
                    style: TextStyle(
                      color: Color(0xFF0A3622),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: widget.isDarkMode
                      ? const Color(0xFF1E1E1E)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFD4AF37),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('الجزء ${_toArabicNumbers(firstAyah.juz)}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('الصفحة ${_toArabicNumbers(firstAyah.page)}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(),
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
                          color:
                              widget.isDarkMode ? Colors.white : Colors.black87,
                        ),
                        children: currentSurah.ayahs.map((ayah) {
                          String cleanText = ayah.text;
                          if (currentSurah.number != 1 &&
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
                                text:
                                    '﴿${_toArabicNumbers(ayah.numberInSurah)}﴾ ',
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
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: const Color(0xFF0A3622),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: _selectedSurahIndex > 0
                    ? () => _selectSurah(_selectedSurahIndex - 1)
                    : null,
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: const Color(0xFF0A3622),
                ),
                onPressed: _togglePlayAudio,
                icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                label: Text(
                  _isPlaying
                      ? 'إيقاف'
                      : (_isDownloadedOffline ? 'تشغيل (بدون نت)' : 'استماع'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: _isDownloading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Color(0xFFD4AF37),
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        _isDownloadedOffline
                            ? Icons.offline_pin
                            : Icons.download_for_offline,
                        color: _isDownloadedOffline
                            ? Colors.lightGreenAccent
                            : const Color(0xFFD4AF37),
                        size: 28,
                      ),
                tooltip: 'تحميل السورة للعمل بدون نت',
                onPressed:
                    _isDownloadedOffline ? null : _downloadSurahForOffline,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                onPressed: _selectedSurahIndex < _allSurahs.length - 1
                    ? () => _selectSurah(_selectedSurahIndex + 1)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
