import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/connection_status.dart';
import 'network_info.dart';

final networkInfoProvider = Provider((ref) => NetworkInfo());
final connectionStatusProvider = StateProvider<ConnectionStatus>((ref) => ConnectionStatus.online);
