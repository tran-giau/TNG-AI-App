# TNG AI — Bản Flutter (Dart) GPU 1:1 theo V257

Ứng dụng Android thuần Flutter (GPU Impeller) mô phỏng đồng bộ 1:1 giao diện và tính năng của **TNG AI V257**:
- Nền không gian 5 lớp (`TngAmbientStage`) chuyển sắc mượt theo từng màn hình (Trang chủ, Chat, Tìm kiếm, Thư viện, Sổ ghi chú) ở cả chế độ Sáng và Tối.
- Thanh tiêu đề nổi chuẩn V257: nút tròn `≡` + viên thuốc `TNG AI 1.0` bên trái; cụm viên thuốc hợp nhất **Chuông thông báo + vạch ngăn + Avatar** bên phải.
- Toàn bộ menu 3 chấm (Lịch sử trò chuyện, Sổ ghi chú, Tin nhắn AI, Hành động đã lên lịch) và các menu thả (`+`, `Công cụ`, `Model`, `Cài đặt`) đều dùng kính mờ trong suốt GPU chuẩn PC, neo đúng vị trí chạm và bung thu bằng lò xo vật lý.
- Đầy đủ tính năng: 4 chế độ AI, TNG AI Live quả cầu Siri 3D, Sổ ghi chú có thanh định dạng, Thư viện ảnh, Hòm thư, Thông báo, Hành động đã lên lịch, Quản lý tài khoản ID 6 số, Thời tiết – Lịch – Đồng hồ.

## Cách build `TNG AI.apk` tự động bằng GitHub Actions
1. Giải nén và đẩy toàn bộ nội dung gói này lên một kho GitHub mới (hoặc kho Flutter sẵn có).
2. Vào tab **Actions** → chọn workflow **Build TNG AI Android APK (Flutter V257)** chờ hiện tích xanh (~3 phút).
3. Tải mục **Artifacts → `TNG AI`** về giải nén lấy tệp **`TNG AI.apk`** để cài trực tiếp lên điện thoại Android.
