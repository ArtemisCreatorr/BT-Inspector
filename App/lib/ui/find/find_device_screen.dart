import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../bluetooth/scan_result.dart';
import '../../devices/scan_controller.dart';
import '../../l10n/generated/app_localizations.dart';

/// FR-10: "Find my device". A live signal meter that grows and turns green as the phone
/// gets closer to the device. Uses the BLE scan (FR-09) filtered to one address.
class FindDeviceScreen extends StatefulWidget {
  const FindDeviceScreen({
    super.key,
    required this.address,
    required this.name,
  });

  final String address;
  final String name;

  @override
  State<FindDeviceScreen> createState() => _FindDeviceScreenState();
}

class _FindDeviceScreenState extends State<FindDeviceScreen>
    with SingleTickerProviderStateMixin {
  /// Weight of a new reading; smooths the jumpy RSSI values.
  static const _smoothing = 0.3;
  static const _lostAfter = Duration(seconds: 6);

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();
  late final ScanController _scan;
  StreamSubscription<BleScanResult>? _subscription;
  Timer? _ticker;

  double? _rssi;
  int? _txPower;
  DateTime? _lastSignal;

  @override
  void initState() {
    super.initState();
    _scan = context.read<ScanController>();
    _subscription = _scan.updates
        .where((r) => r.address == widget.address)
        .listen(_onResult);
    final known = _scan.resultFor(widget.address);
    if (known != null) _onResult(known);
    _scan.start(clear: false, untilStopped: true);
    // Re-evaluates "signal lost" even when no advertisements arrive.
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _subscription?.cancel();
    _scan.stop();
    _pulse.dispose();
    super.dispose();
  }

  void _onResult(BleScanResult result) {
    setState(() {
      final previous = _rssi;
      _rssi = previous == null
          ? result.rssi.toDouble()
          : previous + _smoothing * (result.rssi - previous);
      _txPower = result.txPower ?? _txPower;
      _lastSignal = result.receivedAt;
    });
  }

  bool get _lost =>
      _lastSignal == null ||
      DateTime.now().difference(_lastSignal!) > _lostAfter;

  /// 0.0 = -100 dBm or weaker, 1.0 = -40 dBm or stronger.
  double get _quality =>
      _lost || _rssi == null ? 0 : ((_rssi! + 100) / 60).clamp(0.0, 1.0);

  /// Rough distance with the log-distance path loss model (n = 2).
  /// The transmit power at 1 m is assumed to be -59 dBm if the device does not send it.
  double? get _distanceMeters {
    final rssi = _rssi;
    if (_lost || rssi == null) return null;
    final measuredPower = (_txPower != null && _txPower! < 0) ? _txPower! : -59;
    return math.pow(10, (measuredPower - rssi) / 20).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final quality = _quality;
    final color = Color.lerp(
      theme.colorScheme.error,
      Colors.green.shade600,
      quality,
    )!;
    final distance = _distanceMeters;

    final label = _lastSignal == null
        ? l10n.findSearching
        : _lost
        ? l10n.findLost
        : switch (quality) {
            >= 0.75 => l10n.findVeryClose,
            >= 0.5 => l10n.findNear,
            >= 0.25 => l10n.findFar,
            _ => l10n.findVeryFar,
          };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.findTitle(widget.name))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) => CustomPaint(
                        painter: _SignalPainter(
                          pulse: _pulse.value,
                          quality: quality,
                          color: color,
                          active: !_lost,
                        ),
                        child: Center(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: quality),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOut,
                            builder: (context, value, _) => Text(
                              '${(value * 100).round()} %',
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  label,
                  key: ValueKey(label),
                  style: theme.textTheme.headlineSmall?.copyWith(color: color),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                [
                  if (_rssi != null && !_lost) l10n.rssiValue(_rssi!.round()),
                  if (distance != null)
                    l10n.findDistance(distance.toStringAsFixed(1)),
                ].join(' · '),
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.findHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws expanding pulse rings and a core circle whose size follows the signal quality.
class _SignalPainter extends CustomPainter {
  _SignalPainter({
    required this.pulse,
    required this.quality,
    required this.color,
    required this.active,
  });

  final double pulse;
  final double quality;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide / 2;
    final coreRadius = maxRadius * (0.3 + 0.45 * quality);

    // Static range rings.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: 0.25);
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(center, maxRadius * i / 3, ring);
    }

    // Pulse rings travelling outwards; faster and stronger when closer.
    if (active) {
      for (var i = 0; i < 3; i++) {
        final t = (pulse + i / 3) % 1.0;
        final radius = coreRadius + (maxRadius - coreRadius) * t;
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = color.withValues(alpha: (1 - t) * (0.3 + 0.5 * quality)),
        );
      }
    }

    canvas.drawCircle(
      center,
      coreRadius,
      Paint()..color = active ? color : color.withValues(alpha: 0.4),
    );
  }

  @override
  bool shouldRepaint(_SignalPainter old) =>
      old.pulse != pulse ||
      old.quality != quality ||
      old.color != color ||
      old.active != active;
}
