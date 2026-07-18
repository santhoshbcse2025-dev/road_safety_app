// ════════════════════════════════════════════════════════════════════════
// 🧠 SMART OFFLINE CHATBOT SERVICE
//
// 100% offline — no internet, no API key, no server required.
// Works the moment the user installs the app, even in airplane mode.
//
// HOW IT WORKS:
//   Instead of exact keyword matching, every user message is scored
//   against every intent using token overlap + synonym expansion.
//   The intent with the highest score wins. This means natural phrasing
//   like "how much do i pay if caught without helmet" correctly maps
//   to the HELMET intent without needing that exact phrase in the KB.
//
// ARCHITECTURE:
//   1. _Intent  — a topic with trigger words + a rich response
//   2. _synonyms — word → canonical form (e.g. "bike" → "two wheeler")
//   3. _score() — counts how many tokens in the query match an intent
//   4. _contextSlot — remembers the last topic for follow-up questions
//   5. _smallTalk — greetings / thanks handled separately
// ════════════════════════════════════════════════════════════════════════

class ChatbotService {
  // Whether the last reply came from the "AI" layer (always false here
  // since we're fully offline, but kept so the screen code compiles
  // without changes).
  bool get lastReplyWasOnline => false;

  // Remembers the last matched intent for follow-up handling
  String? _contextSlot;
  int _defaultIndex = 0;

  // ════════════════════════════════════════════════════════════════════════
  // 🔤 SYNONYM TABLE
  // ════════════════════════════════════════════════════════════════════════
  static const Map<String, String> _synonyms = {
    'bike': 'two wheeler',
    'motorcycle': 'two wheeler',
    'scooter': 'two wheeler',
    'moped': 'two wheeler',
    'scooty': 'two wheeler',
    'motorbike': 'two wheeler',
    'car': 'four wheeler',
    'vehicle': 'four wheeler',
    'auto': 'autorickshaw',
    'rick': 'autorickshaw',
    'lorry': 'truck',
    'van': 'truck',
    'caught': 'fine',
    'penalty': 'fine',
    'penalised': 'fine',
    'penalized': 'fine',
    'punish': 'fine',
    'punishment': 'fine',
    'charged': 'fine',
    'pay': 'fine',
    'challan': 'fine',
    'papers': 'documents',
    'docs': 'documents',
    'rc': 'registration',
    'dl': 'licence',
    'license': 'licence',
    'permit': 'licence',
    'drunk': 'alcohol',
    'drinking': 'alcohol',
    'booze': 'alcohol',
    'intoxicated': 'alcohol',
    'drunken': 'alcohol',
    'dui': 'alcohol',
    'dwi': 'alcohol',
    'mobile': 'phone',
    'cell': 'phone',
    'smartphone': 'phone',
    'calling': 'phone',
    'texting': 'phone',
    'fast': 'speed',
    'slow': 'speed',
    'limit': 'speed',
    'overspeeding': 'speed',
    'speeding': 'speed',
    'rash': 'dangerous',
    'rashly': 'dangerous',
    'helmet': 'helmet',
    'headgear': 'helmet',
    'seatbelt': 'seat belt',
    'belt': 'seat belt',
    'buckle': 'seat belt',
    'echallan': 'challan',
    'e-challan': 'challan',
    'parivahan': 'challan',
    'digilocker': 'documents',
    'puc': 'pollution',
    'emission': 'pollution',
    'policy': 'insurance',
    'ambulance': 'emergency vehicle',
    'fire engine': 'emergency vehicle',
    'firetruck': 'emergency vehicle',
    'signal': 'traffic signal',
    'light': 'traffic signal',
    'zebra': 'pedestrian',
    'crossing': 'pedestrian',
    'footpath': 'pedestrian',
    'pavement': 'pedestrian',
  };

  // ════════════════════════════════════════════════════════════════════════
  // 📚 INTENT KNOWLEDGE BASE
  // ════════════════════════════════════════════════════════════════════════
  static const List<_Intent> _intents = [
    _Intent(
      id: 'speed',
      triggers: [
        'speed', 'limit', 'fast', 'slow', 'kmh', 'km/h', 'kilometre',
        'kilometer', 'overspeeding', 'speeding', 'expressway', 'highway speed',
        'national highway', 'state highway', 'city road', 'urban'
      ],
      response:
      '🚗 Speed limits in Tamil Nadu:\n'
          '• City/Urban roads: 50 km/h\n'
          '• State highways: 70 km/h\n'
          '• National highways: 100 km/h\n'
          '• Expressways (Chennai–Bengaluru etc.): 120 km/h\n'
          '• School / Hospital zones: 25–30 km/h\n\n'
          'Overspeeding fine: ₹1,000 (first offence), ₹2,000 (repeat).\n'
          'Always follow posted signs — they override the general limits!',
    ),
    _Intent(
      id: 'helmet',
      triggers: [
        'helmet', 'headgear', 'two wheeler', 'rider', 'pillion',
        'isi mark', 'bis certified', 'head protection', 'crash helmet',
        'protective gear', 'biker', 'motorcyclist', 'children helmet',
        'child helmet', 'kid helmet'
      ],
      response:
      '🪖 Helmet rules in Tamil Nadu:\n'
          '• Mandatory for BOTH rider AND pillion passenger\n'
          '• Must be BIS-certified (ISI mark)\n'
          '• Fine for not wearing: ₹1,000\n'
          '• Children above 4 years on bikes must also wear helmets\n'
          '• Repeated offence can lead to licence suspension\n\n'
          'Always wear a proper helmet — it reduces fatal head injury risk by 70%!',
    ),
    _Intent(
      id: 'seat_belt',
      triggers: [
        'seat belt', 'seatbelt', 'belt', 'buckle', 'four wheeler',
        'car safety', 'rear seat', 'passenger safety', 'child seat',
        'car seat', 'airbag', 'air bag'
      ],
      response:
      '🔒 Seat belt rules in Tamil Nadu:\n'
          '• Mandatory for ALL occupants — front AND rear seats\n'
          '• Fine: ₹1,000 (applies to every unbelted passenger)\n'
          '• Children under 4 must use an approved child car seat\n'
          '• Children under 12 should NOT sit in the front seat\n'
          '• Airbags are NOT a substitute for seat belts — use both!\n\n'
          'Wearing a seat belt reduces fatality risk by 45%.',
    ),
    _Intent(
      id: 'drunk_driving',
      triggers: [
        'alcohol', 'drunk', 'drink', 'drunken', 'booze', 'beer', 'wine',
        'whiskey', 'dui', 'dwi', 'intoxicated', 'drug', 'drugs',
        'narcotics', 'bac', 'blood alcohol', 'breathalyzer', 'breath test'
      ],
      response:
      '🍺 Drunk / Drug driving rules in Tamil Nadu:\n'
          '• Legal BAC limit: 30 mg alcohol per 100 ml blood\n'
          '• Zero tolerance for drivers under 18\n'
          '• First offence: ₹10,000 fine + up to 6 months imprisonment\n'
          '• Repeat offence: ₹15,000 + up to 2 years imprisonment\n'
          '• Licence is cancelled/suspended\n'
          '• Drug driving treated identically to drunk driving\n\n'
          'If you drink, take a cab. No destination is worth your life!',
    ),
    _Intent(
      id: 'phone',
      triggers: [
        'phone', 'mobile', 'cell', 'calling', 'texting', 'whatsapp',
        'message', 'browsing', 'scrolling', 'distracted', 'distraction',
        'bluetooth', 'hands free', 'earphone', 'headphone'
      ],
      response:
      '📱 Mobile phone rules while driving in Tamil Nadu:\n'
          '• Using a phone while driving: ₹5,000 fine\n'
          '• Includes calling, texting, browsing, and using any app\n'
          '• Hands-free / Bluetooth calling is permitted\n'
          '• Pull over safely if you must take an urgent call\n\n'
          'One second of distraction at 60 km/h = 17 metres blind.\n'
          'No call is worth an accident!',
    ),
    _Intent(
      id: 'documents',
      triggers: [
        'documents', 'papers', 'licence', 'registration', 'insurance',
        'pollution', 'puc', 'rc book', 'dl', 'driving licence',
        'digilocker', 'digital', 'mparivahan', 'required documents',
        'carry documents', 'what to carry', 'fitness certificate'
      ],
      response:
      '📄 Documents required while driving in Tamil Nadu:\n'
          '1. Driving Licence (DL)\n'
          '2. Vehicle Registration Certificate (RC)\n'
          '3. Valid Insurance Certificate\n'
          '4. Pollution Under Control (PUC) Certificate\n'
          '5. Fitness Certificate (commercial vehicles only)\n\n'
          '📲 DigiLocker & mParivahan digital copies are legally accepted!\n'
          'Download DigiLocker from your app store — no physical copies needed.',
    ),
    _Intent(
      id: 'driving_licence',
      triggers: [
        'driving licence', 'driving license', 'get licence', 'apply licence',
        'learner licence', 'learner license', 'll', 'rto', 'driving test',
        'licence age', 'minimum age', 'without licence', 'no licence',
        'unlicensed', 'minor driving', 'underage'
      ],
      response:
      '🪪 Driving Licence info in Tamil Nadu:\n'
          '• Apply online at parivahan.gov.in or visit your nearest RTO\n'
          '• Step 1: Learner\'s Licence (valid 6 months)\n'
          '• Step 2: Driving test → Permanent Licence\n'
          '• Minimum age: 18 years (cars/bikes), 20 years (transport)\n'
          '• Gearless bikes ≤50cc: 16 years minimum\n\n'
          '⚠️ Driving without a licence: ₹5,000 fine + possible vehicle seizure.\n'
          '⚠️ Minor driving: ₹25,000 fine on guardian + RC cancelled 1 year.',
    ),
    _Intent(
      id: 'insurance',
      triggers: [
        'insurance', 'policy', 'third party', 'comprehensive', 'insure',
        'coverage', 'cover', 'claim', 'premium', 'expired insurance',
        'no insurance', 'without insurance'
      ],
      response:
      '🛡️ Vehicle Insurance rules in Tamil Nadu:\n'
          '• Third-party insurance is mandatory by law for ALL vehicles\n'
          '• First offence (no insurance): ₹2,000 fine\n'
          '• Repeat offence: ₹4,000 or up to 3 months imprisonment\n'
          '• Comprehensive insurance is highly recommended\n'
          '• Renew before expiry — lapsed policies = no insurance\n\n'
          'Check your policy expiry in your DigiLocker or insurer\'s app.',
    ),
    _Intent(
      id: 'puc',
      triggers: [
        'puc', 'pollution', 'emission', 'smoke', 'exhaust',
        'pollution certificate', 'pollution test', 'bs6', 'bs-vi',
        'petrol vehicle', 'diesel vehicle', 'ev puc', 'electric puc'
      ],
      response:
      '💨 PUC (Pollution Under Control) Certificate in Tamil Nadu:\n'
          '• Mandatory for all petrol and diesel vehicles\n'
          '• Fine for no PUC: ₹1,000 (first), ₹2,000 (repeat)\n'
          '• Validity: Petrol → 6 months | Diesel → 3 months | BS-VI → 1 year\n'
          '• Available at petrol stations and authorised emission test centres\n'
          '• Electric vehicles are EXEMPT from PUC requirements\n\n'
          'Get your PUC renewed before it lapses — it\'s quick and costs ~₹80.',
    ),
    _Intent(
      id: 'traffic_signal',
      triggers: [
        'traffic signal', 'red light', 'green light', 'yellow light',
        'signal', 'jump signal', 'jump red', 'traffic light',
        'flashing', 'amber light', 'stop line'
      ],
      response:
      '🚦 Traffic signal rules in Tamil Nadu:\n'
          '• 🔴 Red — Stop completely behind the stop line\n'
          '• 🟡 Yellow — Slow down, prepare to stop\n'
          '• 🟢 Green — Proceed with caution\n'
          '• Flashing Red — Treat as STOP sign\n'
          '• Flashing Yellow — Slow down and proceed carefully\n\n'
          '⚠️ Jumping a red light: ₹1,000 (first), ₹5,000 (repeat)\n'
          'Possible licence suspension for repeated violations.',
    ),
    _Intent(
      id: 'emergency',
      triggers: [
        'emergency', 'helpline', 'contact', 'number',
        'police', 'ambulance', 'fire', '112', '100', '108', '101',
        '1033', 'road safety helpline', 'women helpline', 'sos',
        'accident help', 'breakdown help'
      ],
      response:
      '🆘 Emergency contacts in Tamil Nadu:\n'
          '• All emergencies (one number): 112\n'
          '• Police: 100\n'
          '• Ambulance (free): 108\n'
          '• Fire: 101\n'
          '• TN Road Safety Helpline: 1033\n'
          '• Women\'s Helpline: 181\n'
          '• Chennai Traffic Police: 044-28447777\n\n'
          '📱 Save 112 and 108 in your phone right now!',
    ),
    _Intent(
      id: 'accident',
      triggers: [
        'accident', 'crash', 'collision', 'hit', 'knocked', 'injured',
        'injury', 'victim', 'good samaritan', 'bystander', 'witness',
        'what to do', 'help accident', 'fir', 'report accident'
      ],
      response:
      '🆘 Steps to follow in a road accident in Tamil Nadu:\n'
          '1. Call 112 (all emergencies) immediately\n'
          '2. Call ambulance: 108\n'
          '3. Inform police: 100\n'
          '4. Do NOT move critically injured persons unnecessarily\n'
          '5. Note vehicle numbers and witness details\n'
          '6. Take photos of the scene if safe to do so\n\n'
          '🤝 Good Samaritan Law: If you help an accident victim, you are\n'
          '   legally PROTECTED — police cannot detain or harass you.',
    ),
    _Intent(
      id: 'parking',
      triggers: [
        'parking', 'park', 'no parking', 'tow', 'towed', 'impound',
        'wrong parking', 'illegal parking', 'footpath parking',
        'bus stop parking', 'fire hydrant'
      ],
      response:
      '🅿️ Parking rules in Tamil Nadu:\n'
          '• No parking near junctions, bus stops, or fire hydrants\n'
          '• No parking on footpaths, cycle tracks, or medians\n'
          '• Wrong parking fine: ₹500–₹2,000\n'
          '• Vehicle may be towed — retrieval charges ₹500–₹1,000\n'
          '• Pay-and-park zones must be used in city areas\n\n'
          'If your vehicle is towed, collect it from the nearest police\n'
          'station or municipal towing yard with your RC and ID.',
    ),
    _Intent(
      id: 'lane',
      triggers: [
        'lane', 'lane discipline', 'overtake', 'overtaking', 'right side',
        'left side', 'wrong lane', 'cut lane', 'change lane', 'straddle',
        'indicator', 'turn signal', 'blinker', 'signal before'
      ],
      response:
      '🛣️ Lane & overtaking rules in Tamil Nadu:\n'
          '• Always keep LEFT unless overtaking\n'
          '• Heavy vehicles must use the leftmost lane\n'
          '• Overtake ONLY from the RIGHT side\n'
          '• Never overtake on curves, hills, junctions, or zebra crossings\n'
          '• Use indicators at least 30m before turning (100m on highways)\n'
          '• Fine for wrong lane / dangerous overtaking: ₹500–₹5,000\n\n'
          'Use your indicators every time — it\'s the simplest life-saving habit!',
    ),
    _Intent(
      id: 'two_wheeler',
      triggers: [
        'two wheeler', 'bike', 'motorcycle', 'scooter', 'scooty',
        'pillion', 'triple riding', 'three people', 'headlight bike',
        'day riding', 'daytime headlight', 'stunt', 'wheelie'
      ],
      response:
      '🏍️ Two-wheeler rules in Tamil Nadu:\n'
          '• Helmet mandatory for rider AND pillion (BIS-certified)\n'
          '• Maximum 2 persons — triple riding fine: ₹1,000\n'
          '• Headlights must be ON always — day AND night\n'
          '• No mobile phone use while riding: ₹5,000 fine\n'
          '• No stunts or racing on public roads: ₹5,000 + vehicle seizure\n'
          '• Carry DL, RC, Insurance, PUC at all times\n\n'
          'High-beam in traffic: ₹500 fine. Always use low beam in city.',
    ),
    _Intent(
      id: 'pedestrian',
      triggers: [
        'pedestrian', 'zebra crossing', 'crossing', 'footpath', 'walk',
        'jaywalking', 'cross road', 'road crossing', 'stop for pedestrian',
        'right of way pedestrian'
      ],
      response:
      '🦓 Pedestrian & zebra crossing rules in Tamil Nadu:\n'
          '• Drivers MUST stop for pedestrians at zebra crossings\n'
          '• Do NOT stop your vehicle ON the zebra crossing\n'
          '• Fine for blocking a crossing: ₹500\n'
          '• Driving on footpaths: ₹500–₹2,000 + possible seizure\n'
          '• Pedestrians: always use footpaths and cross at marked crossings\n\n'
          'Pedestrians always have the right of way at zebra crossings!',
    ),
    _Intent(
      id: 'emergency_vehicle',
      triggers: [
        'ambulance', 'fire engine', 'fire truck', 'police vehicle',
        'siren', 'give way', 'right of way', 'emergency vehicle',
        'follow ambulance', 'block ambulance'
      ],
      response:
      '🚑 Emergency vehicle rules in Tamil Nadu:\n'
          '• ALL vehicles must give way to ambulances, fire engines, and police\n'
          '• Fine for NOT giving way: ₹10,000\n'
          '• Move to the LEFT and stop when you hear a siren\n'
          '• Never follow behind an ambulance to bypass traffic — illegal!\n\n'
          'Giving way to an ambulance can literally save someone\'s life.',
    ),
    _Intent(
      id: 'fines_summary',
      triggers: [
        'all fines', 'list of fines', 'fine list', 'how much fine',
        'total fine', 'challan', 'e-challan', 'echallan', 'pay fine',
        'check challan', 'pending challan', 'traffic fine'
      ],
      response:
      '💰 Common traffic fines in Tamil Nadu (MV Act 2019):\n'
          '• No helmet: ₹1,000\n'
          '• No seat belt: ₹1,000\n'
          '• Drunk driving: ₹10,000 + imprisonment\n'
          '• Overspeeding: ₹1,000–₹2,000\n'
          '• Red light jump: ₹1,000–₹5,000\n'
          '• No licence: ₹5,000\n'
          '• No insurance: ₹2,000\n'
          '• Mobile phone use: ₹5,000\n'
          '• Triple riding: ₹1,000\n'
          '• Not giving way to ambulance: ₹10,000\n'
          '• Overloading: ₹20,000+\n\n'
          '📱 Check/pay e-challans: echallan.parivahan.gov.in\n'
          '   or via the mParivahan app',
    ),
    _Intent(
      id: 'night_driving',
      triggers: [
        'night', 'dark', 'night driving', 'night road', 'driving at night',
        'headlight', 'high beam', 'low beam', 'dim light', 'bright light',
        'fog light', 'visibility'
      ],
      response:
      '🌙 Night driving safety in Tamil Nadu:\n'
          '• Use headlights always — NOT high beam in traffic (₹500 fine)\n'
          '• Reduce speed — reaction time is longer at night\n'
          '• Be extra cautious on unlit rural and ghat roads\n'
          '• Watch for animals crossing, especially on highways\n'
          '• Carry reflective triangles for emergencies\n'
          '• Two-wheelers: headlights must be on 24/7 by law\n\n'
          'Avoid driving between 1 AM–5 AM — fatigue peaks during these hours.',
    ),
    _Intent(
      id: 'fatigue',
      triggers: [
        'fatigue', 'tired', 'drowsy', 'sleepy', 'fatigued', 'exhausted',
        'long drive', 'long trip', 'break', 'rest', 'yawning', 'dozing'
      ],
      response:
      '😴 Fatigue & drowsy driving in Tamil Nadu:\n'
          '• Just as dangerous as drunk driving\n'
          '• Take a 15-minute break every 2 hours on long drives\n'
          '• Avoid driving between 1 AM–5 AM (fatigue peaks)\n'
          '• Commercial drivers: legally limited to 8 hours/day driving\n'
          '• Warning signs: yawning, heavy eyelids, drifting out of lane\n\n'
          '🛑 If you feel sleepy — PULL OVER immediately!',
    ),
    _Intent(
      id: 'road_rage',
      triggers: [
        'road rage', 'angry', 'aggression', 'aggressive', 'tailgate',
        'excessive honk', 'fight', 'argument', 'threatening', 'abuse',
        'assault', 'confrontation'
      ],
      response:
      '😡 Road rage rules in Tamil Nadu:\n'
          '• Aggressive driving fine: ₹1,000–₹5,000\n'
          '• Physical assault on road users: criminal case under IPC\n'
          '• Threatening behaviour: licence suspension\n'
          '• Causing injury/death: imprisonment + heavy fines\n\n'
          'Stay calm — no argument is worth your freedom.\n'
          'Report serious road rage to police: 100',
    ),
    _Intent(
      id: 'ev',
      triggers: [
        'electric', 'ev', 'electric vehicle', 'electric bike', 'e-bike',
        'e bike', 'electric scooter', 'green plate', 'charging',
        'ola electric', 'ather', 'electric car', 'battery vehicle'
      ],
      response:
      '⚡ Electric Vehicle (EV) rules in Tamil Nadu:\n'
          '• Green number plates are mandatory for all EVs\n'
          '• No PUC (emission) certificate required\n'
          '• EV two-wheelers under 250W and 25 km/h: no licence needed\n'
          '• TN EV Policy 2023 offers subsidies for EV purchases\n'
          '• Follow all standard traffic rules — same fines apply\n\n'
          'EVs still need valid insurance and registration (RC).',
    ),
    _Intent(
      id: 'honking',
      triggers: [
        'horn', 'honk', 'honking', 'noise', 'loud horn', 'air horn',
        'silent zone', 'hospital zone', 'school zone', 'no horn zone'
      ],
      response:
      '📯 Honking rules in Tamil Nadu:\n'
          '• No honking near hospitals, schools, and courts\n'
          '• Air horns are BANNED on all vehicles\n'
          '• Unnecessary honking fine: ₹1,000\n'
          '• Chennai has many designated silent zones\n\n'
          'Use your horn ONLY when necessary for safety.',
    ),
    _Intent(
      id: 'road_safety',
      triggers: [
        'road safety', 'safe driving', 'safety tips', 'drive safe',
        'tips', 'advice', 'how to drive', 'precaution',
        'careful driving', 'defensive driving'
      ],
      response:
      '🛡️ Top road safety tips for Tamil Nadu:\n'
          '1. Always wear helmet/seat belt — no exceptions\n'
          '2. Never drink or take drugs before driving\n'
          '3. Follow speed limits and posted signs\n'
          '4. No mobile phone — pull over to use it\n'
          '5. Use indicators every time you turn or change lanes\n'
          '6. Give way to emergency vehicles immediately\n'
          '7. Take a break every 2 hours on long trips\n'
          '8. Keep safe following distance (3-second rule)\n'
          '9. Carry all valid documents always\n'
          '10. Drive defensively — expect the unexpected',
    ),
  ];

  // ════════════════════════════════════════════════════════════════════════
  // 💬 SMALL TALK
  // ════════════════════════════════════════════════════════════════════════
  static const Map<String, String> _smallTalk = {
    'hello': 'Vanakkam! 👋 I\'m your Tamil Nadu Road Safety Assistant.\nAsk me anything about TN traffic rules, fines, or emergency contacts!',
    'hi': 'Vanakkam! 👋 How can I help you drive safely today?',
    'hey': 'Hey there! Vanakkam! 😊 Ask me anything about Tamil Nadu road safety.',
    'good morning': 'Good morning! 🌅 Drive safe today. How can I help?',
    'good afternoon': 'Good afternoon! ☀️ How can I assist you with road safety?',
    'good evening': 'Good evening! 🌆 Stay safe on the roads!',
    'good night': 'Good night! 🌙 Rest well and drive safely tomorrow. Vanakkam!',
    'vanakkam': 'Vanakkam! 🙏 How can I help you today?',
    'thank you': 'You\'re welcome! 😊 Stay safe on the roads!',
    'thanks': 'Happy to help! 😊 Drive safely. Vanakkam! 🙏',
    'ok': 'Great! 😊 Any other road safety questions?',
    'okay': 'Got it! 😊 Anything else I can help with?',
    'bye': 'Goodbye! 👋 Drive safe and follow traffic rules. Vanakkam! 🙏',
    'goodbye': 'Take care and drive safe! 👋 Vanakkam! 🙏',
    'who are you': 'I\'m the Arizo Road Safety AI — your offline Tamil Nadu traffic expert. 🚗\nNo internet needed! Ask me anything about TN road rules.',
    'what can you do': 'I can answer questions about TN traffic rules, fines, speed limits, helmet laws, documents, emergency contacts and more — all offline! Type "help" for topics.',
    'help': '🤖 I can help you with:\n'
        '• 🚗 Speed limits & traffic rules\n'
        '• 🪖 Helmet & seat belt laws\n'
        '• 🍺 Drunk driving penalties\n'
        '• 📱 Mobile phone rules\n'
        '• 📄 Required documents\n'
        '• 🅿️ Parking rules\n'
        '• 🚦 Traffic signals\n'
        '• 🆘 Emergency contacts\n'
        '• 💰 Traffic fines\n'
        '• 🏍️ Two-wheeler rules\n'
        '• ⚡ Electric vehicle info\n'
        '• 😴 Fatigue & night driving\n\n'
        'Just type your question naturally — I\'ll understand!',
  };

  // ════════════════════════════════════════════════════════════════════════
  // 🚀 MAIN ENTRY POINT
  // ════════════════════════════════════════════════════════════════════════
  Future<String> sendMessage(String userMessage) async {
    await Future.delayed(const Duration(milliseconds: 350));

    final normalised = _normalise(userMessage);

    final smallTalkReply = _checkSmallTalk(normalised);
    if (smallTalkReply != null) return smallTalkReply;

    final contextReply = _handleContext(normalised);
    if (contextReply != null) return contextReply;

    return _matchIntent(normalised);
  }

  // ════════════════════════════════════════════════════════════════════════
  // 🔧 TEXT NORMALISATION
  // ════════════════════════════════════════════════════════════════════════
  String _normalise(String input) {
    var text = input.toLowerCase().trim();
    text = text.replaceAll(RegExp(r'[^\w\s]'), ' ');

    final sortedSynonyms = _synonyms.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final syn in sortedSynonyms) {
      if (text.contains(syn)) {
        text = text.replaceAll(syn, _synonyms[syn]!);
      }
    }

    return text;
  }

  // ════════════════════════════════════════════════════════════════════════
  // 💬 SMALL TALK MATCHER
  // ════════════════════════════════════════════════════════════════════════
  String? _checkSmallTalk(String normalised) {
    if (_smallTalk.containsKey(normalised.trim())) {
      return _smallTalk[normalised.trim()];
    }
    for (final entry in _smallTalk.entries) {
      if (normalised.trim() == entry.key ||
          (normalised.split(' ').length <= 3 &&
              normalised.contains(entry.key))) {
        return entry.value;
      }
    }
    return null;
  }

  // ════════════════════════════════════════════════════════════════════════
  // 🔗 CONTEXT HANDLER — handles short follow-up questions
  // ════════════════════════════════════════════════════════════════════════
  String? _handleContext(String normalised) {
    if (_contextSlot == null) return null;

    final followUpWords = [
      'fine', 'penalty', 'how much', 'amount', 'what is it',
      'tell me more', 'more', 'explain', 'elaborate', 'detail',
      'what else', 'anything else'
    ];

    final hasFollowUp = followUpWords.any((w) => normalised.contains(w));

    if (hasFollowUp && normalised.split(' ').length <= 6) {
      final intent = _intents.firstWhere(
            (i) => i.id == _contextSlot,
        orElse: () => _intents.first,
      );
      return '${intent.response}\n\n💡 Ask me another question or type "help" for topics!';
    }

    return null;
  }

  // ════════════════════════════════════════════════════════════════════════
  // 🎯 INTENT SCORER
  // ════════════════════════════════════════════════════════════════════════
  String _matchIntent(String normalised) {
    final queryTokens =
    normalised.split(' ').where((t) => t.length > 2).toSet();

    int bestScore = 0;
    _Intent? bestIntent;

    for (final intent in _intents) {
      int score = 0;

      for (final trigger in intent.triggers) {
        final triggerTokens = trigger.split(' ');

        if (triggerTokens.length > 1) {
          if (normalised.contains(trigger)) {
            score += triggerTokens.length * 2;
          }
        } else {
          if (queryTokens.contains(trigger)) {
            score += 1;
          }
          if (trigger.length > 5) {
            for (final qt in queryTokens) {
              if (qt.length > 4 &&
                  (trigger.contains(qt) ||
                      qt.contains(trigger.substring(0, trigger.length - 1)))) {
                score += 1;
              }
            }
          }
        }
      }

      if (score > bestScore) {
        bestScore = score;
        bestIntent = intent;
      }
    }

    if (bestIntent != null && bestScore >= 1) {
      _contextSlot = bestIntent.id;
      return bestIntent.response;
    }

    _contextSlot = null;
    return _getDefault();
  }

  static const List<String> _defaults = [
    'I\'m not sure about that specific question. 🤔\n\nTry asking about:\n• Speed limits\n• Helmet or seat belt rules\n• Drunk driving penalties\n• Documents required\n• Emergency contacts\n\nType "help" to see all topics!',
    'Hmm, I didn\'t quite catch that. I specialise in Tamil Nadu traffic rules.\n\nTry rephrasing, or type "help" for a list of topics! 😊',
    'I\'m your Tamil Nadu Road Safety expert — that question is outside my scope.\n\nAsk me about fines, speed limits, helmet laws, documents, or emergency contacts!',
    'Not sure I understood that fully. 😊\n\nType "help" to see everything I can assist with — from EV rules to drunk driving laws!',
  ];

  String _getDefault() => _defaults[(_defaultIndex++) % _defaults.length];

  void clearHistory() {
    _contextSlot = null;
    _defaultIndex = 0;
  }
}

// ════════════════════════════════════════════════════════════════════════
// 📦 INTENT MODEL
// ════════════════════════════════════════════════════════════════════════
class _Intent {
  final String id;
  final List<String> triggers;
  final String response;

  const _Intent({
    required this.id,
    required this.triggers,
    required this.response,
  });
}