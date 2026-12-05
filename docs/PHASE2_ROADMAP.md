# RunCare — Post-MVP Phase 2 Scaling Roadmap (Months 2–6)
**Document ID:** T30 | **Status:** Executive Proposal | **Baseline:** RunCare v1.0.0 MVP (Offline-First + Aolon Tetra 4)

---

## 1. Tầm nhìn Giai đoạn 2 / Phase 2 Strategic Vision

Sau khi hoàn tất MVP 30 ngày với kiến trúc **Offline-First** và tích hợp thành công đồng hồ **Aolon Tetra 4** trên iOS, Giai đoạn 2 (Tháng 2–6) tập trung chuyển đổi RunCare từ ứng dụng cá nhân thành **nền tảng chạy bộ & chăm sóc sức khỏe đa thiết bị (Multi-Wearable Cloud Platform)** có khả năng mở rộng lên hàng chục nghìn runner tại Việt Nam và Đông Nam Á, sẵn sàng thương mại hóa trên **App Store** và **Google Play**.

---

## 2. Lộ trình Triển khai (Tháng 2 – Tháng 6) / Execution Timeline

| Giai đoạn / Phase | Mốc thời gian | Trọng tâm chính / Core Milestones | Kết quả bàn giao / Deliverables |
| :--- | :--- | :--- | :--- |
| **Phase 2.1: Cloud Foundation** | **Tháng 2** | Tích hợp **Supabase** (Auth + PostgreSQL + TimescaleDB) & đồng bộ Offline-First 2 chiều | Tài khoản đa thiết bị, backup lịch sử chạy tự động, schema time-series sẵn sàng mở rộng |
| **Phase 2.2: Wearable Ecosystem** | **Tháng 3** | Tích hợp API trực tiếp: **Strava, Garmin Health, Coros, Polar** (OAuth2 + Webhooks) | Đồng bộ 2 chiều tự động bài chạy, nhịp tim, HRV và giấc ngủ từ các hãng đồng hồ lớn |
| **Phase 2.3: Social & Monetization** | **Tháng 4–5** | **Running Clubs, Challenges, Leaderboard** & hệ thống **Freemium / Pro Subscription** | Tăng trưởng giữ chân người dùng (Retention) & kích hoạt dòng tiền định kỳ (MRR) |
| **Phase 2.4: Official Store Launch** | **Tháng 5–6** | Phát hành chính thức lên **Apple App Store** & **Google Play Store** (CI/CD tự động) | Bản phát hành Production 2.0, vượt qua kiểm duyệt y tế/HealthKit của Apple & Google |

---

## 3. Chi tiết 4 Trụ cột Kỹ thuật & Kinh doanh / 4 Core Pillars

### Trụ cột 1: Cloud Sync thực tế với Supabase (Auth + PostgreSQL + TimescaleDB)
- **Authentication & Security:** Triển khai **Supabase Auth** (Sign in with Apple — bắt buộc cho App Store, Google Sign-In, Email Magic Link) kết hợp **Row-Level Security (RLS)** bảo vệ tuyệt đối dữ liệu sức khỏe cá nhân.
- **Offline-First Sync Engine:** Giữ nguyên trải nghiệm chạy không cần mạng (Local SQLite/Drift) + hàng đợi đồng bộ nền (*Sync Queue* với cơ chế giải quyết xung đột theo timestamp `updated_at`).
- **Time-Series Storage (TimescaleDB):** Lưu trữ hàng triệu điểm tọa độ GPS, nhịp tim theo giây (`hr_samples`), pace và cadence bằng **PostgreSQL + TimescaleDB Hypertables** (tận dụng tối ưu nén dữ liệu và truy vấn biểu đồ nhanh).
- **Schema nền tảng:** Kế thừa trực tiếp thiết kế đã chuẩn hóa tại `docs/DATABASE_SCHEMA.sql` và mở rộng thêm bảng `sync_cursors`, `wearable_tokens`, `clubs`, `subscriptions`.

### Trụ cột 2: Tích hợp API Hãng đồng hồ lớn & Strava 2-Way Sync
Mở rộng vượt ra ngoài Aolon Tetra 4 để tiếp cận phân khúc runner phong trào & bán chuyên:

| Nền tảng / Platform | Phương thức tích hợp / Integration | Dữ liệu đồng bộ / Synced Data | Ghi chú phê duyệt / Approval Notes |
| :--- | :--- | :--- | :--- |
| **Strava** | OAuth2 + Webhook API (2-way) | Tự động đẩy bài chạy từ RunCare lên Strava & kéo lịch sử từ Strava về Coaching Engine | Nhanh nhất (1–2 tuần), ưu tiên làm đầu tiên để tăng tính lan tỏa |
| **Garmin Health API** | OAuth 1.0a/2.0 + Push Webhooks | Activities (`.FIT`), Heart Rate, Resting HR, HRV, Sleep, Body Battery | Yêu cầu đăng ký đối tác doanh nghiệp (Business Approval ~2–4 tuần) |
| **Polar AccessLink** | OAuth2 + Polling/Webhooks | Exercises, Continuous HR, Nightly Recharge | Mở rộng nhanh cho nhóm runner tập trung nhịp tim |
| **Coros API** | OAuth2 Partner API | Workouts, Pace, EvoLab Training Load | Đang tăng trưởng rất mạnh trong cộng đồng chạy bộ Việt Nam |

### Trụ cột 3: Cộng đồng Chạy bộ & Mô hình Kinh doanh (Freemium / Pro)
- **Tính năng Cộng đồng (Social Growth Loop):**
  - **Clubs (Câu lạc bộ):** Tạo nhóm chạy theo khu vực/công ty, chia sẻ lịch chạy cuối tuần.
  - **Challenges (Thử thách):** Thử thách tháng (ví dụ: *50 km Zone 2 Challenge*, *Zero-Injury Streak 30 Days*) kèm huy hiệu số (Badges).
  - **Leaderboard (Bảng xếp hạng):** Xếp hạng công bằng theo quãng đường, độ đều đặn (Consistency Score) và tỷ lệ 80/20 thay vì chỉ đua tốc độ.
- **Mô hình Kinh doanh (Freemium / Pro Subscription):**
  - Tích hợp thanh toán in-app chuẩn **StoreKit 2 (iOS)** & **Google Play Billing (Android)** thông qua **RevenueCat**.
  - **Gói Miễn phí (Free Tier):** Theo dõi chạy GPS, kết nối Aolon Tetra 4 / Apple Health, 5 vùng nhịp tim, Bản đồ chấn thương & Red Flags, 3 bài học kỹ thuật cơ bản.
  - **Gói RunCare Pro (~69.000đ – 99.000đ/tháng hoặc ~599.000đ/năm | $3.99/mo – $29.99/yr):**
    - Coaching Engine nâng cao (AI Training Plan 5K/10K/21K cá nhân hóa theo ACWR & Cardiac Drift).
    - Đồng bộ không giới hạn Garmin / Coros / Polar / Strava 2 chiều.
    - Trọn bộ Học viện Kỹ thuật + Audio TTS tùy biến chuyên sâu.
    - Quản lý nhiều đôi giày chạy & báo cáo xu hướng sức khỏe dài hạn (6–12 tháng).

### Trụ cột 4: Phát hành chính thức lên Apple App Store & Google Play
- **Chi phí tài khoản phát hành:**
  - **Apple Developer Program:** **$99 / năm** (bắt buộc để phát hành TestFlight public & App Store, thay thế hoàn toàn Sideloadly 7 ngày).
  - **Google Play Console:** **$25 / một lần duy nhất** (trọn đời).
- **Quy trình kiểm duyệt & Tuân thủ (Store Compliance):**
  - **Apple HealthKit & Privacy:** Hoàn thiện *Privacy Nutrition Labels*, chính sách bảo mật song ngữ (Privacy Policy URL) và quy trình **Xóa tài khoản trong app (In-App Account Deletion)** theo điều khoản 5.1.1(v) của Apple.
  - **Medical Disclaimer Compliance:** Giữ nguyên thông điệp miễn trừ trách nhiệm y tế rõ ràng và nguồn trích dẫn học thuật (ACSM, BJSM, JOSPT) để tránh bị xếp loại thiết bị y tế (SaMD).
  - **CI/CD Tự động:** Nâng cấp GitHub Actions hiện tại (`.github/workflows/ios_build.yml`) kết hợp **Fastlane** để tự động ký chứng chỉ (Code Signing), đẩy bản build lên **TestFlight** và **Google Play Internal Testing** sau mỗi bản release.

---

## 4. Dự toán Ngân sách Hạ tầng & Phát hành (Tháng 2–6) / Lean Budget Estimate

| Hạng mục / Item | Chi phí dự kiến / Estimated Cost | Ghi chú |
| :--- | :--- | :--- |
| **Apple Developer Account** | **$99 / năm** | Bắt buộc để phân phối iOS chính thức & TestFlight |
| **Google Play Developer** | **$25 (1 lần)** | Phát hành Android trên toàn cầu |
| **Supabase (Database + Auth)** | **$0 -> $25 / tháng** | Miễn phí đến ~50.000 MAU; nâng cấp Pro ($25/mo) khi cần backup tự động & dung lượng lớn |
| **RevenueCat (In-App Billing)** | **$0** (Free Tier) | Miễn phí cho đến khi doanh thu đạt $2.500 MTR/tháng |
| **Domain & Landing Page (Privacy Policy)** | **~$15 / năm** | Cần thiết cho App Store Review & OAuth Redirect URLs |
| **Tổng chi phí khởi điểm 6 tháng đầu** | **~$140 – $265** | Tối ưu tối đa dòng vốn trước khi có doanh thu Pro |

---

## 5. Chỉ số Thành công Giai đoạn 2 (North Star KPIs)
1. **Kỹ thuật:** Tỷ lệ Crash-free sessions **$\ge 99.5\%$**; độ trễ đồng bộ Cloud Sync **$< 3$ giây** sau khi kết thúc buổi chạy.
2. **Tăng trưởng:** Đạt **1.000+ Active Runners** sau 90 ngày lên Store; tỷ lệ giữ chân ngày 30 (D30 Retention) **$\ge 25\%$**.
3. **Thương mại:** Tỷ lệ chuyển đổi Free -> Pro **$\ge 4\% – 6\%$**; đánh giá trung bình trên App Store & Google Play **$\ge 4.6 \star$**.

---

## Bổ sung Yêu cầu từ Chủ đầu tư (`DEC-06` — Backlog Phase 2)
### Thư viện Video Hướng dẫn Trực quan (Visual Technique & Rehab Videos)
- **Mục tiêu:** Thay thế/bổ sung cho phần mô tả chữ tại màn hình **Học viện Kỹ thuật (`AcademyScreen`)** và **Phục hồi Chấn thương (`InjuryHubScreen`)** bằng video minh họa trực quan (góc quay giải phẫu/slow-motion 15–30 giây).
- **Phạm vi nội dung video:**
  1. 6 video kỹ thuật chạy bộ (*Tư thế chạy chuẩn, Đánh tay 90°, Đáp chân & Guồng chân, Hít thở nhịp 3:2, Khởi động động, Giãn cơ tĩnh*).
  2. 5 video bài tập phục hồi chấn thương (*Clamshells/Glute Bridge cho gối, Toe Raises cho ống đồng, Single-leg Balance cho cổ chân, Towel Scrunches cho gan chân, Eccentric Heel Drops cho Achilles*).
- **Kiến trúc kỹ thuật dự kiến:** Lưu trữ video nén MP4/HLS trên Cloudflare R2 / Supabase Storage + CDN, tích hợp `video_player` / `chewie` trong Flutter với chế độ tự lặp (loop) và tải trước (cache offline).
