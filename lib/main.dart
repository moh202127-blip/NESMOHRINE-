import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:audioplayers/audioplayers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const AlMushafAlSharifApp());
}

class AlMushafAlSharifApp extends StatelessWidget {
  const AlMushafAlSharifApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'المصحف الشريف',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: QuranReaderScreen(),
      ),
    );
  }
}

class SurahInfo {
  final int number;
  final String name;
  final int startPage;
  final String type;

  const SurahInfo(this.number, this.name, this.startPage, this.type);
}

class ReciterInfo {
  final String name;
  final String riwayah;
  final String folder;

  const ReciterInfo(this.name, this.riwayah, this.folder);
}

// قائمة أفضل 50 قارئاً وتلاوة
const List<ReciterInfo> top50Reciters = [
  ReciterInfo('الشيخ ياسين الجزائري', 'ورش عن نافع', 'warsh/yassin_al_jazaery_64kbps'),
  ReciterInfo('الشيخ إبراهيم الدوسري', 'ورش عن نافع', 'warsh/warsh_ibrahim_aldosary_128kbps'),
  ReciterInfo('الشيخ عبد الباسط عبد الصمد', 'ورش عن نافع', 'warsh/warsh_Abdul_Basit_128kbps'),
  ReciterInfo('الشيخ مشاري راشد العفاسي (جودة عالية)', 'حفص عن عاصم', 'Alafasy_128kbps'),
  ReciterInfo('الشيخ مشاري راشد العفاسي (متوسطة)', 'حفص عن عاصم', 'Alafasy_64kbps'),
  ReciterInfo('الشيخ عبد الرحمن السديس (جودة عالية)', 'حفص عن عاصم', 'Abdurrahmaan_As-Sudais_192kbps'),
  ReciterInfo('الشيخ عبد الرحمن السديس (متوسطة)', 'حفص عن عاصم', 'Abdurrahmaan_As-Sudais_64kbps'),
  ReciterInfo('الشيخ سعود الشريم (جودة عالية)', 'حفص عن عاصم', 'Saood_ash-Shuraym_128kbps'),
  ReciterInfo('الشيخ سعود الشريم (متوسطة)', 'حفص عن عاصم', 'Saood_ash-Shuraym_64kbps'),
  ReciterInfo('الشيخ ماهر المعيقلي (جودة عالية)', 'حفص عن عاصم', 'MaherAlMuaiqly128kbps'),
  ReciterInfo('الشيخ ماهر المعيقلي (متوسطة)', 'حفص عن عاصم', 'Maher_AlMuaiqly_64kbps'),
  ReciterInfo('الشيخ سعد الغامدي', 'حفص عن عاصم', 'Ghamadi_40kbps'),
  ReciterInfo('الشيخ ياسر الدوسري', 'حفص عن عاصم', 'Yasser_Ad-Dussary_128kbps'),
  ReciterInfo('الشيخ ناصر القطامي', 'حفص عن عاصم', 'Nasser_Alqatami_128kbps'),
  ReciterInfo('الشيخ محمود خليل الحصري (مرتل 128)', 'حفص عن عاصم', 'Husary_128kbps'),
  ReciterInfo('الشيخ محمود خليل الحصري (مرتل 64)', 'حفص عن عاصم', 'Husary_64kbps'),
  ReciterInfo('الشيخ محمود خليل الحصري (مجود 128)', 'حفص عن عاصم', 'Husary_128kbps_Mujawwad'),
  ReciterInfo('الشيخ محمود خليل الحصري (مجود 64)', 'حفص عن عاصم', 'Husary_Mujawwad_64kbps'),
  ReciterInfo('الشيخ محمود خليل الحصري (المعلم)', 'حفص عن عاصم', 'Husary_Muallim_128kbps'),
  ReciterInfo('الشيخ محمد صديق المنشاوي (مرتل)', 'حفص عن عاصم', 'Minshawy_Murattal_128kbps'),
  ReciterInfo('الشيخ محمد صديق المنشاوي (مجود 192)', 'حفص عن عاصم', 'Minshawy_Mujawwad_192kbps'),
  ReciterInfo('الشيخ محمد صديق المنشاوي (مجود 64)', 'حفص عن عاصم', 'Minshawy_Mujawwad_64kbps'),
  ReciterInfo('الشيخ عبد الباسط عبد الصمد (مرتل 192)', 'حفص عن عاصم', 'Abdul_Basit_Murattal_192kbps'),
  ReciterInfo('الشيخ عبد الباسط عبد الصمد (مرتل 64)', 'حفص عن عاصم', 'Abdul_Basit_Murattal_64kbps'),
  ReciterInfo('الشيخ عبد الباسط عبد الصمد (مجود)', 'حفص عن عاصم', 'Abdul_Basit_Mujawwad_128kbps'),
  ReciterInfo('الشيخ أبو بكر الشاطري (جودة عالية)', 'حفص عن عاصم', 'Abu_Bakr_Ash-Shaatree_128kbps'),
  ReciterInfo('الشيخ أبو بكر الشاطري (متوسطة)', 'حفص عن عاصم', 'Abu_Bakr_Ash-Shaatree_64kbps'),
  ReciterInfo('الشيخ أحمد بن علي العجمي (128)', 'حفص عن عاصم', 'Ahmed_ibn_Ali_al-Ajamy_128kbps_ketaballah.net'),
  ReciterInfo('الشيخ أحمد بن علي العجمي (64)', 'حفص عن عاصم', 'Ahmed_ibn_Ali_al-Ajamy_64kbps_QuranExplorer.Com'),
  ReciterInfo('الشيخ علي بن عبد الرحمن الحذيفي (128)', 'حفص عن عاصم', 'Hudhaify_128kbps'),
  ReciterInfo('الشيخ علي بن عبد الرحمن الحذيفي (64)', 'حفص عن عاصم', 'Hudhaify_64kbps'),
  ReciterInfo('الشيخ محمد أيوب (جودة عالية)', 'حفص عن عاصم', 'Muhammad_Ayyoub_128kbps'),
  ReciterInfo('الشيخ محمد أيوب (متوسطة)', 'حفص عن عاصم', 'Muhammad_Ayyoub_64kbps'),
  ReciterInfo('الشيخ محمد جبريل (جودة عالية)', 'حفص عن عاصم', 'Muhammad_Jibreel_128kbps'),
  ReciterInfo('الشيخ محمد جبريل (متوسطة)', 'حفص عن عاصم', 'Muhammad_Jibreel_64kbps'),
  ReciterInfo('الشيخ هاني الرفاعي (جودة عالية)', 'حفص عن عاصم', 'Hani_Rifai_192kbps'),
  ReciterInfo('الشيخ هاني الرفاعي (متوسطة)', 'حفص عن عاصم', 'Hani_Rifai_64kbps'),
  ReciterInfo('الشيخ عبد الله بصفر (جودة عالية)', 'حفص عن عاصم', 'Abdullah_Basfar_192kbps'),
  ReciterInfo('الشيخ عبد الله بصفر (متوسطة)', 'حفص عن عاصم', 'Abdullah_Basfar_64kbps'),
  ReciterInfo('الشيخ عبد الله عواد الجهني', 'حفص عن عاصم', 'Abdullaah_3awwaad_Al-Juhaynee_128kbps'),
  ReciterInfo('الشيخ صلاح البدير', 'حفص عن عاصم', 'Salah_Al_Budair_128kbps'),
  ReciterInfo('الشيخ عبد المحسن القاسم', 'حفص عن عاصم', 'Muhsin_Al_Qasim_192kbps'),
  ReciterInfo('الشيخ صلاح بو خاطر', 'حفص عن عاصم', 'Salaah_AbdulRahman_Bukhatir_128kbps'),
  ReciterInfo('الشيخ عبد الله المطرود', 'حفص عن عاصم', 'Abdullah_Matroud_128kbps'),
  ReciterInfo('الشيخ محمد محمود الطبلاوي (128)', 'حفص عن عاصم', 'Mohammad_al_Tablaway_128kbps'),
  ReciterInfo('الشيخ محمد محمود الطبلاوي (64)', 'حفص عن عاصم', 'Mohammad_al_Tablaway_64kbps'),
  ReciterInfo('الشيخ أحمد نعينع', 'حفص عن عاصم', 'Ahmed_Neana_128kbps'),
  ReciterInfo('الشيخ خليفة الطنيجي', 'حفص عن عاصم', 'khalefa_al_tunaiji_64kbps'),
  ReciterInfo('الشيخ محمود علي البنا', 'حفص عن عاصم', 'mahmoud_ali_al_banna_32kbps'),
  ReciterInfo('الشيخ خالد عبد الله القحطاني', 'حفص عن عاصم', 'Khaalid_Abdullaah_al-Qahtaanee_192kbps'),
];

// فهرس السور الـ 114 (من الفاتحة 1 إلى الناس 604)
const List<SurahInfo> surahsList = [
  SurahInfo(1, 'الفاتحة', 1, 'مكية'),
  SurahInfo(2, 'البقرة', 2, 'مدنية'),
  SurahInfo(3, 'آل عمران', 50, 'مدنية'),
  SurahInfo(4, 'النساء', 77, 'مدنية'),
  SurahInfo(5, 'المائدة', 106, 'مدنية'),
  SurahInfo(6, 'الأنعام', 128, 'مكية'),
  SurahInfo(7, 'الأعراف', 151, 'مكية'),
  SurahInfo(8, 'الأنفال', 177, 'مدنية'),
  SurahInfo(9, 'التوبة', 187, 'مدنية'),
  SurahInfo(10, 'يونس', 208, 'مكية'),
  SurahInfo(11, 'هود', 221, 'مكية'),
  SurahInfo(12, 'يوسف', 235, 'مكية'),
  SurahInfo(13, 'الرعد', 249, 'مدنية'),
  SurahInfo(14, 'إبراهيم', 255, 'مكية'),
  SurahInfo(15, 'الحجر', 262, 'مكية'),
  SurahInfo(16, 'النحل', 267, 'مكية'),
  SurahInfo(17, 'الإسراء', 282, 'مكية'),
  SurahInfo(18, 'الكهف', 293, 'مكية'),
  SurahInfo(19, 'مريم', 305, 'مكية'),
  SurahInfo(20, 'طه', 312, 'مكية'),
  SurahInfo(21, 'الأنبياء', 322, 'مكية'),
  SurahInfo(22, 'الحج', 332, 'مدنية'),
  SurahInfo(23, 'المؤمنون', 342, 'مكية'),
  SurahInfo(24, 'النور', 350, 'مدنية'),
  SurahInfo(25, 'الفرقان', 359, 'مكية'),
  SurahInfo(26, 'الشعراء', 367, 'مكية'),
  SurahInfo(27, 'النمل', 377, 'مكية'),
  SurahInfo(28, 'القصص', 385, 'مكية'),
  SurahInfo(29, 'العنكبوت', 396, 'مكية'),
  SurahInfo(30, 'الروم', 404, 'مكية'),
  SurahInfo(31, 'لقمان', 411, 'مكية'),
  SurahInfo(32, 'السجدة', 415, 'مكية'),
  SurahInfo(33, 'الأحزاب', 418, 'مدنية'),
  SurahInfo(34, 'سبأ', 428, 'مكية'),
  SurahInfo(35, 'فاطر', 434, 'مكية'),
  SurahInfo(36, 'يس', 440, 'مكية'),
  SurahInfo(37, 'الصافات', 446, 'مكية'),
  SurahInfo(38, 'ص', 453, 'مكية'),
  SurahInfo(39, 'الزمر', 458, 'مكية'),
  SurahInfo(40, 'غافر', 467, 'مكية'),
  SurahInfo(41, 'فصلت', 477, 'مكية'),
  SurahInfo(42, 'الشورى', 483, 'مكية'),
  SurahInfo(43, 'الزخرف', 489, 'مكية'),
  SurahInfo(44, 'الدخان', 496, 'مكية'),
  SurahInfo(45, 'الجاثية', 499, 'مكية'),
  SurahInfo(46, 'الأحقاف', 502, 'مكية'),
  SurahInfo(47, 'محمد', 507, 'مدنية'),
  SurahInfo(48, 'الفتح', 511, 'مدنية'),
  SurahInfo(49, 'الحجرات', 515, 'مدنية'),
  SurahInfo(50, 'ق', 518, 'مكية'),
  SurahInfo(51, 'الذاريات', 520, 'مكية'),
  SurahInfo(52, 'الطور', 523, 'مكية'),
  SurahInfo(53, 'النجم', 526, 'مكية'),
  SurahInfo(54, 'القمر', 528, 'مكية'),
  SurahInfo(55, 'الرحمن', 531, 'مدنية'),
  SurahInfo(56, 'الواقعة', 534, 'مكية'),
  SurahInfo(57, 'الحديد', 537, 'مدنية'),
  SurahInfo(58, 'المجادلة', 542, 'مدنية'),
  SurahInfo(59, 'الحشر', 545, 'مدنية'),
  SurahInfo(60, 'الممتحنة', 549, 'مدنية'),
  SurahInfo(61, 'الصف', 551, 'مدنية'),
  SurahInfo(62, 'الجمعة', 553, 'مدنية'),
  SurahInfo(63, 'المنافقون', 554, 'مدنية'),
  SurahInfo(64, 'التغابن', 556, 'مدنية'),
  SurahInfo(65, 'الطلاق', 558, 'مدنية'),
  SurahInfo(66, 'التحريم', 560, 'مدنية'),
  SurahInfo(67, 'الملك', 562, 'مكية'),
  SurahInfo(68, 'القلم', 564, 'مكية'),
  SurahInfo(69, 'الحاقة', 566, 'مكية'),
  SurahInfo(70, 'المعارج', 568, 'مكية'),
  SurahInfo(71, 'نوح', 570, 'مكية'),
  SurahInfo(72, 'الجن', 572, 'مكية'),
  SurahInfo(73, 'المزمل', 574, 'مكية'),
  SurahInfo(74, 'المدثر', 575, 'مكية'),
  SurahInfo(75, 'القيامة', 577, 'مكية'),
  SurahInfo(76, 'الإنسان', 578, 'مدنية'),
  SurahInfo(77, 'المرسلات', 580, 'مكية'),
  SurahInfo(78, 'النبأ', 582, 'مكية'),
  SurahInfo(79, 'النازعات', 583, 'مكية'),
  SurahInfo(80, 'عبس', 585, 'مكية'),
  SurahInfo(81, 'التكوير', 586, 'مكية'),
  SurahInfo(82, 'الانفطار', 587, 'مكية'),
  SurahInfo(83, 'المطففين', 587, 'مكية'),
  SurahInfo(84, 'الانشقاق', 589, 'مكية'),
  SurahInfo(85, 'البروج', 590, 'مكية'),
  SurahInfo(86, 'الطارق', 591, 'مكية'),
  SurahInfo(87, 'الأعلى', 591, 'مكية'),
  SurahInfo(88, 'الغاشية', 592, 'مكية'),
  SurahInfo(89, 'الفجر', 593, 'مكية'),
  SurahInfo(90, 'البلد', 594, 'مكية'),
  SurahInfo(91, 'الشمس', 595, 'مكية'),
  SurahInfo(92, 'الليل', 595, 'مكية'),
  SurahInfo(93, 'الضحى', 596, 'مكية'),
  SurahInfo(94, 'الشرح', 596, 'مكية'),
  SurahInfo(95, 'التين', 597, 'مكية'),
  SurahInfo(96, 'العلق', 597, 'مكية'),
  SurahInfo(97, 'القدر', 598, 'مكية'),
  SurahInfo(98, 'البينة', 598, 'مدنية'),
  SurahInfo(99, 'الزلزلة', 599, 'مدنية'),
  SurahInfo(100, 'العاديات', 599, 'مكية'),
  SurahInfo(101, 'القارعة', 600, 'مكية'),
  SurahInfo(102, 'التكاثر', 600, 'مكية'),
  SurahInfo(103, 'العصر', 601, 'مكية'),
  SurahInfo(104, 'الهمزة', 601, 'مكية'),
  SurahInfo(105, 'الفيل', 601, 'مكية'),
  SurahInfo(106, 'قريش', 602, 'مكية'),
  SurahInfo(107, 'الماعون', 602, 'مكية'),
  SurahInfo(108, 'الكوثر', 602, 'مكية'),
  SurahInfo(109, 'الكافرون', 603, 'مكية'),
  SurahInfo(110, 'النصر', 603, 'مدنية'),
  SurahInfo(111, 'المسد', 603, 'مكية'),
  SurahInfo(112, 'الإخلاص', 604, 'مكية'),
  SurahInfo(113, 'الفلق', 604, 'مكية'),
  SurahInfo(114, 'الناس', 604, 'مكية'),
];

class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({super.key});

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final TransformationController _transformationController = TransformationController();
  PageController? _pageController;
  bool? _lastSpreadMode;

  int _currentPage = 1;
  double _pageOffset = 0.0;
  bool _isNightMode = false;
  bool _showControls = true;
  bool _isZoomed = false;
  bool _isTwoPageBookMode = true;
  int _bookmarkedPage = 1;
  Offset? _pointerDownPosition;
  TapDownDetails? _doubleTapDetails;

  int _cachedPagesCount = 0;
  bool _isAutoSyncRunning = false;

  int _selectedReciterIndex = 0;
  bool _isPlaying = false;
  bool _isAudioLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    _setupAudioListeners();
    _transformationController.addListener(_onZoomChanged);
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onZoomChanged);
    _transformationController.dispose();
    _pageController?.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  PageController _ensurePageController(bool isSpreadMode) {
    final targetIndex = isSpreadMode ? ((_currentPage - 1) ~/ 2) : (_currentPage - 1);
    if (_pageController == null || _lastSpreadMode != isSpreadMode) {
      _pageController?.dispose();
      _pageOffset = targetIndex.toDouble();
      _pageController = PageController(initialPage: targetIndex);
      _pageController!.addListener(() {
        if (_pageController != null && _pageController!.hasClients && mounted) {
          setState(() {
            _pageOffset = _pageController!.page ?? targetIndex.toDouble();
          });
        }
      });
      _lastSpreadMode = isSpreadMode;
    }
    return _pageController!;
  }

  void _onZoomChanged() {
    final scale = _transformationController.value.getMaxScaleOnAxis();
    final zoomedNow = scale > 1.05;
    if (zoomedNow != _isZoomed && mounted) {
      setState(() {
        _isZoomed = zoomedNow;
      });
    }
  }

  void _resetZoom() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    }
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    } else if (_doubleTapDetails != null) {
      final position = _doubleTapDetails!.localPosition;
      const double scale = 2.2;
      _transformationController.value = Matrix4.identity()
        ..translate(-position.dx * (scale - 1), -position.dy * (scale - 1))
        ..scale(scale);
    }
  }

  void _setupAudioListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = (state == PlayerState.playing);
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (_currentPage < 604) {
        final nextPage = _currentPage + 1;
        final isSpread = _lastSpreadMode ?? false;
        _animateToPage(nextPage, isSpreadMode: isSpread);
        _playOrPausePageAudio(forcePlayPage: nextPage);
      } else {
        setState(() => _isPlaying = false);
      }
    });
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPage = prefs.getInt('last_page') ?? 1;
    final savedBookmark = prefs.getInt('bookmark_page') ?? 1;
    final savedNight = prefs.getBool('night_mode') ?? false;
    final savedReciter = prefs.getInt('reciter_index') ?? 0;

    if (mounted) {
      setState(() {
        _currentPage = savedPage.clamp(1, 604);
        _bookmarkedPage = savedBookmark.clamp(1, 604);
        _isNightMode = savedNight;
        _selectedReciterIndex = savedReciter.clamp(0, top50Reciters.length - 1);
      });

      final isSpread = _lastSpreadMode ?? false;
      final targetIndex = isSpread ? ((_currentPage - 1) ~/ 2) : (_currentPage - 1);
      if (_pageController != null && _pageController!.hasClients) {
        _pageController!.jumpToPage(targetIndex);
      }
    }

    _startFastAutoOfflineSync();
  }

  Future<void> _startFastAutoOfflineSync() async {
    if (_isAutoSyncRunning) return;
    _isAutoSyncRunning = true;

    final cacheManager = DefaultCacheManager();

    final List<int> orderedPages = [];
    for (int offset = 0; offset < 604; offset++) {
      final forward = _currentPage + offset;
      if (forward <= 604 && !orderedPages.contains(forward)) {
        orderedPages.add(forward);
      }
      final backward = _currentPage - offset;
      if (backward >= 1 && !orderedPages.contains(backward)) {
        orderedPages.add(backward);
      }
    }

    int readyCount = 0;
    const int batchSize = 15;

    for (int i = 0; i < orderedPages.length; i += batchSize) {
      if (!mounted) break;
      final batch = orderedPages.skip(i).take(batchSize).toList();

      await Future.wait(
        batch.map((pageNum) async {
          final url = _getWarshPageUrl(pageNum);
          try {
            final existingFile = await cacheManager.getFileFromCache(url);
            if (existingFile != null) {
              readyCount++;
            } else {
              await cacheManager.downloadFile(url);
              readyCount++;
            }
          } catch (_) {}
        }),
      );

      if (mounted) {
        setState(() {
          _cachedPagesCount = readyCount.clamp(0, 604);
        });
      }
    }

    _isAutoSyncRunning = false;
  }

  Future<void> _saveCurrentPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_page', page);
  }

  Future<void> _saveBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('bookmark_page', _currentPage);
    setState(() {
      _bookmarkedPage = _currentPage;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ العلامة عند صفحة $_currentPage'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _toggleNightMode() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isNightMode = !_isNightMode;
    });
    await prefs.setBool('night_mode', _isNightMode);
  }

  void _goToPage(int targetPage, {bool isSpreadMode = false}) {
    _resetZoom();
    final validPage = targetPage.clamp(1, 604);
    final targetIndex = isSpreadMode ? ((validPage - 1) ~/ 2) : (validPage - 1);

    setState(() {
      _currentPage = validPage;
    });
    if (_pageController != null && _pageController!.hasClients) {
      _pageController!.jumpToPage(targetIndex);
    }
    _saveCurrentPage(validPage);
  }

  void _animateToPage(int targetPage, {bool isSpreadMode = false}) {
    _resetZoom();
    final validPage = targetPage.clamp(1, 604);
    final targetIndex = isSpreadMode ? ((validPage - 1) ~/ 2) : (validPage - 1);

    if (_pageController != null && _pageController!.hasClients) {
      _pageController!.animateToPage(
        targetIndex,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _showJumpToPageDialog(bool isSpreadMode) {
    final controller = TextEditingController(text: '$_currentPage');
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: _isNightMode ? const Color(0xFF1E1E1E) : const Color(0xFFFFFBE6),
            title: const Text(
              'الانتقال إلى صفحة',
              style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: TextStyle(color: _isNightMode ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'أدخل رقم الصفحة (1 - 604)',
                hintStyle: TextStyle(color: _isNightMode ? Colors.white54 : Colors.black45),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onSubmitted: (val) {
                final page = int.tryParse(val.trim());
                Navigator.pop(context);
                if (page != null) _goToPage(page, isSpreadMode: isSpreadMode);
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                onPressed: () {
                  final page = int.tryParse(controller.text.trim());
                  Navigator.pop(context);
                  if (page != null) _goToPage(page, isSpreadMode: isSpreadMode);
                },
                child: const Text('انتقال', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getWarshPageUrl(int pageNum) {
    final padded = pageNum.toString().padLeft(3, '0');
    const host = 'raw.' 'githubusercontent.com';
    const path = 'QuranHub/quran-pages-images/main/ayat/warsh';
    return 'https://$host/$path/$padded.png';
  }

  String _getReciterAudioUrl(int pageNum) {
    final padded = pageNum.toString().padLeft(3, '0');
    final folder = top50Reciters[_selectedReciterIndex].folder;
    const host = 'everyayah.com';
    return 'https://$host/data/$folder/PageMp3s/Page$padded.mp3';
  }

  Future<void> _playOrPausePageAudio({int? forcePlayPage}) async {
    if (_isAudioLoading) return;

    if (forcePlayPage == null && _isPlaying) {
      await _audioPlayer.pause();
      return;
    }

    final pageToPlay = forcePlayPage ?? _currentPage;
    setState(() => _isAudioLoading = true);

    try {
      final url = _getReciterAudioUrl(pageToPlay);
      final cacheManager = DefaultCacheManager();

      FileInfo? fileInfo = await cacheManager.getFileFromCache(url);
      fileInfo ??= await cacheManager.downloadFile(url);

      await _audioPlayer.stop();
      await _audioPlayer.play(DeviceFileSource(fileInfo.file.path));

      for (int nextOffset = 1; nextOffset <= 2; nextOffset++) {
        if (pageToPlay + nextOffset <= 604) {
          final nextUrl = _getReciterAudioUrl(pageToPlay + nextOffset);
          cacheManager.getFileFromCache(nextUrl).then((cached) {
            if (cached == null) {
              cacheManager.downloadFile(nextUrl).catchError((_) => null);
            }
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى الاتصال بالإنترنت لمرة واحدة لحفظ تلاوة هذه الصفحة في الهاتف'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAudioLoading = false);
      }
    }
  }

  void _showReciterPicker() {
    String searchQuery = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _isNightMode ? const Color(0xFF1E1E1E) : const Color(0xFFFFFBE6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredIndices = List.generate(top50Reciters.length, (i) => i)
                .where((i) =>
                    top50Reciters[i].name.contains(searchQuery) ||
                    top50Reciters[i].riwayah.contains(searchQuery))
                .toList();

            return Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.78,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    const Text(
                      'اختر القارئ (50 تلاوة وقارئاً)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: TextField(
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val.trim();
                          });
                        },
                        style: TextStyle(color: _isNightMode ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: 'ابحث باسم الشيخ أو الرواية (ورش / حفص)...',
                          hintStyle: TextStyle(
                            color: _isNightMode ? Colors.white54 : Colors.black45,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(Icons.search, color: Colors.teal),
                          filled: true,
                          fillColor: _isNightMode ? Colors.white10 : Colors.black.withOpacity(0.05),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: filteredIndices.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, idx) {
                          final originalIndex = filteredIndices[idx];
                          final reciter = top50Reciters[originalIndex];
                          final isSelected = originalIndex == _selectedReciterIndex;

                          return ListTile(
                            leading: CircleAvatar(
                              radius: 15,
                              backgroundColor: isSelected ? Colors.teal : Colors.teal.withOpacity(0.15),
                              child: Text(
                                '${originalIndex + 1}',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.teal,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              reciter.name,
                              style: TextStyle(
                                color: _isNightMode ? Colors.white : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              reciter.riwayah,
                              style: TextStyle(
                                color: reciter.riwayah.contains('ورش')
                                    ? Colors.amber.shade700
                                    : (_isNightMode ? Colors.white54 : Colors.black54),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle, color: Colors.teal)
                                : null,
                            onTap: () async {
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setInt('reciter_index', originalIndex);
                              await _audioPlayer.stop();
                              setState(() {
                                _selectedReciterIndex = originalIndex;
                                _isPlaying = false;
                              });
                              if (mounted) Navigator.pop(context);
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
      },
    );
  }

  String _getCurrentSurahName() {
    String name = surahsList.first.name;
    for (final surah in surahsList) {
      if (_currentPage >= surah.startPage) {
        name = surah.name;
      } else {
        break;
      }
    }
    return 'سورة $name';
  }

  int _getCurrentJuz() {
    if (_currentPage <= 21) return 1;
    if (_currentPage >= 582) return 30;
    return ((_currentPage - 2) ~/ 20) + 1;
  }

  int _getCurrentHizb() {
    if (_currentPage <= 11) return 1;
    if (_currentPage >= 592) return 60;
    return ((_currentPage - 2) ~/ 10) + 1;
  }

  void _showIndexDialog(bool isSpreadMode) {
    String surahSearch = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _isNightMode ? const Color(0xFF1E1E1E) : const Color(0xFFFFFBE6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredSurahs = surahsList
                .where((s) => s.name.contains(surahSearch) || '${s.number}' == surahSearch)
                .toList();

            return Directionality(
              textDirection: TextDirection.rtl,
              child: DefaultTabController(
                length: 2,
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.78,
                  child: Column(
                    children: [
                      TabBar(
                        labelColor: Colors.teal,
                        unselectedLabelColor: _isNightMode ? Colors.white70 : Colors.black54,
                        indicatorColor: Colors.teal,
                        tabs: const [
                          Tab(text: 'فهرس السور (114)'),
                          Tab(text: 'فهرس الأحزاب (60)'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                                  child: TextField(
                                    onChanged: (val) => setModalState(() => surahSearch = val.trim()),
                                    style: TextStyle(color: _isNightMode ? Colors.white : Colors.black87),
                                    decoration: InputDecoration(
                                      hintText: 'ابحث باسم السورة أو رقمها...',
                                      hintStyle: TextStyle(
                                        color: _isNightMode ? Colors.white54 : Colors.black45,
                                        fontSize: 13,
                                      ),
                                      prefixIcon: const Icon(Icons.search, color: Colors.teal),
                                      filled: true,
                                      fillColor: _isNightMode ? Colors.white10 : Colors.black.withOpacity(0.05),
                                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: filteredSurahs.length,
                                    separatorBuilder: (_, __) => const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final surah = filteredSurahs[index];
                                      return ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: Colors.teal.withOpacity(0.15),
                                          child: Text(
                                            '${surah.number}',
                                            style: const TextStyle(
                                              color: Colors.teal,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          'سورة ${surah.name}',
                                          style: TextStyle(
                                            color: _isNightMode ? Colors.white : Colors.black87,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Text(
                                          surah.type,
                                          style: TextStyle(
                                            color: _isNightMode ? Colors.white60 : Colors.black54,
                                            fontSize: 12,
                                          ),
                                        ),
                                        trailing: Text(
                                          'صفحة ${surah.startPage}',
                                          style: const TextStyle(
                                            color: Colors.teal,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        onTap: () {
                                          Navigator.pop(context);
                                          _goToPage(surah.startPage, isSpreadMode: isSpreadMode);
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                            ListView.separated(
                              itemCount: 60,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final hizbNum = index + 1;
                                final page = (hizbNum == 1)
                                    ? 1
                                    : ((hizbNum - 1) * 10 + 2).clamp(1, 604);
                                return ListTile(
                                  leading: const Icon(Icons.bookmark_border, color: Colors.teal),
                                  title: Text(
                                    'الحزب $hizbNum',
                                    style: TextStyle(
                                      color: _isNightMode ? Colors.white : Colors.black87,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: Text(
                                    'صفحة $page',
                                    style: const TextStyle(color: Colors.teal),
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _goToPage(page, isSpreadMode: isSpreadMode);
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPageImage(int pageNum) {
    return CachedNetworkImage(
      imageUrl: _getWarshPageUrl(pageNum),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.contain,
      fadeInDuration: Duration.zero,
      placeholder: (context, url) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.teal),
            const SizedBox(height: 12),
            Text(
              'جاري تحميل صفحة $pageNum...',
              style: TextStyle(
                color: _isNightMode ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
      errorWidget: (context, url, error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, color: Colors.red, size: 38),
              const SizedBox(height: 8),
              Text(
                'يرجى الاتصال بالإنترنت لتحميل صفحة $pageNum',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 14),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {});
                  _startFastAutoOfflineSync();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // بناء صفحة الكتاب مع تأثير الطي ثلاثي الأبعاد وظل كعب المصحف
  Widget _buildBookPageView(int itemIndex, bool isSpreadMode) {
    final bgColor = _isNightMode ? Colors.black : const Color(0xFFFFFBE6);

    final double delta = itemIndex - _pageOffset;
    final double clampedDelta = delta.clamp(-1.0, 1.0);
    // زاوية الطي متوافقة مع التقليب من اليسار إلى اليمين
    final double rotationY = -clampedDelta * 0.45;
    final double shadowIntensity = (clampedDelta.abs() * 0.35).clamp(0.0, 0.35);

    Widget content;

    if (isSpreadMode) {
      // في الوضع الأفقي: سورة الفاتحة (الصفحة الفردية) على اليمين والصفحة الزوجية على اليسار
      final int rightPage = (itemIndex * 2) + 1;
      final int leftPage = rightPage + 1;

      content = Row(
        textDirection: TextDirection.rtl,
        children: [
          Expanded(
            child: Stack(
              children: [
                _buildPageImage(rightPage),
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  width: 18,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(_isNightMode ? 0.4 : 0.14),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1.5,
            color: _isNightMode ? Colors.white24 : Colors.brown.withOpacity(0.25),
          ),
          Expanded(
            child: leftPage <= 604
                ? Stack(
                    children: [
                      _buildPageImage(leftPage),
                      Positioned(
                        top: 0,
                        bottom: 0,
                        right: 0,
                        width: 18,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(_isNightMode ? 0.4 : 0.14),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      );
    } else {
      // في الوضع الطولي: سورة الفاتحة (صفحة 1) تبدأ بظل الكعب على اليمين
      final int pageNum = itemIndex + 1;
      final bool isRightPage = pageNum % 2 != 0;

      content = Stack(
        children: [
          Center(child: _buildPageImage(pageNum)),
          Positioned(
            top: 0,
            bottom: 0,
            right: isRightPage ? 0 : null,
            left: isRightPage ? null : 0,
            width: 16,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: isRightPage ? Alignment.centerLeft : Alignment.centerRight,
                  end: isRightPage ? Alignment.centerRight : Alignment.centerLeft,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(_isNightMode ? 0.35 : 0.10),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Transform(
      alignment: clampedDelta >= 0 ? Alignment.centerLeft : Alignment.centerRight,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..rotateY(rotationY),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: bgColor,
          boxShadow: [
            if (shadowIntensity > 0.01)
              BoxShadow(
                color: Colors.black.withOpacity(shadowIntensity),
                blurRadius: 18,
                spreadRadius: 2,
              ),
          ],
        ),
        child: SafeArea(
          child: ColorFiltered(
            colorFilter: _isNightMode
                ? const ColorFilter.matrix([
                    -1, 0, 0, 0, 255,
                    0, -1, 0, 0, 255,
                    0, 0, -1, 0, 255,
                    0, 0, 0, 1, 0,
                  ])
                : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
            child: content,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isNightMode ? Colors.black : const Color(0xFFFFFBE6);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final bool isSpreadMode = isLandscape && _isTwoPageBookMode;
    final int totalItems = isSpreadMode ? 302 : 604;
    final screenWidth = MediaQuery.of(context).size.width;
    final pageController = _ensurePageController(isSpreadMode);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // سورة الفاتحة تبدأ من اليمين وتقليب الصفحات من اليسار إلى اليمين (LTR)
          Directionality(
            textDirection: TextDirection.ltr,
            child: GestureDetector(
              onDoubleTapDown: (details) => _doubleTapDetails = details,
              onDoubleTap: _handleDoubleTap,
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: 1.0,
                maxScale: 3.5,
                panEnabled: _isZoomed,
                child: Listener(
                  onPointerDown: (event) {
                    _pointerDownPosition = event.position;
                  },
                  onPointerUp: (event) {
                    if (_pointerDownPosition != null && !_isZoomed) {
                      final distance = (event.position - _pointerDownPosition!).distance;
                      if (distance < 10.0) {
                        final tapX = event.position.dx;
                        final step = isSpreadMode ? 2 : 1;
                        if (tapX > screenWidth * 0.78) {
                          // النقر على اليمين: تقليب الصفحة للأمام
                          if (_currentPage + step <= 604) {
                            _animateToPage(_currentPage + step, isSpreadMode: isSpreadMode);
                          }
                        } else if (tapX < screenWidth * 0.22) {
                          // النقر على اليسار: تقليب الصفحة للخلف
                          if (_currentPage - step >= 1) {
                            _animateToPage(_currentPage - step, isSpreadMode: isSpreadMode);
                          }
                        } else {
                          setState(() => _showControls = !_showControls);
                        }
                      }
                    }
                  },
                  child: AbsorbPointer(
                    absorbing: _isZoomed,
                    child: PageView.builder(
                      key: ValueKey('book_view_$isSpreadMode'),
                      controller: pageController,
                      itemCount: totalItems,
                      onPageChanged: (index) {
                        final newPage = isSpreadMode ? ((index * 2) + 1) : (index + 1);
                        if (newPage != _currentPage &&
                            newPage >= 1 &&
                            newPage <= 604) {
                          setState(() => _currentPage = newPage);
                          _saveCurrentPage(newPage);
                          if (_isPlaying) {
                            _playOrPausePageAudio(forcePlayPage: newPage);
                          }
                        }
                      },
                      itemBuilder: (context, index) =>
                          _buildBookPageView(index, isSpreadMode),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // زر إعادة الحجم الطبيعي عند التكبير
          if (_isZoomed)
            Positioned(
              bottom: _showControls ? 145 : 20,
              left: 20,
              child: FloatingActionButton.small(
                backgroundColor: Colors.teal,
                onPressed: _resetZoom,
                tooltip: 'إعادة الحجم الطبيعي',
                child: const Icon(Icons.zoom_out_map, color: Colors.white),
              ),
            ),

          // الشريط العلوي
          if (_showControls)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.78),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'الجزء ${_getCurrentJuz()} • الحزب ${_getCurrentHizb()}',
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                      InkWell(
                        onTap: () => _showJumpToPageDialog(isSpreadMode),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isSpreadMode && _currentPage < 604
                                    ? '$_currentPage - ${_currentPage + 1}'
                                    : '$_currentPage',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.edit, color: Colors.white70, size: 12),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            _getCurrentSurahName(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_cachedPagesCount >= 604)
                            const Icon(Icons.offline_pin, color: Colors.greenAccent, size: 18)
                          else if (_cachedPagesCount > 0)
                            Text(
                              '$_cachedPagesCount/604',
                              style: const TextStyle(
                                color: Colors.amberAccent,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // الشريط السفلي مع شريط التمرير من اليسار (1) إلى اليمين (604)
          if (_showControls)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.85),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: SizedBox(
                          height: 26,
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                            ),
                            child: Slider(
                              value: _currentPage.toDouble(),
                              min: 1,
                              max: 604,
                              activeColor: Colors.teal,
                              inactiveColor: Colors.white24,
                              onChanged: (val) {
                                _goToPage(val.round(), isSpreadMode: isSpreadMode);
                              },
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: InkWell(
                              onTap: _showReciterPicker,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.record_voice_over, color: Colors.amber, size: 16),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        top50Reciters[_selectedReciterIndex].name,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 12),
                                      ),
                                    ),
                                    const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => _playOrPausePageAudio(),
                            child: CircleAvatar(
                              radius: 17,
                              backgroundColor: Colors.teal,
                              child: _isAudioLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      _isPlaying ? Icons.pause : Icons.play_arrow,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Divider(color: Colors.white24, height: 1),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildBottomAction(
                            icon: Icons.menu_book,
                            label: 'الفهرس',
                            onTap: () => _showIndexDialog(isSpreadMode),
                          ),
                          _buildBottomAction(
                            icon: Icons.bookmark_add_outlined,
                            label: 'حفظ علامة',
                            onTap: _saveBookmark,
                          ),
                          _buildBottomAction(
                            icon: Icons.bookmark,
                            label: 'العلامة ($_bookmarkedPage)',
                            onTap: () => _goToPage(_bookmarkedPage, isSpreadMode: isSpreadMode),
                          ),
                          if (isLandscape)
                            _buildBottomAction(
                              icon: _isTwoPageBookMode ? Icons.auto_stories : Icons.crop_portrait,
                              label: _isTwoPageBookMode ? 'صفحة واحدة' : 'صفحتان',
                              onTap: () {
                                setState(() {
                                  _isTwoPageBookMode = !_isTwoPageBookMode;
                                });
                              },
                            ),
                          _buildBottomAction(
                            icon: _isNightMode ? Icons.wb_sunny : Icons.nightlight_round,
                            label: _isNightMode ? 'نهاري' : 'إضاءة',
                            onTap: _toggleNightMode,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 19),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
