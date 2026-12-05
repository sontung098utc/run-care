# RunCare — Bilingual User Guide & Field Test Playbook (VI / EN)
**Document ID:** T29 | **Version:** v1.0.0-MVP | **Target Platform:** iOS (iPhone) & Aolon Tetra 4

---

## 1. Cài đặt RunCare lên iPhone miễn phí (Không cần Mac) / Free iPhone Installation (No Mac Required)

Ứng dụng RunCare được đóng gói tự động trên GitHub Actions thành file **`RunCare-iOS-Unsigned.ipa`**. Bạn có thể cài trực tiếp lên iPhone từ máy tính Windows với chi phí **$0** bằng **Sideloadly** (khuyên dùng — nhanh nhất) hoặc **AltStore**.

*RunCare is automatically built via GitHub Actions as **`RunCare-iOS-Unsigned.ipa`**. You can sideload it onto your iPhone from a Windows PC for **$0** using **Sideloadly** (recommended) or **AltStore**.*

### Bước 1: Tải file `.ipa` từ GitHub Actions / Step 1: Download the `.ipa` Artifact
1. Truy cập / Open: **[https://github.com/sontung098utc/run-care/actions](https://github.com/sontung098utc/run-care/actions)**
2. Chọn lần chạy mới nhất có dấu tích xanh (**RunCare iOS & Quality CI**).
   *Select the latest green workflow run (**RunCare iOS & Quality CI**).*
3. Cuộn xuống mục **Artifacts** -> tải gói **`RunCare-iOS-Unsigned-IPA`**.
   *Scroll to **Artifacts** -> download **`RunCare-iOS-Unsigned-IPA`**.*
4. Giải nén file `.zip` để lấy file **`RunCare-iOS-Unsigned.ipa`**.
   *Extract the `.zip` archive to obtain **`RunCare-iOS-Unsigned.ipa`**.*

### Bước 2: Cài đặt bằng Sideloadly (Windows — 3 phút) / Step 2: Install via Sideloadly (Recommended)
1. Trên Windows, cài đặt **iTunes** (bản trực tiếp từ Apple, không phải Microsoft Store) và **Sideloadly** ([sideloadly.io](https://sideloadly.io)).
   *Install Apple's standalone **iTunes** and **Sideloadly** on Windows.*
2. Cắm iPhone vào máy tính bằng cáp USB -> Chọn **Tin cậy máy tính này (Trust This Computer)** trên iPhone.
3. Mở **Sideloadly**:
   - **iDevice:** Xác nhận đã hiện tên iPhone của bạn.
   - **IPA:** Kéo thả file `RunCare-iOS-Unsigned.ipa` vào biểu tượng IPA.
   - **Apple ID:** Nhập Apple ID miễn phí của bạn (chỉ dùng để Apple ký chứng chỉ cài đặt cá nhân).
4. Nhấn **Start** -> Nhập mật khẩu Apple ID và mã xác thực 2 lớp (2FA) nếu được hỏi -> Chờ báo **Done**.

> **Lựa chọn thay thế — AltStore (Tự động gia hạn qua Wi-Fi):**
> Cài **AltServer** trên Windows -> Cài **AltStore** lên iPhone -> Mở file `RunCare-iOS-Unsigned.ipa` bằng AltStore trên iPhone. AltStore hỗ trợ tự gia hạn ứng dụng mỗi 7 ngày khi cùng Wi-Fi với máy tính.
> *Alternative — **AltStore**: Install AltServer on Windows -> Install AltStore on iPhone -> Sideload `RunCare-iOS-Unsigned.ipa` for automatic 7-day Wi-Fi refresh.*

### Bước 3: Tin cậy ứng dụng & Bật Chế độ nhà phát triển / Step 3: Trust App & Enable Developer Mode (iOS 16+)
1. Trên iPhone, vào **Cài đặt (Settings) -> Cài đặt chung (General) -> Quản lý VPN & Thiết bị (VPN & Device Management)** -> Chọn Apple ID của bạn -> Nhấn **Tin cậy (Trust)**.
2. Vào **Cài đặt (Settings) -> Quyền riêng tư & Bảo mật (Privacy & Security) -> Chế độ nhà phát triển (Developer Mode)** -> Bật **ON** và khởi động lại iPhone (chỉ cần làm 1 lần).
3. Mở **RunCare** và cấp quyền: **Bluetooth**, **Vị trí (Always / While Using)**, và **Apple Health** (Nhịp tim, Bài tập, Quãng đường, Số bước).

> **Lưu ý về chứng chỉ miễn phí (Free Apple ID):** Ứng dụng ký bằng Apple ID miễn phí có hiệu lực **7 ngày**. Sau 7 ngày, chỉ cần mở lại Sideloadly (hoặc AltStore) để ký lại — **dữ liệu lịch sử chạy trên iPhone vẫn được giữ nguyên**.

---

## 2. Hướng dẫn sử dụng 5 Màn hình chính / Guide to the 5 Core Screens

**Khởi động lần đầu (First Launch):** Hoàn tất màn hình Onboarding (Nhập cân nặng, chiều cao, tuổi, nhịp tim nghỉ `RHR`) và xác nhận **Miễn trừ trách nhiệm y tế (Medical Disclaimer)**.
Trên thanh tiêu đề (AppBar), bạn có thể chuyển tức thì giữa **Giao diện Sáng / Tối** (☀️/🌙) và ngôn ngữ **Tiếng Việt / English** (`VI -> EN`).

### Màn hình 1: Tổng quan & Coach 80/20 (`Home / Coach`)
- **Trạng thái đồng hồ (Watch Pill):** Chạm vào thanh trạng thái ở đầu màn hình để mở nhanh bảng kết nối **Aolon Tetra 4** và xem nhịp tim trực tiếp (`bpm`).
- **Phân tích 80/20 Polarized:** Hiển thị tỷ lệ thời gian chạy **Easy (Zone 1–2)** so với **Hard (Zone 3–5)** trong 7 ngày gần nhất. Cảnh báo *Grey Zone Trap* nếu bạn chạy quá sức (>30% ở Zone 3–5).
- **Chỉ số tải tập luyện ACWR:** Đánh giá tỷ lệ tải cấp tính/mạn tính (`0.8 – 1.3`: Vùng tối ưu; `> 1.5`: Nguy cơ chấn thương cao — hệ thống tự khóa bài nặng và đề xuất nghỉ/hồi phục).
- **Gợi ý bài tập hôm nay:** Chạm **Bắt đầu ngay (Start Recommended Run)** để chuyển thẳng sang màn hình Chạy bộ.

### Màn hình 2: Chạy bộ GPS / Mô phỏng (`Run Tracker`)
- **Chế độ chạy (GPS thực tế / Mô phỏng):** Chuyển giữa chạy ngoài trời bằng GPS thực (tích hợp **Kalman Filter** lọc nhiễu vị trí và **Auto-Pause** khi dừng đèn đỏ) hoặc chế độ **Mô phỏng (Simulation)** để kiểm tra trong nhà.
- **Privacy Zone (Vùng riêng tư):** Bật Privacy Zone để tự động ẩn/che tọa độ xuất phát và kết thúc trong bán kính bảo vệ quanh nhà riêng/cơ quan trước khi hiển thị bản đồ.
- **Audio TTS (Nhắc giọng nói song ngữ):** Phát giọng đọc tự động (Tiếng Việt / Tiếng Anh) mỗi 1 km (pace, thời gian, nhịp tim), cảnh báo khi vượt vùng nhịp tim mục tiêu (Zone Alert), và nhắc kỹ thuật chạy định kỳ.
- **Lưu Offline-First:** Mọi buổi chạy được lưu cục bộ ngay lập tức dù không có Internet, đồng thời tự động cập nhật **Cardiac Drift**, **ACWR** và **số km giày chạy**.

### Màn hình 3: Học viện Kỹ thuật (`Academy`)
- Thư viện 5 nền tảng kỹ thuật chạy bộ chuẩn **World Athletics**:
  1. **Cadence (Guồng chân):** Mục tiêu 170–180 spm, tránh tiếp đất quá xa trọng tâm (*overstriding*).
  2. **Foot Strike (Tiếp đất):** Tiếp đất nhẹ dưới hông (midfoot tự nhiên).
  3. **Posture & Lean (Tư thế):** Giữ thẳng trục đầu–vai–hông, đổ người nhẹ từ cổ chân.
  4. **Arm Swing (Đánh tay):** Khuỷu tay gập ~90°, thả lỏng vai.
  5. **Breathing (Nhịp thở):** Thở bụng nhịp 3:2 (chạy nhẹ) và 2:2 (chạy nhanh).
- Mỗi bài học đều hỗ trợ song ngữ EN–VI và tích hợp nghe mẫu Audio Cue.

### Màn hình 4: Trung tâm Chấn thương & Red Flags (`Injury Center`)
- **Bản đồ cơ thể tương tác (Interactive Body Map):** Chạm trực tiếp vào vùng đang đau (trước gối, ngoài gối, ống đồng, gân gót Achilles, lòng bàn chân) để tra cứu 5 chấn thương phổ biến nhất: *Runner's Knee (PFPS), Shin Splints (MTSS), Achilles Tendinopathy, Plantar Fasciitis, IT Band Syndrome*.
- **Phác đồ sơ cứu chuẩn PEACE & LOVE (BJSM 2020):** Hướng dẫn xử lý theo mức độ đau (VAS 1–10) và lộ trình quay lại chạy an toàn (*Return-to-Run*) trích dẫn từ **ACSM / BJSM / JOSPT**.
- **Sàng lọc Cảnh báo đỏ (Red Flags Triage):** Nếu bạn đánh dấu các dấu hiệu nguy hiểm (*đau nhói khu trú trên xương, đau tăng về đêm, sưng bầm lớn, không chịu được lực, tê lan xuống chân*), màn hình cảnh báo đỏ toàn phần sẽ xuất hiện yêu cầu **dừng chạy ngay và đi khám bác sĩ chuyên khoa**.

### Màn hình 5: Hồ sơ, Giày chạy & Aolon Tetra 4 (`Profile`)
- **Chỉ số sinh học cá nhân:** Tự động tính **BMI**, **BMR (Mifflin-St Jeor)**, **$\text{HR}_{\max}$ (Tanaka)** và **5 Vùng Nhịp Tim (Karvonen)** theo cân nặng, tuổi và nhịp tim nghỉ.
- **Quản lý Giày chạy (Gear Mileage):** Theo dõi tổng km của đôi giày hiện tại và cảnh báo thay giày khi chạm ngưỡng khuyến nghị (500–800 km).
- **Cài đặt đồng hồ Aolon Tetra 4 (Dual-Path):**
  - **Luồng A (Direct BLE `0x180D` / `0x2A37`):** Quét và kết nối Bluetooth trực tiếp từ RunCare tới đồng hồ để đọc nhịp tim từng giây.
  - **Luồng B (Apple HealthKit Bridge):** Đồng bộ qua app hãng (**Aolon / GloryFitPro**) -> **Apple Health** -> **RunCare** (tham khảo chi tiết tại `docs/AOLON_TETRA4_IOS_SETUP.md`).

---

## 3. Checklist 3 Buổi Field Test Ngoài Trời với Aolon Tetra 4 / Outdoor Field Test Playbook

Chủ đầu tư thực hiện 3 buổi chạy thực tế ngoài trời dưới đây để nghiệm thu hoàn chỉnh độ ổn định của GPS, BLE, Apple HealthKit và Coaching Engine trước khi bước sang Giai đoạn 2.

*Execute these 3 outdoor sessions with your iPhone + Aolon Tetra 4 to validate GPS, Dual-Path HR, Offline-First reliability, and Coaching accuracy.*

| Mã Test / ID | Kịch bản chạy / Scenario | Mục tiêu kiểm chứng / Verification Scope | Tiêu chí Đạt (Pass Criteria) | Kết quả |
| :--- | :--- | :--- | :--- | :---: |
| **`TC-W05`** | **Buổi 1: Easy Run 3 km** (ngoài trời, trời quang, có mạng 4G) | **Luồng A — Direct BLE (`0x180D`) + GPS Kalman + Audio TTS** | - Kết nối Aolon Tetra 4 qua BLE trong < 15 giây; HR hiển thị realtime từng giây.<br>- Đường chạy GPS mượt (không bị răng cưa/nhảy điểm bất thường); Auto-Pause hoạt động khi dừng > 5s.<br>- Audio TTS đọc rõ thông số tại mốc 1 km, 2 km, 3 km (cả VI và EN). | `[ ] Pass` <br> `[ ] Fail` |
| **`TC-W06`** | **Buổi 2: Steady-State Run 5 km** ($\ge 30$ phút, pace đều) | **Luồng B — Apple HealthKit Sync + Privacy Zone + Cardiac Drift** | - Bật **Privacy Zone**: Bản đồ sau khi lưu che kín điểm đầu/cuối quanh nhà.<br>- Đồng bộ dữ liệu từ app Aolon/GloryFitPro -> Apple Health -> RunCare đọc đủ HR & Workout không trùng lặp.<br>- Màn hình Home cập nhật đúng tỷ lệ **80/20** và đánh giá **Cardiac Drift** sau buổi chạy $\ge 30$ phút. | `[ ] Pass` <br> `[ ] Fail` |
| **`TC-W07`** | **Buổi 3: Offline & Signal Recovery Run 3–5 km** (bật Chế độ Máy bay + bật lại Bluetooth) | **Offline-First Persistence + BLE Auto-Reconnect + ACWR & Gear** | - Chạy hoàn toàn không có 4G/Wi-Fi: lưu phiên chạy thành công 100%, không mất dữ liệu khi tắt/mở lại app.<br>- Thử đi ra xa hoặc tắt/bật Bluetooth giữa buổi: app không crash và tự kết nối lại (hoặc fallback mượt mà).<br>- Số km giày chạy tăng đúng quãng đường thực tế; chỉ số **ACWR** cập nhật tức thì; pin iPhone tiêu hao < 15%/giờ. | `[ ] Pass` <br> `[ ] Fail` |

### Ghi nhận sự cố thực địa (Field Notes Template)
- **Ngày test / Date:** `____/____/2026` | **iOS Version:** `________` | **Aolon Firmware:** `________`
- **Luồng HR hoạt động ổn định nhất:** `[ ] Direct BLE (0x180D)` | `[ ] Apple HealthKit Bridge`
- **Ghi chú / Đề xuất cải thiện:** _______________________________________________________
