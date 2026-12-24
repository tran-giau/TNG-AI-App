# TNG AI 1.0 — Flutter (Dart) Native GPU Edition

Phiên bản viết lại **TNG AI 1.0** bằng **Flutter (Dart)** thuần GPU (Impeller Engine 60–120fps), không dùng WebView, không còn hiện tượng giật lag hay chớp kính mờ trên điện thoại.

## Cách lấy file `.apk` trong 3 phút (KHÔNG cần cài Android Studio)

1. Tạo một kho lưu trữ (Repository) mới trên GitHub (ví dụ `TNG-AI-Flutter`).
2. Giải nén toàn bộ file trong `TNGAI_Flutter_Android.zip` và đẩy lên kho đó (nhớ giữ thư mục `.github/workflows/build-apk.yml`).
3. Vào tab **Actions** trên GitHub → chọn workflow **Build TNG AI 1.0 Android APK** → chờ 3–4 phút build xong → kéo xuống mục **Artifacts** để tải **`TNG-AI-1.0-APK`** (chứa file `TNG-AI-1.0-release.apk`) về điện thoại cài trực tiếp.

## Tự build trên máy tính (nếu có Flutter SDK)

```bash
flutter create --org com.tngai --project-name tng_ai --platforms android .
cp -f android_override/AndroidManifest.xml android/app/src/main/AndroidManifest.xml
cp -rf android_override/res/* android/app/src/main/res/
flutter pub get
flutter build apk --release
```
