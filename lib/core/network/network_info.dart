import 'package:connectivity_plus/connectivity_plus.dart';
import '../../domain/models/connection_status.dart';

class NetworkInfo {
  final Connectivity _connectivity = Connectivity();

  Future<ConnectionStatus> currentStatus() async {
    final result = await _connectivity.checkConnectivity();
    if (result.contains(ConnectivityResult.none)) return ConnectionStatus.offline;
    return ConnectionStatus.online;
  }

  Stream<ConnectionStatus> watch() {
    return _connectivity.onConnectivityChanged.map((items) {
      if (items.contains(ConnectivityResult.none)) return ConnectionStatus.offline;
      return ConnectionStatus.online;
    });
  }
}
