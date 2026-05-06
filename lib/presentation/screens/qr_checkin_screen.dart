import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/qr_payload.dart';
import '../providers/active_event_notifier.dart';
import '../providers/dashboard_stats_provider.dart';
import '../utils/check_in_flow.dart';
import '../widgets/empty_state.dart';

class QrCheckInScreen extends ConsumerStatefulWidget {
  const QrCheckInScreen({super.key});

  @override
  ConsumerState<QrCheckInScreen> createState() => _QrCheckInScreenState();
}

class _QrCheckInScreenState extends ConsumerState<QrCheckInScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  DateTime? _lastHandled;
  bool _busy = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleRaw(String raw) async {
    final now = DateTime.now();
    if (_lastHandled != null &&
        now.difference(_lastHandled!) < const Duration(seconds: 2)) return;
    _lastHandled = now;
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final event = await ref.read(activeEventProvider.future);
      if (!mounted) return;
      if (event == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('No active event — set one in Event setup.')),
        );
        return;
      }
      final payload = parseQrPayload(raw);
      if (payload == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Empty QR payload.')),
        );
        return;
      }
      final name = payload['name'] ?? '';
      final ok = await performCheckIn(
        ref: ref,
        context: context,
        event: event,
        participantId: payload['id']!,
        participantName: name,
      );
      if (ok && mounted) {
        ref.invalidate(dashboardStatsProvider);
        // Brief green overlay feedback
        setState(() {});
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(activeEventProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Check-in'),
        actions: [
          IconButton(
            tooltip: _torchOn ? 'Torch Off' : 'Torch On',
            onPressed: () {
              _controller.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
            icon: Icon(_torchOn
                ? Icons.flashlight_off_outlined
                : Icons.flashlight_on_outlined),
          ),
          IconButton(
            tooltip: 'Switch Camera',
            onPressed: _controller.switchCamera,
            icon: const Icon(Icons.cameraswitch_outlined),
          ),
        ],
      ),
      body: eventAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          title: 'Could not load active event',
          message: e.toString(),
          icon: Icons.error_outline,
        ),
        data: (event) {
          if (event == null) {
            return EmptyState(
              title: 'No Active Event',
              message: 'Select an event before scanning.',
              icon: Icons.event_busy_outlined,
              action: FilledButton(
                onPressed: () => context.go('/setup'),
                child: const Text('Event Setup'),
              ),
            );
          }

          return Stack(children: [
            MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                final codes = capture.barcodes;
                if (codes.isEmpty) return;
                final raw = codes.first.rawValue;
                if (raw == null) return;
                unawaited(_handleRaw(raw));
              },
            ),
            // Scanning frame overlay
            Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ColoredBox(
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
            ),
            // Corner decorators
            Center(child: SizedBox(
              width: 240,
              height: 240,
              child: CustomPaint(painter: _CornerPainter(scheme.primary)),
            )),
            // Bottom info bar
            Align(
              alignment: Alignment.bottomCenter,
              child: Material(
                color: Colors.black.withValues(alpha: 0.6),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Scanning for: ${event.name}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Encode: {"id":"P1","name":"Ada"} or P1|Ada',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12),
                        ),
                        if (_busy) ...[
                          const SizedBox(height: 12),
                          const LinearProgressIndicator(
                              color: Colors.white, minHeight: 3),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 28.0;
    const r = 16.0;
    // Top-left
    canvas.drawLine(
        const Offset(r, 0), const Offset(r + len, 0), paint);
    canvas.drawLine(
        const Offset(0, r), const Offset(0, r + len), paint);
    // Top-right
    canvas.drawLine(
        Offset(size.width - r, 0), Offset(size.width - r - len, 0), paint);
    canvas.drawLine(
        Offset(size.width, r), Offset(size.width, r + len), paint);
    // Bottom-left
    canvas.drawLine(
        Offset(r, size.height), Offset(r + len, size.height), paint);
    canvas.drawLine(
        Offset(0, size.height - r), Offset(0, size.height - r - len), paint);
    // Bottom-right
    canvas.drawLine(
        Offset(size.width - r, size.height),
        Offset(size.width - r - len, size.height),
        paint);
    canvas.drawLine(
        Offset(size.width, size.height - r),
        Offset(size.width, size.height - r - len),
        paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color;
}
