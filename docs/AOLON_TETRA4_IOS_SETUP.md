# Hướng dẫn Chuẩn bị & Kiểm tra Đồng hồ Aolon Tetra 4 trên iPhone (iOS)

Tài liệu này giúp Chủ đầu tư (User) thiết lập nhanh trên iPhone để sẵn sàng kiểm thử **Luồng A (Direct BLE)** và **Luồng B (Apple HealthKit)** cho ứng dụng **RunCare**.

## Bước 1: Kiểm tra Đồng bộ Apple Health (Luồng B – Đảm bảo 100%)
1. Mở ứng dụng đi kèm đồng hồ trên iPhone (**Aolon** hoặc **GloryFitPro** tùy lô máy) và đảm bảo đồng hồ **Aolon Tetra 4** đang ở trạng thái **Đã kết nối (Connected)**.
2. Mở ứng dụng **Sức khỏe (Apple Health)** mặc định của iPhone.
3. Chạm vào **Ảnh đại diện (góc trên bên phải)** -> Chọn **Ứng dụng (Apps)** -> Tìm **Aolon** (hoặc **GloryFitPro**).
4. Bật quyền cho phép ghi dữ liệu (**Bật tất cả / Turn On All**), đặc biệt là:
   - **Nhịp tim (Heart Rate)**
   - **Bài tập (Workouts)**
   - **Quãng đường đi bộ + chạy (Walking + Running Distance)**
   - **Số bước (Steps)**
5. Đeo đồng hồ đo thử nhịp tim 1 lần -> Quay lại ứng dụng **Apple Health** -> Mục **Tim (Heart)** -> **Nhịp tim (Heart Rate)** -> Kiểm tra xem có dữ liệu mới nhất từ Aolon hay không.

## Bước 2: Kiểm tra Nhịp tim Bluetooth trực tiếp (Luồng A – Real-time BLE `0x180D`)
Để RunCare đọc nhịp tim **trực tiếp từng giây** khi đang chạy:
- Trong ứng dụng RunCare (`lib/features/wearables/aolon_tetra4_service.dart`), chúng tôi đã tích hợp sẵn bộ quét Bluetooth GATT chuẩn `0x180D` (Heart Rate Service) và `0x2A37` (Heart Rate Measurement).
- Ngoài ra, nếu muốn kiểm tra ngay hôm nay trên iPhone (trước khi cài bản Build iOS), bạn có thể tải app miễn phí **nRF Connect for Mobile** trên App Store -> Quét tìm **Aolon Tetra 4** -> Nhấn **Connect** -> Kiểm tra xem danh sách Services có mục **Heart Rate (`0x180D`)** hay không và báo lại kết quả cho AI Director.

## Bước 3: Cài đặt RunCare lên iPhone từ máy Windows (Chi phí \$0)
Vì máy phát triển hiện tại chạy Windows, quy trình đóng gói bản cài đặt cho iPhone không cần máy Mac:
- **Giai đoạn Test (Sprint 2 – 4):** Đóng gói tự động trên **GitHub Actions (macOS Runner miễn phí)** hoặc **Codemagic Free Tier** để xuất file `.ipa` cài thử lên iPhone (qua AltStore/Sideloadly miễn phí hoặc TestFlight nếu có tài khoản Apple Developer).
