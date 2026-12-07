/// The only categories supported by the technician listing in this app.
/// Normalizes common labels returned by Gemini and existing technician profiles.
String? serviceCategoryFromAi(Object? rawCategory, Object? rawSpecialty) {
  for (final raw in [rawCategory, rawSpecialty]) {
    if (raw is! String) continue;
    final value = raw.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
    if (value.isEmpty) continue;

    // More specific categories must be checked before general repair words.
    if (value == 'plumbing' || value == 'plumber' || value.contains('plumb') ||
        value.contains('pipe repair')) return 'Plumbing';
    if (value == 'electrical' || value == 'electrician' || value.contains('electric')) {
      return 'Electrical';
    }
    if (value == 'hvac' || value.contains('air condition') ||
        value.contains('cooling') || value == 'ac technician') return 'HVAC';
    if (value == 'painting' || value == 'painter' || value.contains('paint')) return 'Painting';
    if (value == 'carpentry' || value == 'carpenter' || value.contains('carpent')) {
      return 'Carpentry';
    }
    if (value == 'appliances' || value.contains('appliance') ||
        value == 'repairs maintenance' || value == 'repair and maintenance' ||
        value == 'general maintenance' || value == 'home maintenance technician') {
      return 'Appliances';
    }
  }
  return null;
}
