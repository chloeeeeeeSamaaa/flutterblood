class BloodTypeCompatibility {
  static const Map<String, List<String>> canDonateTo = {
    'O-':  ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
    'O+':  ['A+', 'B+', 'AB+', 'O+'],
    'A-':  ['A+', 'A-', 'AB+', 'AB-'],
    'A+':  ['A+', 'AB+'],
    'B-':  ['B+', 'B-', 'AB+', 'AB-'],
    'B+':  ['B+', 'AB+'],
    'AB-': ['AB+', 'AB-'],
    'AB+': ['AB+'],
  };

  static const List<String> allBloodTypes = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  /// Returns all donor blood types compatible with the requested type
  static List<String> getCompatibleDonors(String requestedType) {
    return canDonateTo.entries
        .where((e) => e.value.contains(requestedType))
        .map((e) => e.key)
        .toList();
  }
}