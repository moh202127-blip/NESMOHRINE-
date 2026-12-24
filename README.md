# القرآن الكريم – رواية ورش (Flutter starter)

هذه نسخة أولية لمشروع أندرويد تتضمن:
- واجهة عربية RTL
- قائمة 114 سورة
- تشغيل/إيقاف مؤقت/إيقاف للتلاوة عبر الإنترنت
- حفظ آخر سورة تم تشغيلها
- إعداد Flutter أساسي قابل للتطوير

## بناء APK
1. ثبّت Flutter وAndroid Studio وAndroid SDK.
2. فك ضغط المشروع وافتح مجلد `quran_warsh_flutter`.
3. نفّذ:
   ```bash
   flutter pub get
   flutter run
   ```
4. لإنتاج APK:
   ```bash
   flutter build apk --release
   ```
   الملف الناتج عادة في `build/app/outputs/flutter-apk/app-release.apk`.
5. للنشر على Google Play:
   ```bash
   flutter build appbundle --release
   ```
   ثم ارفع ملف `build/app/outputs/bundle/release/app-release.aab` إلى Play Console.

## تنبيه قبل النشر
- رابط الصوت المستخدم في النموذج يحتاج تحققًا عمليًا من توافره وثباته وحقوق إعادة استخدامه داخل التطبيق.
- لم يُضمّن نص المصحف أو صور صفحات ورش في هذا المشروع؛ يجب إضافة مصدر معتمد ومرخّص، ثم تدقيق العرض والفهرسة.
- لا تعتبر هذه النسخة إصدارًا نهائيًا موثقًا للمصحف أو جاهزًا للنشر العام قبل التحقق من النص والصوت والخصوصية واختبار الأجهزة.
