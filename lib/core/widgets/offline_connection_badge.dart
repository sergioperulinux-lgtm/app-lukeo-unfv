import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class OfflineConnectionBadge extends StatefulWidget {
  const OfflineConnectionBadge({super.key});

  @override
  State<OfflineConnectionBadge> createState() => _OfflineConnectionBadgeState();
}

class _OfflineConnectionBadgeState extends State<OfflineConnectionBadge> {
  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _hideTimer;

  bool _isOffline = false;
  bool _showBadge = false;

  @override
  void initState() {
    super.initState();

    _checkInitialConnection();

    _subscription = _connectivity.onConnectivityChanged.listen(
      _updateStatus,
    );
  }

  Future<void> _checkInitialConnection() async {
    final results = await _connectivity.checkConnectivity();
    _updateStatus(results);
  }

  void _updateStatus(List<ConnectivityResult> results) {
    final offline = results.isEmpty ||
        results.every(
              (item) => item == ConnectivityResult.none,
        );

    if (!mounted) return;

    // Solo mostrar cuando pasa de online a offline,
    // no mantenerlo visible todo el tiempo.
    if (offline && !_isOffline) {
      setState(() {
        _isOffline = true;
        _showBadge = true;
      });

      _hideTimer?.cancel();
      _hideTimer = Timer(
        const Duration(seconds: 3),
            () {
          if (!mounted) return;

          setState(() {
            _showBadge = false;
          });
        },
      );

      return;
    }

    // Si vuelve internet, ocultar completamente.
    if (!offline && _isOffline) {
      _hideTimer?.cancel();

      setState(() {
        _isOffline = false;
        _showBadge = false;
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SafeArea(
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          offset: _showBadge ? Offset.zero : const Offset(0, -1.2),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: _showBadge ? 1 : 0,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2F2F2F).withValues(alpha: .92),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .12),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'No hay conexión a internet',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .1,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}