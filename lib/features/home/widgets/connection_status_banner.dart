import 'package:flutter/material.dart';
import '../../../core/widgets/lukeo_offline_banner.dart';

class ConnectionStatusBanner extends StatelessWidget {
  final bool offline;
  const ConnectionStatusBanner({super.key, required this.offline});
  @override
  Widget build(BuildContext context) => LukeoOfflineBanner(isOffline: offline);
}
