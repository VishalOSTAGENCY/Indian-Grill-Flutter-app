import '../config/app_config.dart';
import '../models/gallery_item.dart';
import '../models/home_data.dart';
import '../models/restaurant_info.dart';
import '../services/api_client.dart';

/// Restaurant content: home, info, gallery, enquiry — all from `ig-app/v1`.
class ContentRepository {
  ContentRepository(this._api);

  final ApiClient _api;

  Future<HomeData> home() async {
    final data = await _api.getEnvelope('${AppConfig.igApp}/home');
    return HomeData.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<RestaurantInfo> info() async {
    final data = await _api.getEnvelope('${AppConfig.igApp}/info');
    return RestaurantInfo.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<GalleryData> gallery({String? category}) async {
    final data = await _api.getEnvelope(
      '${AppConfig.igApp}/gallery',
      query: {if (category != null) 'category': category},
    );
    return GalleryData.fromJson((data as Map).cast<String, dynamic>());
  }

  /// Banquet + Banquet Menu gallery photos. Returns empty lists if the endpoint
  /// isn't deployed, so the screens simply hide their gallery sections.
  Future<({List<String> gallery, List<String> menuGallery})> banquet() async {
    final data = await _api.getEnvelope('${AppConfig.igApp}/banquet');
    final map = (data as Map?) ?? const {};
    List<String> list(String key) => ((map[key] as List?) ?? const [])
        .map((e) => e.toString())
        .where((s) => s.isNotEmpty)
        .toList();
    return (gallery: list('gallery'), menuGallery: list('menu_gallery'));
  }

  /// Unified reservation / catering / cake / contact / banquet enquiry.
  /// [type] is one of: reservation, catering, cake, contact, banquet.
  Future<String> sendEnquiry({
    String type = 'contact',
    required String name,
    String? email,
    String? phone,
    String? message,
    String? preferredDate,
    int? partySize,
  }) async {
    final data = await _api.postEnvelope(
      '${AppConfig.igApp}/enquiry',
      body: {
        'type': type,
        'name': name,
        if (email != null && email.isNotEmpty) 'email': email,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (message != null && message.isNotEmpty) 'message': message,
        if (preferredDate != null && preferredDate.isNotEmpty)
          'preferred_date': preferredDate,
        if (partySize != null) 'party_size': partySize,
      },
    );
    if (data is Map && data['type'] != null) return data['type'].toString();
    return type;
  }
}
