name: Build APK
on: [push, workflow_dispatch]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          channel: 'stable'
      - name: Setup Project, Permissions, Name & New Green Cover Icon
        run: |
          sudo apt-get update && sudo apt-get install -y python3-pil
          flutter create --org com.warsh.quran temp_app
          cp -r temp_app/android temp_app/ios temp_app/test .
          rm -rf temp_app
          mkdir -p lib assets
          [ -f main.dart ] && mv main.dart lib/main.dart

          # تغيير اسم التطبيق وإضافة إذن الإنترنت
          sed -i 's/android:label="quran_app"/android:label="القرآن الكريم - ورش"/g' android/app/src/main/AndroidManifest.xml
          sed -i 's/<application/<uses-permission android:name="android.permission.INTERNET"\/>\n    <application/' android/app/src/main/AndroidManifest.xml

          # حذف الأيقونات التكيفية الافتراضية لفرض الأيقونة الجديدة
          rm -rf android/app/src/main/res/mipmap-anydpi-v26

          # اقتطاع المصحف المفتوح من وسط الغلاف الجديد كأيقونة دائرية
          python3 - << 'EOF'
          import os, glob
          from PIL import Image, ImageDraw

          sizes = {'mipmap-mdpi': 48, 'mipmap-hdpi': 72, 'mipmap-xhdpi': 96, 'mipmap-xxhdpi': 144, 'mipmap-xxxhdpi': 192}
          
          images = []
          for ext in ('*.png', '*.jpg', '*.jpeg', '*.webp', '*.PNG', '*.JPG', '*.JPEG'):
              images.extend(glob.glob(ext))

          if images:
              print("Found cover image:", images[0])
              base = Image.open(images[0]).convert('RGBA')
              base.save('assets/cover.png')
              w, h = base.size
              # قص منطقة المصحف المفتوح والهالة الذهبية في المنتصف
              crop_size = int(w * 0.54)
              left = (w - crop_size) // 2
              top = int(h * 0.42) - (crop_size // 2)
              cropped = base.crop((left, top, left + crop_size, top + crop_size))

              for folder, size in sizes.items():
                  os.makedirs(f'android/app/src/main/res/{folder}', exist_ok=True)
                  resized = cropped.resize((size, size), Image.Resampling.LANCZOS)
                  mask = Image.new('L', (size, size), 0)
                  draw = ImageDraw.Draw(mask)
                  draw.ellipse((0, 0, size, size), fill=255)
                  icon = Image.new('RGBA', (size, size), (0, 0, 0, 0))
                  icon.paste(resized, (0, 0), mask)
                  icon.save(f'android/app/src/main/res/{folder}/ic_launcher.png')
                  icon.save(f'android/app/src/main/res/{folder}/ic_launcher_round.png')
          EOF

          flutter pub get
          flutter build apk --release
      - uses: actions/upload-artifact@v4
        with:
          name: quran-warsh-apk
          path: build/app/outputs/flutter-apk/app-release.apk
 
    

 
 
                      
