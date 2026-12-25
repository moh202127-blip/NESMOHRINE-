import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const QuranWarshApp());
}

class QuranWarshApp extends StatelessWidget {
  const QuranWarshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'القرآن الكريم - رواية ورش',
      theme: ThemeData(
        primaryColor: const Color(0xFF1B5E20),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: QuranHomePage(),
      ),
    );
  }
}

class QuranHomePage extends StatefulWidget {
  const QuranHomePage({super.key});

  @override
  State<QuranHomePage> createState() => _QuranHomePageState();
}

class _QuranHomePageState extends State<QuranHomePage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _selectedSurah = 1;
  int _selectedReciterIndex = 0;
  bool _isPlaying = false;
  bool _isLoadingAudio = false;
  bool _isLoadingText = false;
  List<Map<String, dynamic>> _ayahs = [];

  final List<Map<String, String>> _reciters = [
    {
      'name': 'الشيخ ياسين الجزائري (ورش)',
      'host': 'server11.mp3quran.net',
      'path': 'yassin',
    },
    {
      'name': 'الشيخ العيون الكوشي (ورش)',
      'host': 'server11.mp3quran.net',
      'path': 'koshi',
    },
    {
      'name': 'الشيخ عمر القزابري (ورش)',
      'host': 'server9.mp3quran.net',
      'path': 'kazabri',
    },
  ];

  final List<String> _surahNames = [
    "الفاتحة", "البقرة", "آل عمران", "النساء", "المائدة", "الأنعام", "الأعراف", "الأنفال", "التوبة", "يونس",
    "هود", "يوسف", "الرعد", "إبراهيم", "الحجر", "النحل", "الإسراء", "الكهف", "مريم", "طه",
    "الأنبياء", "الحج", "المؤمنون", "النور", "الفرقان", "الشعراء", "النمل", "القصص", "العنكبوت", "الروم",
    "لقمان", "السجدة", "الأحزاب", "سبأ", "فاطر", "يس", "الصافات", "ص", "الزمر", "غافر",
    "فصلت", "الشورى", "الزخرف", "الدخان", "الجاثية", "الأحقاف", "محمد", "الفتح", "الحجرات", "ق",
    "الذاريات", "الطور", "النجم", "القمر", "الرحمن", "الواقعة", "الحديد", "المجادلة", "الحشر", "الممتحنة",
    "الصف", "الجمعة", "المنافقون", "التغابن", "الطلاق", "التحريم", "الملك", "القلم", "الحاقة", "المعارج",
    "نوح", "الجن", "المزمل", "المدثر", "القيامة", "الإنسان", "المرسلات", "النبأ", "النازعات", "عبس",
    "التكوير", "الانفطار", "المطففين", "الانشقاق", "البروج", "الطارق", "الأعلى", "الغاشية", "الفجر", "البلد",
    "الشمس", "الليل", "الضحى", "الشرح", "التين", "العلق", "القدر", "البينة", "الزلزلة", "العاديات",
    "القارعة", "التكاثر", "العصر", "الهمزة", "الفيل", "قريش", "الماعون", "الكوثر", "الكافرون", "النصر",
    "المسد", "الإخلاص", "الفلق", "الناس"
  ];

  @override
  void initState() {
    super.initState();
    _fetchSurahText(_selectedSurah);
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
          if (state == PlayerState.playing || state == PlayerState.stopped || state == PlayerState.completed) {
            _isLoadingAudio = false;
          }
        });
      }
    });
  }

  Future<void> _fetchSurahText(int surahNumber) async {
    setState(() {
      _isLoadingText = true;
      _ayahs = [];
    });

    try {
      // المحاولة الأولى: API القرآن برواية ورش
      final uri1 = Uri.https('api.alquran.cloud', '/v1/surah/$surahNumber/ar.warsh');
      final res1 = await http.get(uri1).timeout(const Duration(seconds: 12));
      if (res1.statusCode == 200) {
        final data = json.decode(utf8.decode(res1.bodyBytes));
        final List rawAyahs = data['data']['ayahs'];
        if (rawAyahs.isNotEmpty) {
          setState(() {
            _ayahs = rawAyahs.map((a) => {
              'text': a['text'].toString(),
              'num': a['numberInSurah'].toString(),
            }).toList();
            _isLoadingText = false;
          });
          return;
        }
      }
    } catch (_) {}

    try {
      // المحاولة الثانية الاحتياطية: Quran.com API
      final uri2 = Uri.https('quran.com', '/api/v4/quran/verses/uthmani', {
        'chapter_number': surahNumber.toString(),
      });
      final res2 = await http.get(uri2).timeout(const Duration(seconds: 12));
      if (res2.statusCode == 200) {
        final data = json.decode(utf8.decode(res2.bodyBytes));
        final List verses = data['verses'];
        setState(() {
          _ayahs = verses.asMap().entries.map((e) => {
            'text': e.value['text_uthmani'].toString(),
            'num': (e.key + 1).toString(),
          }).toList();
          _isLoadingText = false;
        });
        return;
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _isLoadingText = false);
    }
  }

  Future<void> _playAudio() async {
    setState(() => _isLoadingAudio = true);
    String surahStr = _selectedSurah.toString().padLeft(3, '0');
    final reciter = _reciters[_selectedReciterIndex];
    final audioUri = Uri.https(reciter['host']!, '/${reciter['path']}/$surahStr.mp3');

    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(audioUri.toString()));
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingAudio = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر تشغيل الصوت، تأكد من الاتصال بالإنترنت')),
        );
      }
    }
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _isLoadingAudio = false;
      });
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('القرآن الكريم - رواية ورش', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Icon(Icons.menu_book_rounded, color: Color(0xFFFFD54F), size: 42),
                SizedBox(height: 8),
                Text(
                  'وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'قراءة واستماع • رواية ورش عن نافع',
                  style: TextStyle(color: Color(0xFFC8E6C9), fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<int>(
            value: _selectedSurah,
            decoration: InputDecoration(
              labelText: 'اختر السورة',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: List.generate(114, (index) {
              return DropdownMenuItem(
                value: index + 1,
                child: Text('${index + 1}. سورة ${_surahNames[index]}'),
              );
            }),
            onChanged: (val) {
              if (val != null) {
                setState(() => _selectedSurah = val);
                _stopAudio();
                _fetchSurahText(val);
              }
            },
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<int>(
            value: _selectedReciterIndex,
            decoration: InputDecoration(
              labelText: 'اختر القارئ (برواية ورش)',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: List.generate(_reciters.length, (index) {
              return DropdownMenuItem(
                value: index,
                child: Text(_reciters[index]['name']!),
              );
            }),
            onChanged: (val) {
              if (val != null) {
                setState(() => _selectedReciterIndex = val);
                if (_isPlaying) _playAudio();
              }
            },
          ),
          const SizedBox(height: 16),

          Card(
            color: Colors.white,
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'سورة ${_surahNames[_selectedSurah - 1]}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _reciters[_selectedReciterIndex]['name']!,
                    style: TextStyle(color: Colors.grey[700], fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                        onPressed: _isLoadingAudio ? null : _playAudio,
                        icon: _isLoadingAudio
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Icon(_isPlaying ? Icons.volume_up : Icons.play_arrow),
                        label: Text(_isPlaying ? 'جاري التلاوة...' : 'استماع'),
                      ),
                      const SizedBox(width: 12),
                      IconButton.outlined(
                        onPressed: _stopAudio,
                        icon: const Icon(Icons.stop, color: Color(0xFF1B5E20)),
                        tooltip: 'إيقاف',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            color: const Color(0xFFFFFDF7),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFD4AF37), width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.auto_stories, color: Color(0xFF1B5E20), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'نص سورة ${_surahNames[_selectedSurah - 1]} (رواية ورش)',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Color(0xFFE0D6B8)),
                  if (_isLoadingText)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: Color(0xFF1B5E20)),
                    )
                  else if (_ayahs.isEmpty)
                    Column(
                      children: [
                        const Text(
                          'تعذّر تحميل نص السورة، تحقق من اتصالك بالإنترنت.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: () => _fetchSurahText(_selectedSurah),
                          icon: const Icon(Icons.refresh, color: Color(0xFF1B5E20)),
                          label: const Text('إعادة المحاولة', style: TextStyle(color: Color(0xFF1B5E20))),
                        ),
                      ],
                    )
                  else
                    SelectableText(
                      _ayahs.map((a) => '${a['text']} ﴿${a['num']}﴾').join(' '),
                      textAlign: TextAlign.justify,
                      style: const TextStyle(
                        fontSize: 22,
                        height: 2.1,
                        color: Colors.black87,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

