import 'package:connectivity_plus/connectivity_plus.dart';

/// Lightweight connectivity helper. Note: `connectivity_plus` reports the
/// network interface, not real reachability — actual request failures are still
/// handled by [ApiException], so this is used only for proactive UI hints.
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Future<bool> get isOnline async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  Stream<bool> get onStatusChange => _connectivity.onConnectivityChanged
      .map((results) => !results.contains(ConnectivityResult.none));
}
