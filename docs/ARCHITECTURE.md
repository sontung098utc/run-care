# System & Mobile Architecture — RunCare MVP

- **Document ID**: T02
- **Stack**: Flutter (Dart 3.x) · Riverpod · Drift (SQLite) · Supabase (PostgreSQL + Auth + RLS)
- **Target Priority**: iOS-first (iPhone + Aolon Tetra 4), Android-compatible
- **CI/CD**: GitHub Actions (`macos-latest`) / Codemagic Free Tier (from Windows dev environment)

---

## 1. Kiến Trúc Tổng Quan / High-Level System Architecture

RunCare áp dụng kiến trúc **Offline-First Clean Architecture**. Mọi thao tác ghi nhận chạy bộ, tính toán sinh lý, coaching và tra cứu chấn thương đều chạy **100% cục bộ trên thiết bị** qua SQLite (Drift). Supabase đóng vai trò tầng đồng bộ đám mây (cloud backup, xác thực tài khoản và cập nhật kho kiến thức).

```mermaid
flowchart LR
    subgraph Device["iPhone (Flutter App — Offline-First)"]
        UI["Presentation Layer (Widgets + Riverpod)"]
        DOM["Domain Layer (UseCases, Coaching Engine, Kalman Filter)"]
        DATA["Data Layer (Repositories + Sync Engine)"]
        SQLITE["Local DB (Drift / SQLite)"]
        BLE["CoreBluetooth (flutter_blue_plus 0x180D)"]
        HK["Apple HealthKit (health package)"]
        GPS["CoreLocation (Background GPS)"]
        TTS["AVSpeechSynthesizer (flutter_tts)"]

        UI --> DOM
        DOM --> DATA
        DATA --> SQLITE
        BLE --> DATA
        HK --> DATA
        GPS --> DOM
        DOM --> TTS
    end

    subgraph Cloud["Supabase Free Tier"]
        AUTH["Supabase Auth (Email / Apple Sign-In)"]
        PG["PostgreSQL + RLS"]
    end

    DATA <-->|"Batch Upsert / Delta Pull (HTTPS)"| PG
    DATA <--> AUTH
```

---

## 2. Cấu Trúc Thư Mục Flutter / Flutter Clean Architecture Folder Structure

Mỗi feature tuân thủ 3 tầng tách biệt (`data`, `domain`, `presentation`), dùng **Riverpod** cho State Management & Dependency Injection, và **GoRouter** cho điều hướng.

```text
lib/
├── main.dart
├── app.dart                              # MaterialApp.router, Theme, EN/VI Localization
├── l10n/
│   ├── app_en.arb
│   └── app_vi.arb
├── core/
│   ├── config/                           # Env keys (Supabase URL/AnonKey), constants
│   ├── database/
│   │   ├── app_database.dart             # Drift SQLite schema & migrations
│   │   └── tables/                       # Drift table definitions (1:1 with SQL schema)
│   ├── network/
│   │   ├── supabase_client.dart
│   │   └── connectivity_service.dart
│   ├── sync/
│   │   ├── sync_engine.dart              # Background queue, retry backoff, LWW conflict
│   │   └── sync_status.dart              # pending | synced | failed
│   ├── services/
│   │   ├── kalman_gps_filter.dart        # 2D GPS smoothing & spike rejection
│   │   ├── tts_audio_service.dart        # EN/VI audio cues + iOS audio ducking
│   │   └── privacy_zone_service.dart     # Start/end coordinate masking
│   ├── theme/                            # Light/Dark theme, typography, HR zone colors
│   └── utils/                            # Physiology formulas (BMI, BMR, Tanaka, Karvonen)
└── features/
    ├── auth/                             # Sign-in, Guest/Offline mode, Medical Disclaimer gate
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── profile/                          # M1: Health Profile, HR Zones, Privacy Zones, Shoes (M6)
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── run_tracker/                      # M2: Active Run UI, Map, Splits, Summary, GPX Export
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── wearables/                        # M2: Dual-Path HR (BLE 0x180D + Apple HealthKit Bridge)
    │   ├── data/
    │   │   ├── ble_heart_rate_source.dart
    │   │   └── healthkit_source.dart
    │   ├── domain/
    │   │   └── wearable_hr_coordinator.dart
    │   └── presentation/
    ├── coaching/                         # M3: 80/20 Analyzer, ACWR, Cardiac Drift, Daily Plan
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    ├── academy/                          # M4: Running Technique Lessons (EN/VI) + Cue Config
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    └── injuries/                         # M5: Interactive Body Map, 5 Injuries, Red Flags, Logs
        ├── data/
        ├── domain/
        └── presentation/
```

---

## 3. Chiến Lược Đồng Bộ Offline-First / Offline-First Sync Strategy

### Nguyên tắc cốt lõi
1. **Local-First Single Source of Truth**: UI luôn đọc từ **Drift (SQLite)** thông qua reactive `Stream`. Người dùng có thể chạy bộ, xem lịch sử, nhận coaching và tra cứu chấn thương hoàn toàn không cần Internet.
2. **Sync Metadata**: Mọi bảng dữ liệu người dùng đều có `sync_status` (`pending`, `synced`, `failed`), `updated_at` (UTC ISO-8601), và `deleted_at` (soft delete).
3. **Sync Trigger**: Kích hoạt tự động khi: (a) kết thúc buổi chạy có mạng, (b) chuyển trạng thái từ Offline → Online (`connectivity_plus`), hoặc (c) người dùng pull-to-refresh.
4. **Conflict Resolution**: Áp dụng **Last-Write-Wins (LWW)** dựa trên `updated_at` cho các bảng profile/settings/shoes; với dữ liệu chuỗi thời gian (`run_sessions`, `gps_points`, `heart_rate_points`), bản ghi mang tính append-only theo UUID v4 do client sinh nên không xảy ra xung đột.
5. **Tối ưu Supabase Free Tier (500 MB DB, 5 GB Egress)**:
   - **Downsampling / Batching**: Lưu GPS mỗi 1 giây cục bộ; khi đồng bộ lên Supabase, gửi theo **batch 500 điểm/request** (`upsert`) và áp dụng thuật toán Douglas-Peucker nhẹ hoặc nén JSONB nếu cần tiết kiệm dung lượng ở quy mô lớn.
   - **Knowledge Articles**: Tải sẵn (seed) JSON song ngữ trong app bundle cho lần chạy đầu; chỉ pull delta (`updated_at > last_synced_at`) từ Supabase.

---

## 4. Thiết Kế Chuyên Biệt iOS & Aolon Tetra 4 / iOS-First Hardware & Sensor Setup

### 4.1 Dual-Path Heart Rate cho Aolon Tetra 4
Aolon Tetra 4 là đồng hồ phổ thông có thể giới hạn broadcast BLE chuẩn tùy firmware. RunCare giải quyết triệt để bằng 2 đường dữ liệu trong `WearableHrCoordinator`:

1. **Path A — Direct BLE (`flutter_blue_plus` / CoreBluetooth)**:
   - Scan thiết bị quảng bá Service UUID `0x180D` (Heart Rate Service) hoặc lọc theo tên thiết bị đã pair (`Aolon`, `Tetra`).
   - Subscribe Characteristic `0x2A37` (Heart Rate Measurement):
     - Đọc bit 0 của byte flag (`flags & 0x01`): `0` = UINT8 (`bytes[1]`), `1` = UINT16 little-endian (`bytes[1] | (bytes[2] << 8)`).
   - Cơ chế phục hồi: exponential backoff reconnect (2s, 4s, 8s) nếu rớt kết nối giữa buổi chạy.
2. **Path B — Apple HealthKit Bridge (`health` package)**:
   - Đọc `HealthDataType.HEART_RATE`, `RESTING_HEART_RATE`, `WORKOUT` trong khoảng `[session.startedAt, session.endedAt]`.
   - Sau khi kết thúc buổi chạy (nếu Path A không có dữ liệu hoặc bị thiếu đoạn), RunCare tự động truy vấn HealthKit (dữ liệu từ app đồng hồ Aolon đồng bộ sang Apple Health) để điền bổ sung vào `heart_rate_points` và tính lại HR trung bình, 5 HR Zones, TRIMP & Cardiac Drift.
   - Đồng thời ghi ngược (write-back) phiên chạy đã hoàn thành sang Apple Health (`WORKOUT` + `DISTANCE_WALKING_RUNNING` + `ACTIVE_ENERGY_BURNED`).

### 4.2 Cấu hình quyền iOS (`ios/Runner/Info.plist`)
- `NSLocationWhenInUseUsageDescription`: Theo dõi quãng đường và pace khi chạy.
- `NSLocationAlwaysAndWhenInUseUsageDescription`: Tiếp tục ghi nhận GPS chính xác khi tắt màn hình hoặc chuyển ứng dụng.
- `NSBluetoothAlwaysUsageDescription`: Kết nối đồng hồ Aolon Tetra 4 để đọc nhịp tim thời gian thực.
- `NSHealthShareUsageDescription` & `NSHealthUpdateUsageDescription`: Đồng bộ nhịp tim và phiên chạy với Apple Health.
- `UIBackgroundModes`: `location`, `bluetooth-central`, `audio` (cho TTS Audio Cues chạy nền với `AVAudioSessionCategoryPlayback` + `mixWithOthers` + `duckOthers`).

### 4.3 Bộ Lọc GPS Kalman Filter (`kalman_gps_filter.dart`)
Để tránh hiện tượng GPS nhảy tọa độ (gps drift) gây sai lệch quãng đường và pace tức thời:
1. **Pre-filter**: Loại bỏ điểm có `horizontalAccuracy > 25m` hoặc vận tốc tức thời giữa 2 điểm liên tiếp `> 12 m/s` (43.2 km/h).
2. **Kalman Filter (2D Position-Velocity)**:
   - State vector: `[lat, lng]` với phương sai nhiễu đo lường $R = \text{accuracy}^2$ và nhiễu quá trình $Q$ tỷ lệ với $\Delta t \times v_{\text{expected}}^2$.
   - Cập nhật ước lượng tọa độ mượt sau mỗi callback của `geolocator` (`distanceFilter: 3m`, `accuracy: LocationAccuracy.bestForNavigation`).
3. **Distance & Pace**: Tính khoảng cách Haversine trên chuỗi điểm đã lọc; pace tức thời tính bằng cửa sổ trượt (rolling window 10 giây) để hiển thị ổn định.

---

## 5. Quy Trình Build iOS Từ Windows / iOS Build Pipeline on Windows

Do lập trình viên phát triển trên **Windows** (không có Xcode cục bộ), việc biên dịch và ký mã `.ipa` cho iPhone được tự động hóa hoàn toàn trên cloud macOS:

```mermaid
flowchart LR
    WIN["Windows Dev (VS Code + Flutter + Unit/Widget Tests)"] -->|"git push"| GH["GitHub Repository"]
    GH -->|"Trigger Workflow"| CI["GitHub Actions (macos-latest) / Codemagic Free Tier"]
    CI -->|"flutter build ipa --release"| SIGN["Code Signing (Apple Cert + Provisioning Profile via Secrets)"]
    SIGN -->|"Upload"| TF["TestFlight / AltStore / Sideloadly"]
    TF --> IPHONE["iPhone Test Device + Aolon Tetra 4"]
```

### Lựa chọn triển khai (Miễn phí cho MVP)
1. **Codemagic Free Tier (Khuyến nghị cho giai đoạn MVP)**:
   - 500 phút build macOS M2/tháng miễn phí, hỗ trợ sẵn Flutter + tích hợp App Store Connect / TestFlight trực tiếp qua `codemagic.yaml`.
2. **GitHub Actions (`macos-latest`)**:
   - Phù hợp chạy CI kiểm thử (`flutter analyze`, `flutter test`), và build unsigned `.ipa` (để sideload qua AltStore/Sideloadly nếu chưa có tài khoản Apple Developer \$99/năm) hoặc signed `.ipa` (khi có Apple Developer account + GitHub Encrypted Secrets chứa `.p12` và `.mobileprovision`).

### Kiểm thử trên Windows trước khi push
- Chạy `flutter test` cho toàn bộ unit test: công thức M1 (BMI/BMR/Tanaka/Karvonen), M2 (Kalman Filter, BLE `0x2A37` byte parser), M3 (80/20, ACWR, Cardiac Drift), M6 (Privacy Zone trimmer).
- Kiểm thử UI trên Windows/Chrome hoặc Android Emulator trước khi trigger cloud iOS build để tiết kiệm phút macOS.
