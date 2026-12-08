import 'package:material_ui/material_ui.dart';

import 'models.dart';

/// Synthetic sample data for the Phase 1 prototype. Nothing here is real:
/// people, posts, shops and offers are invented, and spot coordinates are
/// approximate public localities. Shown in the app with a "Sample data" tag.
abstract final class SampleData {
  static const districtAlappuzha = LocalText('Alappuzha', 'ആലപ്പുഴ');
  static const districtKottayam = LocalText('Kottayam', 'കോട്ടയം');
  static const districtErnakulam = LocalText('Ernakulam', 'എറണാകുളം');
  static const districtThrissur = LocalText('Thrissur', 'തൃശ്ശൂർ');
  static const districtKozhikode = LocalText('Kozhikode', 'കോഴിക്കോട്');
  static const districtKollam = LocalText('Kollam', 'കൊല്ലം');
  static const districtTvm = LocalText('Thiruvananthapuram', 'തിരുവനന്തപുരം');

  static const species = <Species>[
    Species(
      id: 'pearl-spot',
      common: LocalText(
        'Pearl spot',
        'കരിമീൻ',
        hi: 'पर्ल स्पॉट',
        ar: 'سمكة البقعة اللؤلؤية',
      ),
      malayalam: 'കരിമീൻ',
      scientific: 'Etroplus suratensis',
      habitat: Habitat.brackish,
      colour: Color(0xFF4F6D5A),
    ),
    Species(
      id: 'asian-seabass',
      common: LocalText(
        'Asian seabass',
        'കാളാഞ്ചി',
        hi: 'भेटकी',
        ar: 'القاروص الآسيوي',
      ),
      malayalam: 'കാളാഞ്ചി',
      scientific: 'Lates calcarifer',
      habitat: Habitat.brackish,
      colour: Color(0xFF7A8A93),
    ),
    Species(
      id: 'striped-snakehead',
      common: LocalText(
        'Striped snakehead',
        'വരാൽ',
        hi: 'सौल',
        ar: 'رأس الأفعى المخطط',
      ),
      malayalam: 'വരാൽ',
      scientific: 'Channa striata',
      habitat: Habitat.freshwater,
      colour: Color(0xFF5C5240),
    ),
    Species(
      id: 'mangrove-red-snapper',
      common: LocalText(
        'Mangrove red snapper',
        'ചെമ്പല്ലി',
        hi: 'लाल स्नैपर',
        ar: 'النهاش الأحمر',
      ),
      malayalam: 'ചെമ്പല്ലി',
      scientific: 'Lutjanus argentimaculatus',
      habitat: Habitat.marine,
      colour: Color(0xFF9A4A3C),
    ),
    Species(
      id: 'giant-trevally',
      common: LocalText(
        'Giant trevally',
        'വറ്റ',
        hi: 'जायंट ट्रेवली',
        ar: 'الجش العملاق',
      ),
      malayalam: 'വറ്റ',
      scientific: 'Caranx ignobilis',
      habitat: Habitat.marine,
      colour: Color(0xFF5B6B7F),
    ),
    Species(
      id: 'indian-mackerel',
      common: LocalText(
        'Indian mackerel',
        'അയല',
        hi: 'बांगड़ा',
        ar: 'الماكريل الهندي',
      ),
      malayalam: 'അയല',
      scientific: 'Rastrelliger kanagurta',
      habitat: Habitat.marine,
      colour: Color(0xFF3E6B8A),
    ),
    Species(
      id: 'milkfish',
      common: LocalText('Milkfish', 'പൂമീൻ', hi: 'मिल्कफिश', ar: 'سمك الحليب'),
      malayalam: 'പൂമീൻ',
      scientific: 'Chanos chanos',
      habitat: Habitat.brackish,
      colour: Color(0xFF8FA3A8),
    ),
    Species(
      id: 'flathead-mullet',
      common: LocalText(
        'Flathead grey mullet',
        'തിരുത',
        hi: 'मुलेट',
        ar: 'البوري',
      ),
      malayalam: 'തിരുത',
      scientific: 'Mugil cephalus',
      habitat: Habitat.brackish,
      colour: Color(0xFF6E7C70),
    ),
  ];

  static const spots = <Spot>[
    Spot(
      id: 'kumarakom',
      name: LocalText('Vembanad shore, Kumarakom', 'വേമ്പനാട് തീരം, കുമരകം'),
      district: districtKottayam,
      lat: 9.61,
      lng: 76.43,
      water: WaterType.backwater,
      access: LocalText('Public jetty, walk-in', 'പൊതു ജെട്ടി, നടന്നെത്താം'),
    ),
    Spot(
      id: 'thottappally',
      name: LocalText('Thottappally spillway', 'തോട്ടപ്പള്ളി സ്പിൽവേ'),
      district: districtAlappuzha,
      lat: 9.31,
      lng: 76.38,
      water: WaterType.backwater,
      access: LocalText(
        'Roadside, parking nearby',
        'റോഡരികിൽ, പാർക്കിംഗ് ഉണ്ട്',
      ),
    ),
    Spot(
      id: 'fort-kochi',
      name: LocalText('Fort Kochi breakwater', 'ഫോർട്ട് കൊച്ചി പുലിമുട്ട്'),
      district: districtErnakulam,
      lat: 9.97,
      lng: 76.24,
      water: WaterType.sea,
      access: LocalText(
        'Public, busy at weekends',
        'പൊതു സ്ഥലം, വാരാന്ത്യങ്ങളിൽ തിരക്ക്',
      ),
      shop: true,
    ),
    Spot(
      id: 'chettuva',
      name: LocalText('Chettuva estuary', 'ചേറ്റുവ അഴിമുഖം'),
      district: districtThrissur,
      lat: 10.53,
      lng: 76.05,
      water: WaterType.backwater,
      access: LocalText(
        'Boat or bank, check tide',
        'വള്ളം അല്ലെങ്കിൽ കര, വേലിയേറ്റം നോക്കുക',
      ),
    ),
    Spot(
      id: 'beypore',
      name: LocalText('Beypore pulimuttu', 'ബേപ്പൂർ പുലിമുട്ട്'),
      district: districtKozhikode,
      lat: 11.17,
      lng: 75.80,
      water: WaterType.sea,
      access: LocalText(
        'Public, evening crowd',
        'പൊതു സ്ഥലം, വൈകുന്നേരം തിരക്ക്',
      ),
    ),
    Spot(
      id: 'ashtamudi',
      name: LocalText('Ashtamudi lake edge', 'അഷ്ടമുടി കായലോരം'),
      district: districtKollam,
      lat: 8.95,
      lng: 76.60,
      water: WaterType.backwater,
      access: LocalText(
        'Village path, ask locally',
        'ഗ്രാമവഴി, നാട്ടുകാരോട് ചോദിക്കുക',
      ),
      shop: true,
    ),
    Spot(
      id: 'neyyar',
      name: LocalText('Neyyar reservoir', 'നെയ്യാർ ജലസംഭരണി'),
      district: districtTvm,
      lat: 8.53,
      lng: 77.15,
      water: WaterType.reservoir,
      access: LocalText('Permit may be needed', 'അനുമതി വേണ്ടിവന്നേക്കാം'),
    ),
    Spot(
      id: 'my-canal',
      name: LocalText('My canal corner', 'എന്റെ തോട്ടുവക്ക്'),
      district: districtAlappuzha,
      lat: 9.49,
      lng: 76.35,
      water: WaterType.pond,
      access: LocalText(
        'Private, only you see this',
        'സ്വകാര്യം, നിങ്ങൾക്ക് മാത്രം',
      ),
      private: true,
    ),
  ];

  static final catches = <Catch>[
    Catch(
      id: 'c1',
      speciesId: 'pearl-spot',
      spotId: 'kumarakom',
      caughtAt: DateTime(2026, 12, 6, 6, 40),
      weightKg: 0.45,
      lengthCm: 21,
      bait: const LocalText('Earthworm', 'മണ്ണിര'),
      note: const LocalText(
        'Calm morning, three bites in an hour.',
        'ശാന്തമായ പ്രഭാതം, ഒരു മണിക്കൂറിൽ മൂന്ന് കൊത്ത്.',
      ),
    ),
    Catch(
      id: 'c2',
      speciesId: 'asian-seabass',
      spotId: 'thottappally',
      caughtAt: DateTime(2026, 12, 2, 18, 15),
      weightKg: 2.8,
      lengthCm: 58,
      bait: const LocalText('Live prawn', 'ജീവനുള്ള ചെമ്മീൻ'),
      released: true,
    ),
    Catch(
      id: 'c3',
      speciesId: 'striped-snakehead',
      spotId: 'my-canal',
      caughtAt: DateTime(2026, 11, 28, 7, 5),
      weightKg: 1.2,
      lengthCm: 44,
      bait: const LocalText('Frog lure', 'തവള ലൂർ'),
    ),
    Catch(
      id: 'c4',
      speciesId: 'giant-trevally',
      spotId: 'fort-kochi',
      caughtAt: DateTime(2026, 11, 20, 17, 30),
      weightKg: 3.6,
      lengthCm: 62,
      bait: const LocalText('Popper', 'പോപ്പർ'),
      released: true,
    ),
    Catch(
      id: 'c5',
      speciesId: 'pearl-spot',
      spotId: 'ashtamudi',
      caughtAt: DateTime(2026, 11, 14, 6, 20),
      weightKg: 0.3,
      lengthCm: 18,
      bait: const LocalText('Dough ball', 'മാവ് ഉരുള'),
    ),
    Catch(
      id: 'c6',
      speciesId: 'mangrove-red-snapper',
      spotId: 'beypore',
      caughtAt: DateTime(2026, 10, 30, 19, 10),
      weightKg: 1.9,
      lengthCm: 47,
      bait: const LocalText('Squid strip', 'കണവ കഷണം'),
    ),
    Catch(
      id: 'c7',
      speciesId: 'flathead-mullet',
      spotId: 'chettuva',
      caughtAt: DateTime(2026, 10, 18, 8, 0),
      weightKg: 0.9,
      lengthCm: 36,
      bait: const LocalText('Bread', 'ബ്രെഡ്'),
    ),
  ];

  static final posts = <Post>[
    Post(
      id: 'p1',
      author: 'Anu K.',
      district: districtKottayam,
      speciesId: 'pearl-spot',
      body: const LocalText(
        'First karimeen of the season on a simple float rig. Released two small ones.',
        'ഈ സീസണിലെ ആദ്യ കരിമീൻ, ലളിതമായ ഫ്ലോട്ട് റിഗിൽ. രണ്ട് ചെറിയവയെ തിരികെ വിട്ടു.',
      ),
      postedAt: DateTime(2026, 12, 7, 7, 12),
      reactions: 42,
      comments: 6,
    ),
    Post(
      id: 'p2',
      author: 'Rahul M.',
      district: districtErnakulam,
      speciesId: 'giant-trevally',
      body: const LocalText(
        'Evening popper session at the breakwater. Strong current after 5 pm, bring a heavier leader.',
        'പുലിമുട്ടിൽ വൈകുന്നേരം പോപ്പർ. 5 മണിക്ക് ശേഷം ശക്തമായ ഒഴുക്ക്, കട്ടിയുള്ള ലീഡർ കരുതുക.',
      ),
      postedAt: DateTime(2026, 12, 6, 20, 40),
      reactions: 87,
      comments: 14,
    ),
    Post(
      id: 'p3',
      author: 'Sneha P.',
      district: districtKollam,
      body: const LocalText(
        'Beginner question: which hook size for pearl spot? My bait keeps getting stolen.',
        'തുടക്കക്കാരിയുടെ ചോദ്യം: കരിമീനിന് ഏത് വലുപ്പമുള്ള ചൂണ്ട? ഇര മുഴുവൻ കൊണ്ടുപോകുന്നു.',
      ),
      postedAt: DateTime(2026, 12, 5, 16, 3),
      reactions: 19,
      comments: 23,
    ),
  ];

  static final events = <ClubEvent>[
    ClubEvent(
      id: 'e1',
      club: const LocalText(
        'Vembanad Anglers Club',
        'വേമ്പനാട് ആംഗ്ലേഴ്സ് ക്ലബ്',
      ),
      title: const LocalText(
        'Pearl spot catch and release day',
        'കരിമീൻ പിടിച്ച് വിടൽ ദിനം',
      ),
      rules: const LocalText(
        'Shore only. Photo on the club measuring board within the event window. Release all fish.',
        'കരയിൽ നിന്ന് മാത്രം. സമയപരിധിക്കുള്ളിൽ ക്ലബ് അളവ് പലകയിൽ ഫോട്ടോ. എല്ലാ മീനിനെയും തിരികെ വിടുക.',
      ),
      startsAt: DateTime(2026, 12, 20, 6),
      district: districtKottayam,
      entries: 34,
    ),
    ClubEvent(
      id: 'e2',
      club: const LocalText('Malabar Shore Casters', 'മലബാർ ഷോർ കാസ്റ്റേഴ്സ്'),
      title: const LocalText(
        'New year shore casting meet',
        'പുതുവർഷ കരച്ചൂണ്ട സംഗമം',
      ),
      rules: const LocalText(
        'Teams of two. Longest fish per team counts. Safety vests required on rocks.',
        'രണ്ട് പേരുടെ ടീം. ടീമിലെ ഏറ്റവും നീളമുള്ള മീൻ കണക്കാക്കും. പാറകളിൽ സുരക്ഷാ ജാക്കറ്റ് നിർബന്ധം.',
      ),
      startsAt: DateTime(2027, 1, 3, 5, 30),
      district: districtKozhikode,
      entries: 18,
    ),
  ];

  static const shops = <Shop>[
    Shop(
      id: 's1',
      name: LocalText('Cochin Tackle House', 'കൊച്ചിൻ ടാക്കിൾ ഹൗസ്'),
      district: districtErnakulam,
      hours: '09:00–20:00',
      verified: true,
    ),
    Shop(
      id: 's2',
      name: LocalText('Ashtamudi Bait & Line', 'അഷ്ടമുടി ബെയ്റ്റ് & ലൈൻ'),
      district: districtKollam,
      hours: '06:00–13:00',
      verified: true,
    ),
    Shop(
      id: 's3',
      name: LocalText('Malabar Rods', 'മലബാർ റോഡ്സ്'),
      district: districtKozhikode,
      hours: '10:00–19:30',
      verified: false,
    ),
  ];

  static final offers = <Offer>[
    Offer(
      id: 'o1',
      shopId: 's1',
      title: const LocalText(
        '10% off braided line',
        'ബ്രെയ്ഡഡ് ലൈനിന് 10% കിഴിവ്',
        hi: 'ब्रेडेड लाइन पर 10% छूट',
        ar: 'خصم 10% على الخيط المضفّر',
      ),
      terms: const LocalText(
        'One claim per person. Show the code at the counter.',
        'ഒരാൾക്ക് ഒരു തവണ. കൗണ്ടറിൽ കോഡ് കാണിക്കുക.',
      ),
      validUntil: DateTime(2026, 12, 31),
      code: 'KOI-7Q4M',
      sponsored: true,
    ),
    Offer(
      id: 'o2',
      shopId: 's2',
      title: const LocalText(
        'Free bait pack with any rod',
        'ഏത് ചൂണ്ടക്കോലിനൊപ്പവും സൗജന്യ ഇര പായ്ക്ക്',
      ),
      terms: const LocalText(
        'While stocks last. Morning hours only.',
        'സ്റ്റോക്ക് ഉള്ളിടത്തോളം. രാവിലെ മാത്രം.',
      ),
      validUntil: DateTime(2027, 1, 15),
      code: 'KOI-2B8D',
    ),
    Offer(
      id: 'o3',
      shopId: 's1',
      title: const LocalText('Hook assortment at ₹99', 'ചൂണ്ട സെറ്റ് ₹99-ന്'),
      terms: const LocalText(
        'Expired sample offer.',
        'കാലാവധി കഴിഞ്ഞ സാമ്പിൾ ഓഫർ.',
      ),
      validUntil: DateTime(2026, 11, 30),
      code: 'KOI-9X1A',
    ),
  ];

  static Species speciesById(String id) =>
      species.firstWhere((s) => s.id == id);
  static Spot spotById(String id) => spots.firstWhere((s) => s.id == id);
  static Shop shopById(String id) => shops.firstWhere((s) => s.id == id);
}

/// Sample conditions for the Today screen. Phase 3 replaces these with the
/// weather, tide and advisory providers (doc 06) behind the provider registry.
abstract final class SampleConditions {
  static const homeDistrict = SampleData.districtKottayam;
  static const savedSpotIds = ['kumarakom', 'thottappally', 'my-canal'];

  static const advisory = LocalText(
    'Rough sea expected along the north Kerala coast. Avoid breakwaters and rocks.',
    'വടക്കൻ കേരള തീരത്ത് കടൽ പ്രക്ഷുബ്ധമാകാൻ സാധ്യത. പുലിമുട്ടുകളും പാറകളും ഒഴിവാക്കുക.',
    hi: 'उत्तरी केरल तट पर समुद्र उग्र रहने की संभावना। ब्रेकवाटर और चट्टानों से दूर रहें।',
    ar: 'يُتوقع بحر هائج على ساحل شمال كيرالا. تجنب حواجز الأمواج والصخور.',
  );
  static const advisorySource = 'Sample source';

  static const tempC = 29;
  static const windKmh = 12;
  static const windDirection = 'SW';
  static const rainChance = 0.2;

  /// Minutes since the sample weather was fetched; over 60 shows a stale note.
  static const weatherAgeMinutes = 85;

  static const tideStation = LocalText('Kochi (sample)', 'കൊച്ചി (സാമ്പിൾ)');

  /// (isHigh, hour, minute, metres) for the sample tide table.
  static const tides = <(bool, int, int, double)>[
    (true, 5, 42, 0.82),
    (false, 11, 58, 0.21),
    (true, 18, 10, 0.74),
    (false, 23, 51, 0.33),
  ];
}
