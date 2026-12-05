/// Evidence-based running injury data & rehabilitation protocols (bilingual VI/EN).
///
/// Citations follow international sports-medicine guidelines:
/// - JOSPT (Journal of Orthopaedic & Sports Physical Therapy)
/// - BJSM (British Journal of Sports Medicine)
/// - ACSM (American College of Sports Medicine)
/// - Mayo Clinic & Harvard Health Publishing
class RunningInjury {
  final String id;
  final String bodyPartVi;
  final String bodyPartEn;
  final String nameVi;
  final String nameEn;
  final String symptomsVi;
  final String symptomsEn;
  final String causesVi;
  final String causesEn;
  final List<String> rehabExercisesVi;
  final List<String> rehabExercisesEn;
  final String redFlagsVi;
  final String redFlagsEn;
  final String sourceCitation;
  final double hotspotX;
  final double hotspotY;

  const RunningInjury({
    required this.id,
    required this.bodyPartVi,
    required this.bodyPartEn,
    required this.nameVi,
    required this.nameEn,
    required this.symptomsVi,
    required this.symptomsEn,
    required this.causesVi,
    required this.causesEn,
    required this.rehabExercisesVi,
    required this.rehabExercisesEn,
    required this.redFlagsVi,
    required this.redFlagsEn,
    required this.sourceCitation,
    required this.hotspotX,
    required this.hotspotY,
  });

  String bodyPart(bool isVi) => isVi ? bodyPartVi : bodyPartEn;
  String name(bool isVi) => isVi ? nameVi : nameEn;
  String symptoms(bool isVi) => isVi ? symptomsVi : symptomsEn;
  String causes(bool isVi) => isVi ? causesVi : causesEn;
  List<String> rehabExercises(bool isVi) =>
      isVi ? rehabExercisesVi : rehabExercisesEn;
  String redFlags(bool isVi) => isVi ? redFlagsVi : redFlagsEn;
}

const List<RunningInjury> kRunningInjuries = [
  RunningInjury(
    id: 'knee',
    bodyPartVi: 'Đầu gối',
    bodyPartEn: 'Knee',
    nameVi: 'Đau đầu gối người chạy (PFPS & Hội chứng dải chậu chày ITBS)',
    nameEn: "Runner's Knee (PFPS & Iliotibial Band Syndrome)",
    symptomsVi:
        'Đau âm ỉ phía trước hoặc quanh xương bánh chè (PFPS), hoặc đau nhói mặt ngoài gối khi gập gối khoảng 20–30° (ITBS). Đau tăng rõ khi chạy xuống dốc, leo cầu thang, ngồi xổm hoặc ngồi lâu gập gối ("dấu hiệu rạp chiếu phim").',
    symptomsEn:
        'Dull, aching pain around or behind the kneecap (PFPS), or sharp lateral knee pain near 20–30° flexion (ITBS). Pain worsens during downhill running, stairs, squatting, or prolonged sitting with bent knees ("theater sign").',
    causesVi:
        'Tăng đột ngột cự ly tuần (>10–15%), yếu cơ mông nhỡ (gluteus medius) và cơ tứ đầu đùi khiến gối sụp vào trong (dynamic knee valgus), sải chân quá dài (overstriding) với nhịp bước thấp (<165 spm), hoặc chạy nhiều trên mặt đường nghiêng.',
    causesEn:
        'Abrupt weekly mileage spikes (>10–15%), weak hip abductors (gluteus medius) and quadriceps causing dynamic knee valgus, overstriding with low cadence (<165 spm), or repetitive running on cambered surfaces.',
    rehabExercisesVi: [
      'Giảm tải thông minh: Giảm 30–50% khối lượng chạy, tạm tránh chạy xuống dốc; giữ mức đau trong và sau tập ≤ 3/10.',
      'Clamshell với dây kháng lực: 3 hiệp × 15 lần mỗi bên để kích hoạt cơ mông nhỡ và ổn định khớp hông.',
      'Single-Leg Glute Bridge (Nâng hông 1 chân): 3 hiệp × 12 lần mỗi bên, giữ hông cân bằng không xoay.',
      'Step-Down chậm có kiểm soát (bục 15–20 cm): 3 hiệp × 10 lần mỗi bên, giữ gối thẳng hàng ngón chân thứ hai.',
      'Điều chỉnh kỹ thuật chạy: Tăng nhịp bước (cadence) thêm 5–7% để giảm lực phản xạ tác động lên khớp bánh chè – đùi.',
    ],
    rehabExercisesEn: [
      'Load management: Cut weekly volume by 30–50% and pause downhill sessions; keep pain during/after activity ≤ 3/10.',
      'Banded Clamshells: 3 sets × 15 reps/side to strengthen gluteus medius and stabilize pelvic alignment.',
      'Single-Leg Glute Bridges: 3 sets × 12 reps/side, keeping the pelvis level without hip drop.',
      'Controlled Step-Downs (15–20 cm step): 3 sets × 10 reps/side, tracking the knee over the second toe.',
      'Gait retraining: Increase running cadence by 5–7% to lower patellofemoral joint reaction forces.',
    ],
    redFlagsVi:
        'Ngừng chạy và đi khám bác sĩ ngay nếu: khớp gối sưng to hoặc nóng đỏ, cảm giác kẹt khớp/khóa khớp (locking) hoặc khuỵu gối mất vững (giving way), nghe tiếng "rắc" lúc chấn thương, hoặc không thể chịu lực lên chân.',
    redFlagsEn:
        'Stop running and seek medical evaluation if you experience visible joint swelling or warmth, mechanical locking or catching, knee buckling/giving way, an audible "pop" at onset, or inability to bear weight.',
    sourceCitation:
        'JOSPT Clinical Practice Guidelines (PFPS, Willy et al. 2019); BJSM Consensus Statement on Patellofemoral Pain',
    hotspotX: 0.34,
    hotspotY: 0.34,
  ),
  RunningInjury(
    id: 'shin',
    bodyPartVi: 'Ống đồng',
    bodyPartEn: 'Shin',
    nameVi: 'Đau xương ống đồng (Shin Splints / Hội chứng căng thẳng chày trong MTSS)',
    nameEn: 'Shin Splints (Medial Tibial Stress Syndrome — MTSS)',
    symptomsVi:
        'Đau lan tỏa dọc theo bờ trong 2/3 dưới xương chày (vùng đau thường dài ≥ 5 cm). Ban đầu đau nhẹ khi mới khởi động, đỡ khi làm nóng rồi đau tăng lại sau chạy; giai đoạn nặng có thể đau âm ỉ cả khi đi bộ.',
    symptomsEn:
        'Diffuse, aching tenderness along the posteromedial border of the distal two-thirds of the tibia (typically ≥ 5 cm span). Early pain may ease after warm-up and return post-run; advanced stages ache even during walking.',
    causesVi:
        'Quá tải lặp lại trên màng xương và xương chày do tăng tốc độ/quãng đường quá nhanh, cơ dép (soleus) và cơ chày sau yếu, giày chạy đã mòn đệm (>600–800 km), hoặc chuyển đột ngột sang mặt đường bê tông cứng.',
    causesEn:
        'Repetitive bone-loading overload from rapid volume/intensity ramps, weak soleus and tibialis posterior muscles, worn-out running shoes (>600–800 km), or sudden transitions to hard concrete surfaces.',
    rehabExercisesVi: [
      'Áp dụng nguyên tắc PEACE & LOVE (BJSM): Bảo vệ vùng đau, tránh thuốc kháng viêm liều cao kéo dài ở giai đoạn đầu để không cản trở quá trình lành mô, và tải lại tăng tiến.',
      'Chuyển sang tập bổ trợ không tác động mạnh (đạp xe, bơi, chạy dưới nước) trong 7–14 ngày đến khi đi bộ hết đau.',
      'Bent-Knee Calf Raises (Kiễng gót gập gối 20°): 3 hiệp × 15 lần để tăng sức bền cơ dép hấp thụ xung lực.',
      'Towel Scrunches & Tibialis Raises (Cuộn khăn ngón chân & nâng mũi chân dựa tường): 3 hiệp × 15 lần.',
      'Quay lại chạy theo phác đồ đi bộ – chạy xen kẽ trên bề mặt êm, chỉ tăng tổng cự ly tối đa 10% mỗi tuần.',
    ],
    rehabExercisesEn: [
      'Follow BJSM PEACE & LOVE: Protect the tibia, avoid prolonged high-dose NSAIDs early if unnecessary, and progress with optimal loading.',
      'Cross-train with low-impact cardio (cycling, swimming, pool running) for 7–14 days until daily walking is pain-free.',
      'Bent-Knee Calf Raises (20° knee flexion): 3 sets × 15 reps to build soleus shock-absorption capacity.',
      'Towel Scrunches & Wall Tibialis Raises: 3 sets × 15 reps to strengthen foot intrinsics and anterior shin.',
      'Return via walk-jog progression on softer surfaces, increasing weekly volume by no more than 10%.',
    ],
    redFlagsVi:
        'Cảnh báo gãy xương do mỏi (Tibial Stress Fracture): Ngừng chạy tuyệt đối và chụp phim/khám chuyên khoa nếu đau khu trú nhói tại MỘT điểm nhỏ (<2 cm) trên xương, đau tăng mạnh khi nhảy lò cò (Hop Test), hoặc đau âm ỉ về đêm khi nghỉ ngơi.',
    redFlagsEn:
        'Tibial Stress Fracture Alert: Stop running immediately and see a physician if pain is sharp and focal (<2 cm pinpoint spot on bone), worsens sharply on a single-leg hop test, or aches at rest/night.',
    sourceCitation:
        'BJSM (Dubois & Esculier 2020 — PEACE & LOVE); ACSM Running-Related Injury Guidelines',
    hotspotX: 0.35,
    hotspotY: 0.58,
  ),
  RunningInjury(
    id: 'ankle',
    bodyPartVi: 'Mắt cá chân',
    bodyPartEn: 'Ankle',
    nameVi: 'Đau / Bong gân mắt cá chân & Viêm gân mác (Ankle Sprain & Peroneal Tendonitis)',
    nameEn: 'Ankle Sprain & Peroneal Tendonitis',
    symptomsVi:
        'Đau nhói hoặc sưng bầm quanh mắt cá ngoài sau khi lật cổ chân (inversion sprain), hoặc đau dọc gân chạy sau mắt cá ngoài khi đẩy mũi chân (viêm gân mác). Thường kèm cảm giác lỏng cổ chân khi chạy đường gồ ghề.',
    symptomsEn:
        'Sharp pain, swelling, or bruising around the lateral malleolus after an inversion roll, or aching along the tendon behind the outer ankle during push-off (peroneal tendonitis). Often accompanied by ankle instability on uneven ground.',
    causesVi:
        'Tiền sử bong gân chưa phục hồi cảm thụ bản thể (proprioception), chạy trail hoặc vỉa hè mấp mô khi mệt mỏi, giày có đế quá cao/hẹp dễ lật, hoặc cơ mác và cơ hông yếu.',
    causesEn:
        'Incomplete proprioceptive rehab after prior sprains, fatigued running on trails or uneven sidewalks, unstable/high-stack footwear, or weakness in peroneal and lateral hip stabilizers.',
    rehabExercisesVi: [
      'Ankle Alphabet (Vẽ bảng chữ cái bằng mũi chân): 2 lượt/ngày trong giai đoạn sớm để phục hồi biên độ khớp nhẹ nhàng.',
      'Kháng lực 4 hướng với dây đàn hồi (đặc biệt động tác nghiêng ngoài bàn chân — Eversion): 3 hiệp × 15 lần.',
      'Single-Leg Balance (Đứng thăng bằng 1 chân): 3 × 30–45 giây; nâng độ khó bằng cách nhắm mắt hoặc đứng trên thảm mềm.',
      'Calf Raise có kiểm soát (lên 2 chân, hạ chậm 1 chân trong 3 giây): 3 hiệp × 12 lần.',
      'Khởi động xoay khớp cổ chân và chạy bước nhỏ trước khi quay lại địa hình trail hoặc tốc độ cao.',
    ],
    rehabExercisesEn: [
      'Ankle Alphabet mobility drills: 2 rounds/day early on to gently restore pain-free range of motion.',
      '4-Way Resistance Band strengthening (emphasizing controlled eversion): 3 sets × 15 reps.',
      'Single-Leg Balance proprioception: 3 × 30–45 seconds; progress to eyes closed or an unstable pad.',
      'Controlled Eccentric Heel Lowers (rise on 2 feet, lower on 1 foot over 3 seconds): 3 sets × 12 reps.',
      'Perform dynamic ankle warm-ups and short strides before returning to trails or speed workouts.',
    ],
    redFlagsVi:
        'Áp dụng Quy tắc Ottawa cho mắt cá: Đi khám và chụp X-quang ngay nếu không thể bước đi 4 bước chịu lực, ấn đau chói trực tiếp trên bờ sau xương mắt cá ngoài/trong hoặc nền xương bàn ngón út, hay biến dạng khớp rõ.',
    redFlagsEn:
        'Ottawa Ankle Rules: Seek urgent medical/X-ray evaluation if you cannot bear weight for 4 steps, have bony tenderness over the posterior malleoli or base of the 5th metatarsal, or notice visible deformity.',
    sourceCitation:
        'JOSPT Ankle Stability & Movement Coordination Impairments CPG (Martin et al. 2021); Mayo Clinic Sports Medicine',
    hotspotX: 0.72,
    hotspotY: 0.84,
  ),
  RunningInjury(
    id: 'plantar',
    bodyPartVi: 'Gan bàn chân',
    bodyPartEn: 'Plantar Arch',
    nameVi: 'Viêm cân gan chân (Plantar Fasciitis)',
    nameEn: 'Plantar Fasciitis (Heel & Arch Pain)',
    symptomsVi:
        'Đau nhói như kim châm ở mặt dưới gót chân hoặc dọc vòm bàn chân, đặc biệt rõ rệt trong vài bước đầu tiên khi bước xuống giường buổi sáng ("first-step pain") hoặc sau khi ngồi lâu đứng dậy.',
    symptomsEn:
        'Sharp, stabbing pain at the bottom of the heel or along the plantar arch, classically worst during the first steps out of bed in the morning ("first-step pain") or after periods of sitting.',
    causesVi:
        'Cơ bắp chân và gân Achilles căng cứng làm tăng lực kéo lên cân gan chân, yếu cơ nội tại bàn chân, tăng khối lượng chạy đột ngột, đi chân trần lâu trên nền gạch cứng, hoặc giày thiếu hỗ trợ vòm phù hợp.',
    causesEn:
        'Tight gastrocnemius/soleus and Achilles complex increasing plantar tension, weak intrinsic foot muscles, abrupt mileage spikes, prolonged barefoot walking on hard floors, or inadequate shoe support.',
    rehabExercisesVi: [
      'Kéo giãn cân gan chân trước khi bước xuống giường: Kéo nhẹ các ngón chân về phía ống đồng giữ 30 giây × 3 lần.',
      'Rathleff High-Load Strength Training: Kiễng gót 1 chân với khăn cuộn kê dưới ngón cái (3 giây lên – giữ 2 giây – 3 giây xuống), 3 hiệp × 12 lần cách ngày.',
      'Lăn bóng massage mềm hoặc chai nước lạnh dưới lòng bàn chân 2–3 phút sau chạy để giảm căng cơ.',
      'Kéo giãn bắp chân (thẳng gối & gập gối dựa tường): Giữ 30 giây × 3 lần mỗi chân.',
      'Mang dép có đệm êm trong nhà, tránh đi chân trần trên sàn cứng trong giai đoạn đang viêm đau.',
    ],
    rehabExercisesEn: [
      'Pre-standing Plantar Fascia Stretch: Gently dorsiflex the toes toward the shin for 30 seconds × 3 reps before getting out of bed.',
      'Rathleff High-Load Strength Protocol: Single-leg heel raises with a rolled towel under the toes (3s up, 2s hold, 3s down), 3 sets × 12 reps every other day.',
      'Plantar rolling: Roll a frozen water bottle or soft massage ball under the arch for 2–3 minutes post-activity.',
      'Wall Calf Stretches (both straight-knee gastrocnemius and bent-knee soleus): 30 seconds × 3 reps/side.',
      'Wear cushioned supportive footwear indoors and avoid walking barefoot on hard floors during flare-ups.',
    ],
    redFlagsVi:
        'Đi khám chuyên khoa nếu có tê bì, châm chích lan xuống ngón chân (nghi ngờ chèn ép thần kinh/hội chứng ống cổ chân), đau gót dữ dội đột ngột kèm bầm tím (nguy cơ đứt cân gan chân), hoặc đau kéo dài >6 tuần không cải thiện.',
    redFlagsEn:
        'Seek medical care if you have numbness or tingling radiating into the toes (possible tarsal tunnel/nerve entrapment), sudden severe heel pain with bruising (possible fascia rupture), or pain persisting >6 weeks without improvement.',
    sourceCitation:
        'JOSPT Heel Pain — Plantar Fasciitis CPG Revision (Koc et al. 2023); Harvard Health Publishing',
    hotspotX: 0.30,
    hotspotY: 0.90,
  ),
  RunningInjury(
    id: 'achilles',
    bodyPartVi: 'Gân Achilles',
    bodyPartEn: 'Achilles',
    nameVi: 'Viêm / Bệnh lý gân Achilles (Achilles Tendinopathy — Phác đồ Alfredson)',
    nameEn: 'Achilles Tendinopathy (Alfredson Eccentric Protocol)',
    symptomsVi:
        'Cứng và đau gân gót (thường cách xương gót 2–6 cm) vào buổi sáng khi mới thức dậy. Đau xuất hiện lúc bắt đầu chạy, dịu bớt khi nóng máy rồi đau âm ỉ và cứng rõ hơn sau buổi tập.',
    symptomsEn:
        'Morning stiffness and tenderness along the Achilles tendon (typically 2–6 cm above the heel bone). Pain often appears at run onset, warms up during the run, and stiffens/aches afterward.',
    causesVi:
        'Chuyển đổi đột ngột sang giày drop thấp (zero/low-drop) hoặc chạy tốc độ/leo dốc nhiều, giảm sức mạnh chịu tải ly tâm của phức hợp bắp chân – gân Achilles, và thiếu thời gian phục hồi giữa các buổi chạy nặng.',
    causesEn:
        'Sudden switch to low/zero-drop shoes, abrupt increases in hill or speed sessions, insufficient eccentric load tolerance of the calf–Achilles unit, and inadequate recovery between hard runs.',
    rehabExercisesVi: [
      'Phác đồ ly tâm Alfredson (nếu đau giữa thân gân): Đứng mũi chân trên bậc thang, nhón lên bằng 2 chân rồi hạ gót thật chậm bằng 1 chân đau (3 giây) xuống dưới mép bậc; 3 hiệp × 15 lần (thẳng gối & gập gối).',
      'Lưu ý biến thể đau điểm bám gót (Insertional): Chỉ hạ gót đến mặt phẳng ngang (không hạ quá sâu dưới bậc) để tránh ép gân vào xương gót.',
      'Isometric Calf Hold (Giữ tĩnh kiễng gót 45 giây × 4–5 hiệp) trước buổi tập để giảm đau cấp tính.',
      'Tạm thời sử dụng miếng đệm nâng gót (heel lift 6–10 mm) hoặc giày có drop 8–10 mm để giảm lực kéo căng gân.',
      'Theo dõi độ cứng buổi sáng hôm sau: Nếu cứng/đau tăng rõ sau 24 giờ, cần giảm cường độ buổi tập kế tiếp.',
    ],
    rehabExercisesEn: [
      'Alfredson Eccentric Protocol (mid-portion): Stand on a step edge, rise on both feet, and slowly lower the affected heel over 3 seconds below step level; 3 sets × 15 reps (straight-knee & bent-knee).',
      'Insertional modification: If pain is right at the heel bone attachment, lower only to floor level (avoid dropping below horizontal) to prevent tendon compression.',
      'Isometric Calf Holds (45 seconds × 4–5 sets) prior to activity for short-term analgesic relief.',
      'Temporarily use a 6–10 mm heel lift or higher-drop shoes (8–10 mm) to reduce Achilles tensile strain.',
      'Monitor 24-hour morning stiffness: If next-morning stiffness increases noticeably, scale back load at the next session.',
    ],
    redFlagsVi:
        'CẤP CỨU CHẤN THƯƠNG: Ngừng vận động tuyệt đối và đến bệnh viện ngay nếu nghe tiếng "bốp" như bị đá vào sau gót chân, sờ thấy hõm khuyết trên gân, sưng bầm nhanh, hoặc hoàn toàn không thể nhón gót (nguy cơ đứt gân Achilles).',
    redFlagsEn:
        'URGENT EVALUATION: Stop immediately and go to urgent care if you felt or heard a sudden "pop" or sensation of being kicked in the back of the heel, feel a palpable gap in the tendon, develop rapid bruising, or cannot perform a heel raise (suspected Achilles rupture).',
    sourceCitation:
        'BJSM Tendinopathy Consensus (Silbernagel et al.); JOSPT Achilles Pain, Stiffness & Muscle Power Deficits CPG',
    hotspotX: 0.66,
    hotspotY: 0.72,
  ),
];
