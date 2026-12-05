# Product Requirements Document (PRD) — RunCare MVP (30-Day)

- **Document ID**: T01
- **Product**: RunCare — Bilingual (EN-VI) Running & Health Companion
- **Target Platform**: iOS-first (iPhone + Aolon Tetra 4 Smartwatch), Flutter Cross-Platform
- **Architecture**: Offline-First (SQLite/Drift) + Supabase Free Tier
- **Status**: Draft for Milestone 1 Approval

---

## 1. Tổng Quan Sản Phẩm / Product Overview

RunCare là ứng dụng di động theo dõi chạy bộ, phân tích nhịp tim và phòng ngừa chấn thương song ngữ Anh–Việt (EN-VI), được thiết kế tối ưu cho người dùng iPhone kết hợp đồng hồ thông minh phổ thông **Aolon Tetra 4**. Khác với các app chạy bộ chỉ ghi nhận quãng đường, RunCare tích hợp **Coaching Engine** theo khoa học thể thao (80/20, ACWR, Cardiac Drift), **Học viện kỹ thuật chạy** kèm hướng dẫn giọng nói (TTS) và **Bản đồ chấn thương tương tác** chuẩn y khoa quốc tế.

### Mục tiêu MVP 30 ngày / 30-Day MVP Goals
1. Vận hành ổn định **Offline-First** khi chạy ngoài trời không có mạng, tự động đồng bộ lên Supabase khi có kết nối.
2. Thu thập dữ liệu nhịp tim tin cậy từ **Aolon Tetra 4** qua cơ chế **Dual-Path** (Direct BLE `0x180D` + Apple HealthKit bridge).
3. Cung cấp trải nghiệm cá nhân hóa nhịp tim (Tanaka + Karvonen), gợi ý bài tập an toàn và cảnh báo chấn thương chuẩn bằng cả **Tiếng Việt** và **Tiếng Anh**.

---

## 2. Chân Dung Người Dùng / Target Personas

| Persona | Mô tả / Profile | Thiết bị / Devices | Nỗi đau chính / Pain Points | Nhu cầu với RunCare / Core Needs |
| :--- | :--- | :--- | :--- | :--- |
| **P1: Minh (Beginner Runner, 27 tuổi)** | Nhân viên văn phòng mới chạy 3–5 km/buổi, 3 buổi/tuần để giảm cân & tăng sức khỏe. | iPhone + Aolon Tetra 4 | Chạy quá sức (Zone 4–5 liên tục), hay đau ống đồng/đầu gối, app nước ngoài khó hiểu thuật ngữ. | Biết rõ 5 vùng nhịp tim cá nhân, hướng dẫn kỹ thuật bằng giọng nói tiếng Việt, cảnh báo chấn thương sớm. |
| **P2: Lan (Amateur 10K–21K, 34 tuổi)** | Runner phong trào tập cho giải Half Marathon, theo dõi pace & tải tập luyện. | iPhone + Aolon Tetra 4 (sync Apple Health) | Dễ bị quá tải (overtraining) trước giải, không biết phân bổ 80/20, cần theo dõi độ mòn giày. | Theo dõi ACWR, phát hiện Cardiac Drift, quản lý km giày chạy, bảo vệ vị trí nhà riêng (Privacy Zone). |

---

## 3. Phạm Vi MVP & Yêu Cầu Song Ngữ / MVP Scope (M1–M6) & Bilingual (EN-VI)

### 3.1 Phạm vi 6 phân hệ / MVP Modules
- **M1 — Health Profile & HR Zones**: Hồ sơ sức khỏe, tính toán BMI, BMR, $\text{HR}_{\max}$ và 5 vùng nhịp tim.
- **M2 — GPS Run Tracker & Aolon Tetra 4 Dual-Path**: Ghi nhận chạy bộ GPS mượt (Kalman Filter) + nhịp tim thời gian thực qua BLE hoặc đồng bộ qua Apple HealthKit.
- **M3 — Coaching Engine**: Phân tích 80/20, ACWR, Cardiac Drift và đề xuất bài tập ngày tiếp theo.
- **M4 — Running Technique Academy + TTS Audio Cues**: Thư viện kỹ thuật chạy bộ & nhắc nhở giọng nói thời gian thực.
- **M5 — Running Injury Center & Interactive Body Map**: 5 chấn thương phổ biến, bản đồ cơ thể tương tác, Red Flags và trích dẫn y khoa quốc tế.
- **M6 — Safety, Gear & Privacy**: Theo dõi số km giày chạy, vùng riêng tư (Privacy Zone), miễn trừ trách nhiệm y tế (Medical Disclaimer).

### 3.2 Yêu cầu Song ngữ EN-VI / Bilingual Requirements
- **UI Localization**: Hỗ trợ đầy đủ `vi` (mặc định tại VN) và `en` thông qua Flutter `intl` (`.arb`). Người dùng chuyển đổi ngôn ngữ tức thì trong Settings mà không cần khởi động lại app.
- **Content Localization**: Toàn bộ bài học (M4), hướng dẫn chấn thương & Red Flags (M5), và khuyến nghị Coaching (M3) lưu trữ song ngữ (`_en`, `_vi`) trong SQLite & Supabase.
- **Audio TTS**: Hỗ trợ đọc cue theo ngôn ngữ đang chọn (`vi-VN` / `en-US`) qua `flutter_tts`.
- **Units & Formatting**: Chuẩn metric (`km`, `min/km`, `kg`, `cm`, `bpm`), giữ nguyên thuật ngữ chuyên môn quen thuộc khi cần (ví dụ: *Pace*, *Cadence*, *Zone 2*, *ACWR*).

---

## 4. Đặc Tả Chức Năng Chi Tiết / Functional Specifications

### M1: Hồ Sơ Sức Khỏe & Vùng Nhịp Tim / Health Profile & HR Zones
- **Đầu vào (Inputs)**: Cân nặng (`kg`), Chiều cao (`cm`), Tuổi (`years`), Giới tính (`male` / `female` / `other`), Nhịp tim nghỉ (`resting_hr`, mặc định 60 bpm nếu chưa đo hoặc lấy từ Apple HealthKit).
- **Công thức chuẩn (Formulas)**:
  - **BMI**:
    $$\text{BMI} = \frac{\text{weight (kg)}}{(\text{height (m)})^2}$$
    Phân loại theo chuẩn WHO & khuyến nghị châu Á (Underweight < 18.5, Normal 18.5–22.9/24.9, Overweight, Obese).
  - **BMR (Mifflin-St Jeor)**:
    - Nam: $\text{BMR} = 10 \times \text{weight} + 6.25 \times \text{height} - 5 \times \text{age} + 5$
    - Nữ: $\text{BMR} = 10 \times \text{weight} + 6.25 \times \text{height} - 5 \times \text{age} - 161$
  - **Nhịp tim tối đa ($\text{HR}_{\max}$ — Tanaka 2001)**:
    $$\text{HR}_{\max} = 208 - 0.7 \times \text{age}$$
  - **5 Vùng Nhịp Tim (Karvonen Formula)**:
    Với $\text{HRR} = \text{HR}_{\max} - \text{HR}_{\text{rest}}$ và $\text{Target HR} = \text{HR}_{\text{rest}} + \text{HRR} \times \%I$:
    - **Zone 1 (Recovery)**: 50% – 60% HRR
    - **Zone 2 (Aerobic / Easy)**: 60% – 70% HRR
    - **Zone 3 (Tempo / Aerobic Power)**: 70% – 80% HRR
    - **Zone 4 (Lactate Threshold)**: 80% – 90% HRR
    - **Zone 5 (VO2 Max / Anaerobic)**: 90% – 100% HRR
- **Hành vi**: Tự động tính lại toàn bộ chỉ số ngay khi người dùng cập nhật cân nặng, tuổi hoặc $\text{HR}_{\text{rest}}$.

### M2: Theo Dõi Chạy Bộ GPS & Aolon Tetra 4 Dual-Path / GPS & Wearable Tracking
- **Dual-Path Heart Rate Acquisition**:
  - **Path A (Direct BLE — Ưu tiên realtime)**: Kết nối trực tiếp Aolon Tetra 4 qua Bluetooth Low Energy (`flutter_blue_plus`), chuẩn GATT Heart Rate Service (`0x180D`), subscribe Characteristic `0x2A37` (Heart Rate Measurement). Hỗ trợ tự động kết nối lại (auto-reconnect) nếu mất tín hiệu giữa buổi chạy.
  - **Path B (Apple HealthKit Bridge — Fallback & Sync)**: Trường hợp Aolon Tetra 4 không mở trực tiếp `0x180D` hoặc người dùng đã kết nối đồng hồ qua app hãng (DaFit/GloryFit) đồng bộ vào Apple Health, RunCare đọc dữ liệu `HEART_RATE`, `RESTING_HEART_RATE` và `WORKOUT` từ Apple HealthKit (`health` package) để ghép (reconcile) với phiên chạy GPS.
- **GPS Tracking**:
  - Chạy nền trên iOS (`Background Location`), hiển thị bản đồ lộ trình trực tiếp, khoảng cách (`km`), pace tức thời & trung bình (`min/km`), thời gian, cadence ước lượng, lượng calo tiêu thụ, split từng 1 km.
  - Bộ lọc nhiễu GPS: **Kalman Filter** kết hợp loại bỏ điểm có `accuracy > 25m` và vận tốc bất thường (`> 12 m/s`).
  - Hỗ trợ **Auto-Pause** khi dừng đèn đỏ (< 0.5 m/s trong 5 giây) và lưu phiên cục bộ ngay lập tức (Offline-First).

### M3: Động Cơ Huấn Luyện / Coaching Engine
- **80/20 Polarized Training Analyzer**:
  - Tổng hợp tỷ lệ thời gian chạy trong **Zone 1–2 (Easy)** so với **Zone 3–5 (Moderate/Hard)** theo tuần (7 ngày trượt).
  - Cảnh báo "Grey Zone Trap" nếu tỷ lệ chạy Zone 3–5 vượt > 30% tổng thời lượng.
- **ACWR (Acute:Chronic Workload Ratio)**:
  - Tính tải buổi chạy bằng **TRIMP / Session-RPE × Duration** hoặc **Distance-weighted HR Load**.
  - $\text{ACWR} = \frac{\text{Acute Load (7-day rolling)}}{\text{Chronic Load (28-day rolling weekly avg)}}$
  - Ngưỡng đánh giá: `< 0.8` (Undertraining), `0.8 – 1.3` (Optimal / Sweet Spot), `1.31 – 1.5` (Caution), `> 1.5` (High Injury Risk — khóa gợi ý bài nặng, đề xuất Recovery/Rest).
- **Cardiac Drift Detection**:
  - Áp dụng cho bài chạy đều (Steady-state $\ge 30$ phút): so sánh tỷ lệ $\text{Pace}/\text{HR}$ (hoặc HR trung bình ở cùng pace) giữa nửa đầu và nửa sau buổi chạy.
  - Nếu độ trôi nhịp tim (decoupling) `> 5%`: gắn cờ *Cardiac Drift Detected* và gợi ý cải thiện nền tảng Aerobic (Zone 2) + bù nước/điện giải.
- **Workout Suggestions**:
  - Đề xuất bài tập hàng ngày (Easy Run, Recovery Walk/Jog, Tempo, Intervals, Rest Day) kèm mục tiêu thời lượng và vùng nhịp tim mục tiêu.

### M4: Học Viện Kỹ Thuật Chạy & TTS Audio Cues / Running Technique Academy
- **Nội dung cốt lõi (5 chủ đề chuẩn)**:
  1. **Cadence (Guồng chân)**: Mục tiêu 170–180 spm, giảm overstriding.
  2. **Foot Strike (Tiếp đất)**: Tiếp đất dưới trọng tâm cơ thể (midfoot/forefoot tự nhiên).
  3. **Posture & Lean (Tư thế & Độ nghiêng)**: Thẳng trục đầu–vai–hông, nghiêng nhẹ từ mắt cá chân.
  4. **Arm Swing (Đánh tay)**: Gập khuỷu ~90°, đánh dọc trục, thả lỏng vai.
  5. **Breathing (Nhịp thở)**: Thở bụng (diaphragmatic breathing), nhịp 3:2 (easy) / 2:2 (tempo).
- **TTS Audio Cues (Trong khi chạy)**:
  - Cấu hình bật/tắt theo từng loại: *Mỗi 1 km* (pace, tổng thời gian, HR hiện tại), *Cảnh báo vượt Zone mục tiêu* (ví dụ: "Nhịp tim đang ở Zone 4, hãy giảm tốc độ về Zone 2"), *Nhắc kỹ thuật định kỳ* mỗi 10 phút (thả lỏng vai, tăng guồng chân).

### M5: Trung Tâm Chấn Thương & Bản Đồ Cơ Thể / Injury Center & Body Map
- **5 Chấn thương chạy bộ trọng tâm**:
  1. **Runner's Knee (PFPS)** — Đau khớp chè-đùi (trước gối).
  2. **Shin Splints (MTSS)** — Đau nẹp ống đồng (mặt trong xương chày).
  3. **Achilles Tendinopathy** — Viêm/thoái hóa gân gót Achilles.
  4. **Plantar Fasciitis** — Viêm cân gan chân (đau gót chân buổi sáng).
  5. **IT Band Syndrome (ITBS)** — Hội chứng dải chậu chày (đau mặt ngoài gối).
- **Interactive Body Map**:
  - Hình minh họa cơ thể phần thân dưới (mặt trước & mặt sau) có vùng chạm (hotspots): Đầu gối trước, Đầu gối ngoài, Ống đồng, Gân Achilles, Gót/Lòng bàn chân.
  - Chạm vùng đau → Danh sách triệu chứng nhận diện → Đánh giá mức độ đau (VAS 1–10) → Hướng dẫn sơ cứu chuẩn **PEACE & LOVE** (thay thế RICE cũ theo BJSM 2020), bài tập phục hồi cơ bản và lộ trình quay lại chạy (Return-to-Run).
- **Red Flags Triage (Cảnh báo đỏ bắt buộc)**:
  - Nếu người dùng chọn bất kỳ dấu hiệu: *đau nhói điểm khu trú trên xương (nghi stress fracture)*, *đau tăng về đêm*, *sưng to/bầm tím rõ*, *không thể đi lại/chịu lực*, *tê bì lan xuống chân* → Hiển thị cảnh báo đỏ toàn màn hình: **"Dừng chạy ngay lập tức và thăm khám bác sĩ chuyên khoa Cơ Xương Khớp / Y học Thể thao"**.
- **Nguồn y khoa trích dẫn (International Medical Sources)**:
  - **ACSM** (American College of Sports Medicine) — Guidelines for Exercise Testing and Prescription.
  - **BJSM** (British Journal of Sports Medicine) — PEACE & LOVE soft-tissue injury management, ACWR consensus.
  - **JOSPT** (Journal of Orthopaedic & Sports Physical Therapy) — Clinical Practice Guidelines (PFPS, Achilles, Plantar Fasciitis).
  - **World Athletics** — Health & Science running biomechanics guidelines.
  - **Jack Daniels' Running Formula** — Training intensity zones & VDOT principles.

### M6: Giày Chạy, Vùng Riêng Tư & Miễn Trừ Y Tế / Gear, Privacy & Compliance
- **Shoe Mileage Tracker**:
  - Thêm nhiều đôi giày (Hãng, Mẫu, Ngày bắt đầu, Km ban đầu, Ngưỡng cảnh báo mặc định `600 km`, tùy chỉnh 500–800 km).
  - Chọn giày mặc định tự động cộng dồn km sau mỗi buổi chạy; cảnh báo khi đạt 85% và 100% tuổi thọ đệm giày.
- **Privacy Zone**:
  - Cho phép đặt 1–3 tọa độ nhạy cảm (nhà riêng, cơ quan) với bán kính `200m / 300m / 500m`.
  - Khi chia sẻ ảnh bản đồ hoặc xuất GPX, tự động cắt bỏ (trim/mask) các điểm GPS nằm trong bán kính Privacy Zone ở đầu và cuối buổi chạy (dữ liệu tổng quãng đường vẫn giữ nguyên).
- **Medical Disclaimer**:
  - Màn hình xác nhận bắt buộc (checkbox + timestamp lưu DB) ngay trong Onboarding.
  - Banner/footer ngắn luôn hiện tại màn hình Injury Center & Coaching: *"RunCare cung cấp thông tin hỗ trợ tập luyện và giáo dục sức khỏe, không thay thế chẩn đoán hay điều trị của bác sĩ."*

---

## 5. Luồng Người Dùng Chính / Core User Flows

```mermaid
flowchart TD
    A["App Launch / Onboarding"] --> B["Accept Medical Disclaimer & Select Language (VI/EN)"]
    B --> C["M1: Setup Health Profile (Weight, Height, Age, Gender, RHR)"]
    C --> D["Calculate BMI, BMR, HRmax (Tanaka) & 5 HR Zones (Karvonen)"]
    D --> E["Home Dashboard (Coaching Suggestion + ACWR + Shoe Status)"]

    E --> F["Start Run (M2)"]
    F --> G{"Aolon Tetra 4 BLE 0x180D Connected?"}
    G -- "Yes (Path A)" --> H["Live GPS (Kalman) + Live BLE HR + TTS Audio Cues (M4)"]
    G -- "No (Path B)" --> I["Live GPS (Kalman) + TTS Cues; Post-run Apple HealthKit HR Sync"]
    H --> J["Save Session Locally (SQLite Offline-First)"]
    I --> J
    J --> K["Update Shoe Mileage (M6) & Recalculate 80/20, ACWR, Cardiac Drift (M3)"]
    K --> L["Background Sync to Supabase Cloud"]

    E --> M["Injury Center (M5)"]
    M --> N["Tap Interactive Body Map Region"]
    N --> O{"Any Red Flag Symptoms?"}
    O -- "Yes" --> P["Show Urgent Medical Warning: Stop Running & See Doctor"]
    O -- "No" --> Q["Show Matched Injury, PEACE & LOVE Care, Citations & Log Pain"]
```

---

## 6. Tiêu Chí Nghiệm Thu / Acceptance Criteria (Milestone 1–4)

| Module | Tiêu chí nghiệm thu (Acceptance Criteria) |
| :--- | :--- |
| **M1 (Profile)** | - Tính đúng 100% BMI, BMR (Mifflin-St Jeor), $\text{HR}_{\max}$ (Tanaka), 5 HR Zones (Karvonen) so với unit test chuẩn.<br>- Cập nhật chỉ số ngay lập tức khi thay đổi thông tin. |
| **M2 (Tracker & Wearable)** | - Kết nối & nhận nhịp tim realtime từ thiết bị chuẩn BLE `0x180D` (bao gồm Aolon Tetra 4 hoặc BLE HR simulator).<br>- Khi không có BLE, đọc được HR/Workout từ Apple HealthKit và ghép vào phiên chạy.<br>- Ghi nhận GPS liên tục $\ge 30$ phút ở chế độ tắt màn hình iOS (Background Location) không bị kill; sai số quãng đường `< 3%` sau lọc Kalman.<br>- Hoạt động 100% ở chế độ Máy bay (Airplane Mode), tự đồng bộ khi có mạng. |
| **M3 (Coaching)** | - Hiển thị đúng tỷ lệ 80/20 tuần hiện tại, giá trị ACWR và cảnh báo khi `ACWR > 1.5`.<br>- Phát hiện chính xác Cardiac Drift `> 5%` trên dữ liệu test buổi chạy đều $\ge 30$ phút.<br>- Luôn sinh ít nhất 1 gợi ý bài tập phù hợp trạng thái tải hiện tại. |
| **M4 (Academy & TTS)** | - Đủ 5 bài học kỹ thuật song ngữ EN-VI.<br>- TTS phát âm rõ ràng đúng ngôn ngữ đang chọn trong buổi chạy, không làm ngắt hoàn toàn nhạc nền (audio ducking trên iOS). |
| **M5 (Injuries)** | - Đủ 5 chấn thương kèm nguồn trích dẫn (ACSM/BJSM/JOSPT/World Athletics/Jack Daniels).<br>- Bản đồ cơ thể tương tác chọn được đúng vùng đau.<br>- Chọn bất kỳ Red Flag nào đều kích hoạt màn hình cảnh báo dừng chạy ngay lập tức. |
| **M6 (Gear, Privacy, Legal)** | - Tự động cộng km vào giày mặc định sau khi kết thúc buổi chạy và cảnh báo khi vượt ngưỡng.<br>- Ảnh/GPX chia sẻ ẩn hoàn toàn đoạn đường trong bán kính Privacy Zone.<br>- Không thể vào màn hình chính nếu chưa chấp nhận Medical Disclaimer. |
| **Bilingual & NFR** | - Chuyển đổi EN ↔ VI hoạt động mượt ở 100% màn hình, không có chuỗi hardcoded chưa dịch.<br>- Thời gian khởi động lạnh (cold start) `< 2.5s` trên iPhone; tiêu thụ pin GPS `< 10%/giờ`. |
