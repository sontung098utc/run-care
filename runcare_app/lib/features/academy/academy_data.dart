class TechniqueGuide {
  final String id;
  final String iconName;
  final String titleVi;
  final String titleEn;
  final String subtitleVi;
  final String subtitleEn;
  final String audioCueVi;
  final String audioCueEn;
  final List<String> keyPointsVi;
  final List<String> keyPointsEn;
  final String commonMistakeVi;
  final String commonMistakeEn;
  final String drillVi;
  final String drillEn;
  final String sourceCitation;

  const TechniqueGuide({
    required this.id,
    required this.iconName,
    required this.titleVi,
    required this.titleEn,
    required this.subtitleVi,
    required this.subtitleEn,
    required this.audioCueVi,
    required this.audioCueEn,
    required this.keyPointsVi,
    required this.keyPointsEn,
    required this.commonMistakeVi,
    required this.commonMistakeEn,
    required this.drillVi,
    required this.drillEn,
    required this.sourceCitation,
  });

  String title(bool isVi) => isVi ? titleVi : titleEn;
  String subtitle(bool isVi) => isVi ? subtitleVi : subtitleEn;
  String audioCue(bool isVi) => isVi ? audioCueVi : audioCueEn;
  List<String> keyPoints(bool isVi) => isVi ? keyPointsVi : keyPointsEn;
  String commonMistake(bool isVi) => isVi ? commonMistakeVi : commonMistakeEn;
  String drill(bool isVi) => isVi ? drillVi : drillEn;
}

const List<TechniqueGuide> kRunningTechniques = [
  TechniqueGuide(
    id: 'posture',
    iconName: 'accessibility_new',
    titleVi: 'Tư thế chạy chuẩn',
    titleEn: 'Running Posture',
    subtitleVi: 'Thẳng trục cột sống & đổ nhẹ từ cổ chân',
    subtitleEn: 'Tall spine alignment & slight ankle lean',
    audioCueVi:
        'Giữ đầu thẳng, mắt nhìn xa 15 mét, thả lỏng vai và đổ nhẹ toàn thân từ cổ chân.',
    audioCueEn:
        'Run tall, gaze 15 meters ahead, relax your shoulders, and lean slightly from the ankles.',
    keyPointsVi: [
      'Giữ đầu, vai, hông và cổ chân trên một trục thẳng tự nhiên ("run tall").',
      'Mắt nhìn thẳng về phía trước 10–20m, không cúi nhìn xuống mũi giày.',
      'Đổ người nhẹ về trước khoảng 5–8° xuất phát từ cổ chân, không gập ở thắt lưng.',
      'Thả lỏng cơ hàm, cổ và hạ vai thấp xa tai; siết nhẹ cơ lõi (core) để ổn định khung chậu.',
    ],
    keyPointsEn: [
      'Align head, shoulders, hips, and ankles along a tall, neutral vertical axis ("run tall").',
      'Keep your gaze 10–20 meters ahead rather than looking down at your feet.',
      'Initiate a slight 5–8° forward lean from the ankles without bending at the waist.',
      'Relax your jaw and drop shoulders away from ears while gently engaging the core to stabilize the pelvis.',
    ],
    commonMistakeVi:
        'Gù lưng, rụt vai hoặc gập người ở thắt lưng khi mệt — làm chèn ép cơ hoành, hạn chế biên độ duỗi hông và gây đau lưng dưới.',
    commonMistakeEn:
        'Slouching, shrugging shoulders, or hinging at the waist when fatigued — compresses the diaphragm, restricts hip extension, and strains the lower back.',
    drillVi:
        'Bài tập đổ tường (Wall Lean Drill): Đứng cách tường một sải tay, chống hai tay lên tường, giữ thân thẳng từ cổ chân đến đầu, nâng gối tại chỗ 3 hiệp × 20 giây.',
    drillEn:
        'Wall Lean Drill: Stand arm’s length from a wall, place hands on it, lean from the ankles with a straight body line, and march knees up for 3 × 20s.',
    sourceCitation: 'World Athletics; Anatomy for Runners — Jay Dicharry',
  ),
  TechniqueGuide(
    id: 'arm_swing',
    iconName: 'sports_martial_arts',
    titleVi: 'Đánh tay góc 90°',
    titleEn: '90° Arm Swing',
    subtitleVi: 'Vung gọn trước-sau tạo nhịp cho đôi chân',
    subtitleEn: 'Compact front-to-back swing driving leg rhythm',
    audioCueVi:
        'Gập khuỷu tay 90 độ, vung gọn trước sau từ khớp vai, thả lỏng bàn tay không nắm chặt.',
    audioCueEn:
        'Keep elbows near 90 degrees, drive arms front to back from the shoulders, and unclench your hands.',
    keyPointsVi: [
      'Gập khuỷu tay khoảng 80–90° và duy trì góc gọn ổn định suốt chu kỳ bước chạy.',
      'Đánh tay theo trục trước–sau xuất phát từ khớp vai, không vung chéo qua đường giữa ngực.',
      'Bàn tay khum nhẹ như đang cầm miếng khoai tây chiên hoặc quả trứng mà không làm vỡ.',
      'Nhịp đánh tay quyết định trực tiếp guồng chân: muốn tăng tốc hoặc leo dốc, hãy đánh tay nhanh và gọn hơn.',
    ],
    keyPointsEn: [
      'Maintain a compact 80–90° elbow bend consistently throughout each stride cycle.',
      'Swing arms straight front-to-back from the shoulder joint without crossing the torso midline.',
      'Cup your hands loosely as if holding a potato chip without crushing it.',
      'Arm cadence directly governs leg turnover: quicken your compact arm drive on surges and hills.',
    ],
    commonMistakeVi:
        'Nắm chặt nắm đấm và vung tay chéo ngang trước ngực — gây xoắn thân trên lãng phí năng lượng và căng cứng vai cổ.',
    commonMistakeEn:
        'Clenching fists tightly and swinging arms across the chest — creates wasted rotational torque and upper-body tension.',
    drillVi:
        'Bài tập đánh tay ngồi (Seated Arm Swing): Ngồi thẳng lưng trên sàn, duỗi thẳng chân, đánh tay 90° trước–sau nhanh gọn trong 3 hiệp × 30 giây mà không để thân trên lắc lư.',
    drillEn:
        'Seated Arm Swing Drill: Sit tall on the floor with legs extended and drive 90° arms front-to-back briskly for 3 × 30s without rocking your torso.',
    sourceCitation: 'World Athletics Coaching Manual; ACSM',
  ),
  TechniqueGuide(
    id: 'footstrike',
    iconName: 'directions_run',
    titleVi: 'Tiếp đất & Guồng chân',
    titleEn: 'Footstrike & Cadence',
    subtitleVi: '170–180 bước/phút & tránh sải quá dài',
    subtitleEn: '170–180 spm cadence & avoiding overstriding',
    audioCueVi:
        'Bước ngắn, nhẹ và nhanh! Tiếp đất ngay dưới hông, hướng tới guồng chân 170 đến 180 bước mỗi phút.',
    audioCueEn:
        'Light, quick steps! Land directly beneath your hips and aim for a brisk 170 to 180 steps per minute.',
    keyPointsVi: [
      'Đặt bàn chân tiếp đất ngay bên dưới trọng tâm cơ thể (hông), không duỗi thẳng gối ra xa phía trước.',
      'Hướng tới guồng chân (cadence) khoảng 170–180 bước/phút, hoặc tăng dần +5–7% so với mức tự nhiên nếu đang dưới 165.',
      'Tiếp đất êm ái (ưu tiên giữa bàn chân tự nhiên), giảm tiếng động mạnh khi chạm mặt đường.',
      'Tăng nhẹ guồng chân giúp giảm đáng kể lực phanh và tải trọng lên khớp gối cũng như khớp hông.',
    ],
    keyPointsEn: [
      'Land with your foot directly underneath your center of mass (hips) rather than reaching forward with a straight knee.',
      'Target a cadence around 170–180 spm, or gradually increase by 5–7% above your baseline if currently under 165 spm.',
      'Aim for a quiet, soft midfoot-biased landing that minimizes ground impact noise.',
      'A modestly higher step rate significantly reduces braking forces and mechanical load on the knee and hip joints.',
    ],
    commonMistakeVi:
        'Sải bước quá dài (overstriding) khiến gót chân tiếp đất xa phía trước đầu gối — tạo lực phanh đột ngột và làm tăng nguy cơ chấn thương khớp gối.',
    commonMistakeEn:
        'Overstriding with the heel striking far ahead of the knee — produces braking shockwaves and elevates patellofemoral injury risk.',
    drillVi:
        'Bài tập nhịp Metronome 180 BPM: Chạy nhẹ 4 hiệp × 1 phút kết hợp máy đếm nhịp 175–180 spm, tập trung thu ngắn bước và nhấc chân nhanh khỏi mặt đất.',
    drillEn:
        '180 BPM Metronome Strides: Run 4 × 1 min synced to a 175–180 bpm metronome, focusing on shorter, quieter steps and quick ground release.',
    sourceCitation: 'JOSPT — Heiderscheit et al. (2011)',
  ),
  TechniqueGuide(
    id: 'breathing',
    iconName: 'air',
    titleVi: 'Kỹ thuật thở nhịp điệu',
    titleEn: 'Rhythmic Breathing',
    subtitleVi: 'Thở cơ hoành & nhịp 3:2 / 2:1',
    subtitleEn: 'Diaphragmatic breathing & 3:2 / 2:1 cadence',
    audioCueVi:
        'Hít sâu xuống bụng 3 bước, thở ra hết 2 bước. Giữ nhịp thở đều và thả lỏng lồng ngực.',
    audioCueEn:
        'Breathe deep into your belly: inhale for 3 steps, exhale for 2 steps. Keep your chest relaxed and rhythmic.',
    keyPointsVi: [
      'Áp dụng thở cơ hoành (thở bụng): bụng phồng nhẹ khi hít vào và xẹp khi thở ra để tối ưu lượng oxy.',
      'Hít thở kết hợp cả mũi và miệng khi chạy trung bình đến nhanh nhằm đảm bảo lưu lượng khí đầy đủ.',
      'Nhịp 3:2 (hít 3 bước – thở 2 bước) cho chạy nhẹ/bền; chuyển sang nhịp 2:1 khi chạy tempo hoặc leo dốc.',
      'Nhịp lẻ (3:2 hoặc 2:1) giúp luân phiên chân tiếp đất lúc thở ra, phân bổ đều lực tác động lên hai bên cơ thể.',
    ],
    keyPointsEn: [
      'Use diaphragmatic (belly) breathing: expand the abdomen on inhale rather than shallow upper-chest heaving.',
      'Breathe through both nose and mouth during moderate-to-hard efforts to maximize oxygen intake.',
      'Adopt a 3:2 rhythm (3 steps inhale, 2 steps exhale) for easy/steady runs, shifting to 2:1 for tempo or hill efforts.',
      'Odd-numbered patterns alternate which foot strikes on exhalation, evenly distributing impact stress across both sides.',
    ],
    commonMistakeVi:
        'Thở nông dồn dập bằng ngực trên hoặc nín thở không đều — dễ gây xóc hông (side stitch), nhanh hụt hơi và tăng nhịp tim sớm.',
    commonMistakeEn:
        'Shallow upper-chest panting or erratic breath-holding — frequently triggers side stitches, early oxygen debt, and premature fatigue.',
    drillVi:
        'Thở bụng nằm ngửa + Chạy chậm 3:2: Nằm đặt tay lên bụng hít sâu 2 phút để cảm nhận cơ hoành, sau đó chạy chậm 5 phút đếm nhẩm 1-2-3 (hít) / 1-2 (thở).',
    drillEn:
        'Supine Belly Breathing + 3:2 Jog: Lie on your back for 2 min feeling your hand rise on the abdomen, then jog 5 min counting 1-2-3 inhale / 1-2 exhale.',
    sourceCitation: "Running on Air — Budd Coates; Runner's World",
  ),
  TechniqueGuide(
    id: 'warmup',
    iconName: 'local_fire_department',
    titleVi: 'Khởi động động 5–10 phút',
    titleEn: 'Dynamic Warm-up (5–10m)',
    subtitleVi: 'Làm nóng khớp & kích hoạt thần kinh cơ',
    subtitleEn: 'Joint mobility & neuromuscular activation',
    audioCueVi:
        'Dành 5 đến 10 phút đi bộ nhanh và khởi động động: đá lăng chân, chùng gối và nâng cao đùi trước khi tăng tốc.',
    audioCueEn:
        'Spend 5 to 10 minutes on brisk walking and dynamic drills: leg swings, lunges, and high knees before picking up pace.',
    keyPointsVi: [
      'Bắt đầu bằng 2–3 phút đi bộ nhanh hoặc chạy rất chậm để tăng dần thân nhiệt và lưu lượng máu.',
      'Thực hiện chuỗi động tác động: xoay cổ chân, đá lăng chân trước–sau và ngang, bước chùng gối (walking lunges), nâng cao đùi và gót chạm mông.',
      'Khởi động động giúp bôi trơn dịch khớp và tăng tốc độ dẫn truyền thần kinh cơ trước khi chạy chính.',
      'Tránh giãn cơ tĩnh kéo dài (>30 giây) khi cơ còn nguội vì có thể làm giảm nhẹ sức bật tức thời.',
    ],
    keyPointsEn: [
      'Begin with 2–3 minutes of brisk walking or very easy jogging to gradually elevate core temperature and blood flow.',
      'Perform progressive dynamic movements: ankle circles, front/lateral leg swings, walking lunges, high knees, and butt kicks.',
      'Dynamic warm-ups enhance synovial joint lubrication and neuromuscular readiness before main-set pace.',
      'Avoid prolonged static stretching (>30s) on cold muscles before running, as it can transiently reduce power output.',
    ],
    commonMistakeVi:
        'Vào chạy ngay ở tốc độ mục tiêu khi cơ khớp còn lạnh, hoặc ngồi giãn cơ tĩnh quá lâu trước giờ xuất phát.',
    commonMistakeEn:
        'Jumping straight into target race pace from a cold start, or holding long static stretches before warming up.',
    drillVi:
        'Chuỗi kích hoạt 6 phút: Mỗi động tác 30 giây — đá lăng chân trước/ngang, mở hông, walking lunges, bước nhảy A-skip, gót chạm mông; kết thúc bằng 2 lượt tăng tốc nhẹ 50m.',
    drillEn:
        '6-Minute Activation Flow: 30s each of front/side leg swings, hip openers, walking lunges, A-skips, and butt kicks, finishing with 2 × 50m easy build-up strides.',
    sourceCitation: 'ACSM Guidelines; NSCA',
  ),
  TechniqueGuide(
    id: 'cooldown',
    iconName: 'self_improvement',
    titleVi: 'Thả lỏng & Giãn cơ tĩnh',
    titleEn: 'Cool-down & Static Stretch',
    subtitleVi: 'Hạ nhịp tim an toàn & phục hồi độ dài cơ',
    subtitleEn: 'Safe heart-rate recovery & muscle flexibility',
    audioCueVi:
        'Giảm dần tốc độ đi bộ 5 phút để nhịp tim hạ an toàn, sau đó giữ mỗi động tác giãn cơ tĩnh 20 đến 30 giây.',
    audioCueEn:
        'Ease into a 5-minute walk to bring your heart rate down safely, then hold each static stretch for 20 to 30 seconds.',
    keyPointsVi: [
      'Giảm tốc độ dần sang chạy thật chậm rồi đi bộ nhẹ 5 phút cho tới khi nhịp tim hạ xuống dưới ~120 bpm.',
      'Thả lỏng tích cực giúp ngăn máu ứ đọng ở chi dưới (venous pooling) và tránh choáng váng sau khi chạy mạnh.',
      'Khi cơ còn ấm, thực hiện giãn cơ tĩnh nhẹ nhàng 20–30 giây/nhóm cơ: bắp chân, gân kheo, đùi trước, cơ gập hông và cơ mông.',
      'Kết hợp thở chậm sâu khi giữ tư thế giãn và bù nước, điện giải kịp thời.',
    ],
    keyPointsEn: [
      'Transition gradually into a slow jog and 5-minute easy walk until heart rate settles below ~120 bpm.',
      'Active cool-down prevents lower-limb venous blood pooling and post-exercise lightheadedness.',
      'While muscles are warm, hold gentle static stretches for 20–30 seconds each: calves, hamstrings, quads, hip flexors, and glutes.',
      'Pair each stretch with slow, controlled exhalations and rehydrate promptly with water and electrolytes.',
    ],
    commonMistakeVi:
        'Dừng đột ngột ngay sau khi chạy tốc độ cao rồi ngồi bệt xuống ngay — dễ gây tụt huyết áp tư thế, chóng mặt và căng cứng cơ ngày hôm sau.',
    commonMistakeEn:
        'Stopping abruptly after a hard effort and immediately sitting down — risks blood pooling, dizziness, and heightened next-day stiffness.',
    drillVi:
        'Đi bộ 5 phút + 5 điểm giãn cơ tĩnh: Giữ mỗi bên 30 giây cho bắp chân (tựa tường), gân kheo, đùi trước, cơ gập hông (quỳ một gối) và cơ mông tư thế số 4.',
    drillEn:
        '5-Minute Walk + 5-Point Stretch Circuit: Hold 30s per side for wall calf stretch, hamstring, standing quad, kneeling hip flexor, and figure-4 glute stretch.',
    sourceCitation: 'ACSM Guidelines; AHA Guidelines',
  ),
];
