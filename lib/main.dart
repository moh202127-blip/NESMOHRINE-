import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // تفعيل تدوير الشاشة تلقائياً في جميع الاتجاهات (عمودي وأفقي)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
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

// قائمة تضم 50 قارئاً برواية ورش وحفص مع روابط التحميل المباشرة
const List<Reciter> top50Reciters = [
  Reciter(id: 'yassin', name: 'ياسين الجزائري', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'kouchi', name: 'العيون الكوشي', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'qazabri', name: 'عمر القزابري', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'husr_warsh', name: 'محمود خليل الحصري', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'abdelbaset_warsh', name: 'عبد الباسط عبد الصمد', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ibrahim_dosari', name: 'إبراهيم الدوسري', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'rashid_belalya', name: 'رشيد بلعالية', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'gharbi', name: 'عبد الرحيم النابلسي', riwayah: 'ورش عن نافع', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'mishary', name: 'مشاري راشد العفاسي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'sudais', name: 'عبد الرحمن السديس', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'shuraim', name: 'سعود الشريم', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'maher', name: 'ماهر المعيقلي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'minshawi', name: 'محمد صديق المنشاوي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'minshawi_m', name: 'المنشاوي (مجود)', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'husary', name: 'محمود خليل الحصري', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'abdelbaset', name: 'عبد الباسط عبد الصمد', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'abdelbaset_m', name: 'عبد الباسط (مجود)', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ajmy', name: 'أحمد بن علي العجمي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ghamdi', name: 'سعد الغامدي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'dosari', name: 'ياسر الدوسري', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'qatami', name: 'ناصر القطامي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'juhany', name: 'عبد الله عواد الجهني', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'baleela', name: 'بندر بليلة', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'muaiqly_j', name: 'خالد الجليل', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'luhaidan', name: 'محمد اللحيدان', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'fares', name: 'فارس عباد', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'tablawi', name: 'محمد محمود الطبلاوي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'banna', name: 'محمود علي البنا', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'jaber', name: 'علي جابر', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'ayyub', name: 'محمد أيوب', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'hudhaify', name: 'علي بن عبد الرحمن الحذيفي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'shatri', name: 'أبو بكر الشاطري', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'basfar', name: 'عبد الله بصفر', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'akhdar', name: 'إبراهيم الأخضر', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'matroud', name: 'عبد الله المطرود', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'bukhatir', name: 'صلاح بو خاطر', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'rifai', name: 'هاني الرفاعي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'qatani', name: 'خالد القحطاني', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'muhaisny', name: 'محمد المحيسني', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'jubair', name: 'محمد جبريل', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'mansoor', name: 'منصور السالمي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'islam', name: 'إسلام صبحي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'hazza', name: 'هزاع البلوشي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'kurdi', name: 'رعد محمد الكردي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'nafis', name: 'أحمد النفيس', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'badr', name: 'بدر التركي', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'salamah', name: 'ياسر سلامة', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'zahrani', name: 'عبد العزيز الزهراني', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'budair', name: 'صلاح البدير', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
  Reciter(id: 'qasim', name: 'عبد المحسن القاسم', riwayah: 'حفص عن عاصم', serverUrl: 'https://mp3quran.net'),
];

const List<String> surahNamesArabic = [
  'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف', 'الأنفال', 'التوبة', 'يونس',
  'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر', 'النحل', 'الإسراء', 'الكهف', 'مريم', 'طه',
  'الأنبياء', 'الحج', 'المؤمنون', 'النور', 'الفرقان', 'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم',
  'لقمان', 'السجدة', 'الأحزاب', 'سبأ', 'فاطر', 'يس', 'الصافات', 'ص', 'الزمر', 'غافر',
  'فصلت', 'الشورى', 'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد', 'الفتح', 'الحجرات', 'ق',
  'الذاريات', 'الطور', 'النجم', 'القمر', 'الرحمن', 'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة',
  'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم', 'الملك', 'القلم', 'الحاقة', 'المعارج',
  'نوح', 'الجن', 'المزمل', 'المدثر', 'القيامة', 'الإنسان', 'المرسلات', 'النبأ', 'النازعات', 'عبس',
  'التكوير', 'الانفطار', 'المطففين', 'الانشقاق', 'البروج', 'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد',
  'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين', 'العلق', 'القدر', 'البينة', 'الزلزلة', 'العاديات',
  'القارعة', 'التكاثر', 'العصر', 'الهمزة', 'الفيل', 'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر',
  'المسد', 'الإخلاص', 'الفلق', 'الناس'
];

class MushafWarshProApp extends StatelessWidget {
  const MushafWarshProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مصحف ورش',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'ScheherazadeNew',
        primaryColor: const Color(0xFF1B5E20),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: const MushafReaderScreen(),
    );
  }
}

class MushafReaderScreen extends StatefulWidget {
  const MushafReaderScreen({super.key});

  @override
  State<MushafReaderScreen> createState() => _MushafReaderScreenState();
}

class _MushafReaderScreenState extends State<MushafReaderScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentSurah = 1;
  List<String> _ayahs = [];
  bool _isLoadingSurah = true;

  // إعدادات القارئ والصوت
  Reciter _currentReciter = top50Reciters[0];
  bool _isPlaying = false;
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  bool _isDownloadedOffline = false;

  // إعدادات العرض والخط والوضع الليلي
  double _fontSize = 26.0;
  double _baseFontSize = 26.0;
  bool _isNightMode = false;
  bool _showOverlayMenu = true;
  int? _bookmarkedSurah;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _loadSurah(_currentSurah);
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentSurah = prefs.getInt('last_surah') ?? 1;
      _fontSize = prefs.getDouble('font_size') ?? 26.0;
      _isNightMode = prefs.getBool('night_mode') ?? false;
      _bookmarkedSurah = prefs.getInt('bookmarked_surah');
      final savedReciterId = prefs.getString('reciter_id');
      if (savedReciterId != null) {
        _currentReciter = top50Reciters.firstWhere(
          (r) => r.id == savedReciterId,
          orElse: () => top50Reciters[0],
        );
      }
    });
    _checkOfflineAudio();
  }

  
    Future<void> _loadSurah(int surahNumber) async {
    setState(() {
      _isLoadingSurah = true;
      _currentSurah = surahNumber;
    });

    try {
      final padded = surahNumber.toString().padLeft(3, '0');
      String? jsonString;

      // 1. محاولة جميع الأسماء الشائعة لملفات السور
      final possiblePaths = [
        'assets/quran/$padded.json',
        'assets/quran/$surahNumber.json',
        'assets/quran/surah_$surahNumber.json',
        'assets/quran/surah_$padded.json',
      ];

      for (final path in possiblePaths) {
        try {
          jsonString = await rootBundle.loadString(path);
          break;
        } catch (_) {}
      }

      // 2. البحث التلقائي في قائمة ملفات التطبيق (AssetManifest) إذا كان الاسم مختلفاً
      if (jsonString == null) {
        final manifestContent = await rootBundle.loadString('AssetManifest.json');
        final Map<String, dynamic> manifestMap = json.decode(manifestContent);
        final matchedKey = manifestMap.keys.firstWhere(
          (key) =>
              key.startsWith('assets/quran/') &&
              key.endsWith('.json') &&
              RegExp('(^|[^0-9])0*$surahNumber\\.json\$').hasMatch(key),
          orElse: () => '',
        );
        if (matchedKey.isNotEmpty) {
          jsonString = await rootBundle.loadString(matchedKey);
        }
      }

      if (jsonString == null) {
        throw Exception('File not found');
      }

      final data = json.decode(jsonString);
      List<String> loadedAyahs = [];

      // دالة مساعدة لاستخراج نص الآية مهما كان اسم الحقل في ملف JSON
      void extractAyahs(dynamic node) {
        if (node is List) {
          for (var item in node) {
            if (item is String) {
              loadedAyahs.add(item);
            } else if (item is Map) {
              final text = item['text'] ??
                  item['ayah'] ??
                  item['aya_text'] ??
                  item['content'] ??
                  item['uthmani'] ??
                  item['warsh'];
              if (text != null) loadedAyahs.add(text.toString());
            }
          }
        } else if (node is Map) {
          if (node['ayahs'] != null) {
            extractAyahs(node['ayahs']);
          } else if (node['verses'] != null) {
            extractAyahs(node['verses']);
          } else if (node['verse'] is Map) {
            (node['verse'] as Map).forEach((_, v) => loadedAyahs.add(v.toString()));
          } else if (node['data'] != null) {
            extractAyahs(node['data']);
          }
        }
      }

      extractAyahs(data);

      setState(() {
        _ayahs = loadedAyahs.isNotEmpty
            ? loadedAyahs
            : ['تم العثور على الملف ولكن لم يتم التعرف على صيغة الآيات بداخله'];
        _isLoadingSurah = false;
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_surah', surahNumber);
      await _checkOfflineAudio();
    } catch (e) {
      setState(() {
        _ayahs = ['تعذر تحميل السورة رقم $surahNumber. تأكد من تعريف assets/quran/ في pubspec.yaml'];
        _isLoadingSurah = false;
      });
    }
  }

  Future<File> _getLocalAudioFile(String reciterId, int surahNumber) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/audio/$reciterId');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final padded = surahNumber.toString().padLeft(3, '0');
    return File('${folder.path}/$padded.mp3');
  }

  Future<void> _checkOfflineAudio() async {
    final file = await _getLocalAudioFile(_currentReciter.id, _currentSurah);
    final exists = await file.exists() && (await file.length() > 1000);
    if (mounted) {
      setState(() => _isDownloadedOffline = exists);
    }
  }

  String _buildAudioUrl() {
    final padded = _currentSurah.toString().padLeft(3, '0');
    return '${_currentReciter.serverUrl}/$padded.mp3';
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
      return;
    }

    try {
      final localFile = await _getLocalAudioFile(_currentReciter.id, _currentSurah);
      if (await localFile.exists() && (await localFile.length() > 1000)) {
        await _audioPlayer.play(DeviceFileSource(localFile.path));
      } else {
        await _audioPlayer.play(UrlSource(_buildAudioUrl()));
      }
      setState(() => _isPlaying = true);
    } catch (e) {
      _showSnack('تعذر تشغيل الصوت، تحقق من الاتصال بالإنترنت');
    }
  }

  Future<void> _downloadCurrentSurah() async {
    if (_isDownloading) return;
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    try {
      final url = _buildAudioUrl();
      final localFile = await _getLocalAudioFile(_currentReciter.id, _currentSurah);

      final request = http.Request('GET', Uri.parse(url));
      final response = await request.send();

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final totalBytes = response.contentLength ?? 0;
      int receivedBytes = 0;
      final sink = localFile.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0 && mounted) {
          setState(() => _downloadProgress = receivedBytes / totalBytes);
        }
      }
      await sink.close();

      if (mounted) {
        setState(() {
          _isDownloading = false;
          _isDownloadedOffline = true;
        });
        _showSnack('تم تنزيل سورة ${surahNamesArabic[_currentSurah - 1]} بصوت ${_currentReciter.name}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDownloading = false);
        _showSnack('فشل التنزيل، تأكد من اتصال الإنترنت');
      }
    }
  }

  Future<void> _downloadAllSurahsForReciter() async {
    if (_isDownloading) return;
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    int downloadedCount = 0;
    for (int i = 1; i <= 114; i++) {
      if (!mounted) break;
      try {
        final padded = i.toString().padLeft(3, '0');
        final url = '${_currentReciter.serverUrl}/$padded.mp3';
        final localFile = await _getLocalAudioFile(_currentReciter.id, i);

        if (!await localFile.exists() || (await localFile.length() < 1000)) {
          final response = await http.get(Uri.parse(url));
          if (response.statusCode == 200) {
            await localFile.writeAsBytes(response.bodyBytes);
          }
        }
        downloadedCount++;
        if (mounted) {
          setState(() => _downloadProgress = downloadedCount / 114);
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() => _isDownloading = false);
      await _checkOfflineAudio();
      _showSnack('اكتمل تنزيل المصحف كاملاً بصوت ${_currentReciter.name}');
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textDirection: TextDirection.rtl),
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

  void _openSurahsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: Text('فهرس السور (114 سورة)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    itemCount: 114,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final surahNum = index + 1;
                      final isSelected = surahNum == _currentSurah;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSelected ? const Color(0xFF1B5E20) : Colors.grey.shade200,
                          foregroundColor: isSelected ? Colors.white : Colors.black87,
                          child: Text(_toArabicNumbers(surahNum)),
                        ),
                        title: Text('سورة ${surahNamesArabic[index]}', style: const TextStyle(fontSize: 19)),
                        trailing: _bookmarkedSurah == surahNum
                            ? const Icon(Icons.bookmark, color: Colors.amber)
                            : null,
                        onTap: () {
                          Navigator.pop(ctx);
                          _audioPlayer.stop();
                          setState(() => _isPlaying = false);
                          _loadSurah(surahNum);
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
    );
  }

  void _openRecitersModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('اختر القارئ (50 قارئاً)', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        icon: const Icon(Icons.download_for_offline),
                        label: const Text('تنزيل كل السور للقارئ الحالي'),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _downloadAllSurahsForReciter();
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    itemCount: top50Reciters.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final reciter = top50Reciters[index];
                      final isSelected = reciter.id == _currentReciter.id;
                      return ListTile(
                        leading: Icon(
                          isSelected ? Icons.radio_button_checked : Icons.record_voice_over,
                          color: isSelected ? const Color(0xFF1B5E20) : Colors.grey,
                        ),
                        title: Text(reciter.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        subtitle: Text(reciter.riwayah),
                        onTap: () async {
                          Navigator.pop(ctx);
                          await _audioPlayer.stop();
                          setState(() {
                            _isPlaying = false;
                            _currentReciter = reciter;
                          });
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString('reciter_id', reciter.id);
                          await _checkOfflineAudio();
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
    );
  }

  String _buildFormattedSurahText() {
    final buffer = StringBuffer();
    for (int i = 0; i < _ayahs.length; i++) {
      buffer.write('${_ayahs[i]} ﴿${_toArabicNumbers(i + 1)}﴾ ');
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isNightMode ? const Color(0xFF121212) : const Color(0xFFFDF8E8);
    final textColor = _isNightMode ? const Color(0xFFE0E0E0) : const Color(0xFF1A1A1A);
    final surahTitle = surahNamesArabic[_currentSurah - 1];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Stack(
            children: [
              // منطقة قراءة السورة مع دعم التكبير والتصغير بإصبعين (Pinch-to-Zoom)
              GestureDetector(
                onTap: () => setState(() => _showOverlayMenu = !_showOverlayMenu),
                onScaleStart: (_) => _baseFontSize = _fontSize,
                onScaleUpdate: (details) {
                  if (details.scale != 1.0) {
                    setState(() {
                      _fontSize = (_baseFontSize * details.scale).clamp(16.0, 52.0);
                    });
                  }
                },
                onScaleEnd: (_) async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setDouble('font_size', _fontSize);
                },
                child: _isLoadingSurah
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 52, 18, 170),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // إطار اسم السورة المزخرف
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                color: _isNightMode ? Colors.white10 : const Color(0xFF1B5E20).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF1B5E20), width: 1.5),
                              ),
                              child: Text(
                                'سُورَةُ $surahTitle',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: _fontSize + 2,
                                  fontWeight: FontWeight.bold,
                                  color: _isNightMode ? Colors.amber.shade200 : const Color(0xFF1B5E20),
                                ),
                              ),
                            ),
                            // البسملة (لجميع السور ما عدا الفاتحة والتوبة)
                            if (_currentSurah != 1 && _currentSurah != 9)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: _fontSize,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            // نص آيات السورة
                            SelectableText(
                              _buildFormattedSurahText(),
                              textAlign: TextAlign.justify,
                              style: TextStyle(
                                fontFamily: 'ScheherazadeNew',
                                fontSize: _fontSize,
                                height: 2.0,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),

              // الشريط العلوي لمعلومات السورة والتنقل السريع
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  color: Colors.black.withOpacity(0.8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
                        tooltip: 'السورة السابقة',
                        onPressed: _currentSurah > 1
                            ? () {
                                _audioPlayer.stop();
                                setState(() => _isPlaying = false);
                                _loadSurah(_currentSurah - 1);
                              }
                            : null,
                      ),
                      Text(
                        'سورة $surahTitle (${_toArabicNumbers(_currentSurah)} / ١١٤)',
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                        tooltip: 'السورة التالية',
                        onPressed: _currentSurah < 114
                            ? () {
                                _audioPlayer.stop();
                                setState(() => _isPlaying = false);
                                _loadSurah(_currentSurah + 1);
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ),

              // القائمة السفلية للتحكم (القراء، التنزيل، التكبير/التصغير، الوضع الليلي، الفهرس)
              if (_showOverlayMenu)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.black.withOpacity(0.9),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // شريط القارئ والتشغيل والتنزيل
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _openRecitersModal,
                                child: Row(
                                  children: [
                                    const Icon(Icons.record_voice_over, color: Colors.amber, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _currentReciter.name,
                                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1B5E20),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                              onPressed: _toggleAudio,
                              icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow, size: 19),
                              label: Text(
                                _isPlaying
                                    ? 'إيقاف'
                                    : (_isDownloadedOffline ? 'تشغيل (بدون نت)' : 'استماع'),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'تنزيل السورة بدون نت',
                              onPressed: _isDownloading ? null : _downloadCurrentSurah,
                              icon: _isDownloading
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        value: _downloadProgress > 0 ? _downloadProgress : null,
                                        color: Colors.amber,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Icon(
                                      _isDownloadedOffline ? Icons.offline_pin : Icons.download_for_offline,
                                      color: _isDownloadedOffline ? Colors.greenAccent : Colors.white,
                                    ),
                            ),
                          ],
                        ),
                        const Divider(color: Colors.white24, height: 10),
                        // شريط الفهرس، العلامة، التكبير/التصغير، والوضع الليلي
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            InkWell(
                              onTap: _openSurahsModal,
                              child: const Row(
                                children: [
                                  Icon(Icons.format_list_numbered, color: Colors.white, size: 20),
                                  SizedBox(width: 5),
                                  Text('الفهرس', style: TextStyle(color: Colors.white, fontSize: 14)),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () async {
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setInt('bookmarked_surah', _currentSurah);
                                setState(() => _bookmarkedSurah = _currentSurah);
                                _showSnack('تم حفظ علامة عند سورة $surahTitle');
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    _bookmarkedSurah == _currentSurah ? Icons.bookmark : Icons.bookmark_border,
                                    color: Colors.amber,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 5),
                                  const Text('علامة', style: TextStyle(color: Colors.white, fontSize: 14)),
                                ],
                              ),
                            ),
                            // أزرار تكبير وتصغير الخط
                            Row(
                              children: [
                                InkWell(
                                  onTap: () async {
                                    setState(() => _fontSize = (_fontSize + 2).clamp(16.0, 52.0));
                                    final prefs = await SharedPreferences.getInstance();
                                    await prefs.setDouble('font_size', _fontSize);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.white54),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text('أ+', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () async {
                                    setState(() => _fontSize = (_fontSize - 2).clamp(16.0, 52.0));
                                    final prefs = await SharedPreferences.getInstance();
                                    await prefs.setDouble('font_size', _fontSize);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.white54),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text('أ-', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                            // زر الوضع الليلي
                            IconButton(
                              icon: Icon(
                                _isNightMode ? Icons.wb_sunny : Icons.nightlight_round,
                                color: Colors.amber,
                                size: 21,
                              ),
                              onPressed: () async {
                                final prefs = await SharedPreferences.getInstance();
                                setState(() => _isNightMode = !_isNightMode);
                                await prefs.setBool('night_mode', _isNightMode);
                              },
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
      ),
    );
  }
}
          
