/// Coarse public service-area matching; never expose a technician's exact GPS.
/// GPS reverse geocoding can use Arabic or English administrative names.
class ServiceAreaMatcher {
  ServiceAreaMatcher._();

  static const governorates = <String, List<String>>{
    'Cairo': ['cairo', 'القاهرة'],
    'Giza': ['giza', 'الجيزة'],
    'Alexandria': ['alexandria', 'الإسكندرية', 'الاسكندرية'],
    'Qalyubia': ['qalyubia', 'qaliubiya', 'القليوبية'],
    'Sharqia': ['sharqia', 'sharkia', 'الشرقية'],
    'Dakahlia': ['dakahlia', 'الدقهلية'],
    'Gharbia': ['gharbia', 'الغربية'],
    'Monufia': ['monufia', 'menoufia', 'المنوفية'],
    'Beheira': ['beheira', 'beheria', 'البحيرة'],
    'Kafr El Sheikh': ['kafr el sheikh', 'kafr elsheikh', 'كفر الشيخ'],
    'Damietta': ['damietta', 'دمياط'],
    'Port Said': ['port said', 'بورسعيد'],
    'Ismailia': ['ismailia', 'الإسماعيلية', 'الاسماعيلية'],
    'Suez': ['suez', 'السويس'],
    'North Sinai': ['north sinai', 'شمال سيناء'],
    'South Sinai': ['south sinai', 'جنوب سيناء'],
    'Fayoum': ['fayoum', 'faiyum', 'الفيوم'],
    'Beni Suef': ['beni suef', 'bani suwayf', 'بني سويف'],
    'Minya': ['minya', 'المنيا'],
    'Assiut': ['assiut', 'asyut', 'أسيوط', 'اسيوط'],
    'Sohag': ['sohag', 'سوهاج'],
    'Qena': ['qena', 'قنا'],
    'Luxor': ['luxor', 'الأقصر', 'الاقصر'],
    'Aswan': ['aswan', 'أسوان', 'اسوان'],
    'Red Sea': ['red sea', 'البحر الأحمر', 'البحر الاحمر'],
    'New Valley': ['new valley', 'الوادي الجديد'],
    'Matrouh': ['matrouh', 'matruh', 'مطروح'],
  };

  static String normalized(String? value) => (value ?? '')
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064b-\u065f\u0670]'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'[^a-z0-9\u0621-\u064a]+'), ' ')
      .trim();

  static String? governorate(String? value) {
    final name = normalized(value);
    if (name.isEmpty) return null;
    for (final entry in governorates.entries) {
      if (normalized(entry.key) == name ||
          entry.value.any((alias) => normalized(alias) == name ||
            (name.length >= 5 && normalized(alias).length >= 5 &&
            name.contains(normalized(alias))))) {
        return entry.key;
      }
    }
    return null;
  }

  // Recognize common Egyptian city names written in a service address.
  // This is a small offline alias list, not geocoding or a distance estimate.
  static String? governorateFromServiceAddress(String? address) {
    final direct = governorate(address);
    if (direct != null) return direct;
    final normalizedAddress = normalized(address);
    if (normalizedAddress.isEmpty) return null;

    const cities = <String, String>{
      'hurghada': 'Red Sea', 'الغردقه': 'Red Sea',
      'safaga': 'Red Sea', 'سفاجا': 'Red Sea',
      'marsa alam': 'Red Sea', 'مرسي علم': 'Red Sea',
      'el gouna': 'Red Sea', 'الجونه': 'Red Sea',
      'qoseir': 'Red Sea', 'القصير': 'Red Sea',
      'nasr city': 'Cairo', 'مدينه نصر': 'Cairo',
      'maadi': 'Cairo', 'المعادي': 'Cairo',
      'heliopolis': 'Cairo', 'مصر الجديده': 'Cairo',
      '6th october': 'Giza', '6 october': 'Giza', 'اكتوبر': 'Giza',
      'sheikh zayed': 'Giza', 'الشيخ زايد': 'Giza',
      'dokki': 'Giza', 'الدقي': 'Giza',
    };
    for (final entry in cities.entries) {
      final alias = normalized(entry.key);
      if ((' $normalizedAddress ').contains(' $alias ')) {
        return entry.value;
      }
    }
    return null;
  }

  static bool sameArea(String? a, String? b) {
    final left = normalized(a);
    final right = normalized(b);
    return left.isNotEmpty && right.isNotEmpty && left == right;
  }
}
