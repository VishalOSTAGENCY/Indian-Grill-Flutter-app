/// Restaurant details from `ig-app/v1/info`.
class RestaurantInfo {
  RestaurantInfo({
    required this.name,
    required this.tagline,
    required this.email,
    required this.phone,
    required this.addressLine,
    required this.hours,
    required this.socials,
    required this.logo,
    required this.lat,
    required this.lng,
    this.taxRatePercent = 0,
  });

  final String name;
  final String tagline;
  final String email;
  final String phone;
  final String addressLine;

  /// Ordered list of "label -> hours" lines, e.g. ("Mon - Sun", "11:30 AM - 9:30 PM").
  final List<MapEntry<String, String>> hours;
  final Map<String, String> socials;
  final String logo;
  final double? lat;
  final double? lng;

  /// Store tax rate as a percent (e.g. 6.0). 0 when unknown / taxes disabled.
  final double taxRatePercent;

  factory RestaurantInfo.fromJson(Map<String, dynamic> json) {
    final addr = (json['address'] as Map?) ?? const {};
    final parts = [
      addr['line1'],
      addr['city'],
      addr['state'],
      addr['postcode'],
      addr['country'],
    ].where((p) => p != null && p.toString().trim().isNotEmpty).join(', ');

    final hoursMap = (json['hours'] as Map?) ?? const {};
    final hours = hoursMap.entries
        .map((e) => MapEntry(e.key.toString(), e.value.toString()))
        .toList();

    final socialsMap = (json['socials'] as Map?) ?? const {};
    final socials = <String, String>{};
    socialsMap.forEach((k, v) {
      final value = v?.toString() ?? '';
      if (value.isNotEmpty) socials[k.toString()] = value;
    });

    final map = (json['map'] as Map?) ?? const {};

    return RestaurantInfo(
      name: (json['name'] ?? 'Indian Grill').toString(),
      tagline: (json['tagline'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      addressLine: parts,
      hours: hours,
      socials: socials,
      logo: (json['logo'] ?? '').toString(),
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      taxRatePercent: (json['tax_rate'] as num?)?.toDouble() ?? 0,
    );
  }
}
