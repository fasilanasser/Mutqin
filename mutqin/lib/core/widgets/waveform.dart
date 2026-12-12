import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// Animated audio waveform — the visual anchor of Revision Mode.
class Waveform extends StatefulWidget {
  const Waveform({
    super.key,
    this.bars = 34,
    this.height = 56,
    this.playing = true,
    this.progress = 0,
    this.color,
    this.seed = 7,
  });

  final int bars;
  final double height;
  final bool playing;
  final double progress;
  final Color? color;
  final int seed;

  @override
  State<Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<Waveform> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<double> _base;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(widget.seed);
    _base = List.generate(widget.bars, (_) => 0.25 + rnd.nextDouble() * 0.75);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant Waveform old) {
    super.didUpdateWidget(old);
    if (widget.playing && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.playing && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final active = widget.color ?? p.primary;

    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.bars, (i) {
              final phase = (i / widget.bars) * math.pi * 2;
              final wobble = widget.playing
                  ? 0.55 + 0.45 * math.sin(_controller.value * math.pi * 2 + phase)
                  : 0.55;
              final h = (widget.height * _base[i] * wobble).clamp(4.0, widget.height);
              final played = (i / widget.bars) <= widget.progress;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 3.2,
                height: h,
                decoration: BoxDecoration(
                  color: played ? active : active.withOpacity(0.28),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

/// Live "listening" indicator used while recording.
class RecordingPulse extends StatefulWidget {
  const RecordingPulse({super.key, this.size = 64, this.active = true});

  final double size;
  final bool active;

  @override
  State<RecordingPulse> createState() => _RecordingPulseState();
}

class _RecordingPulseState extends State<RecordingPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              if (widget.active)
                for (var i = 0; i < 3; i++)
                  Container(
                    width: widget.size * (0.6 + ((_c.value + i / 3) % 1) * 0.4),
                    height: widget.size * (0.6 + ((_c.value + i / 3) % 1) * 0.4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.primary.withOpacity(0.16 * (1 - ((_c.value + i / 3) % 1))),
                    ),
                  ),
              child!,
            ],
          );
        },
        child: Container(
          width: widget.size * 0.62,
          height: widget.size * 0.62,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: p.primaryGradient,
            boxShadow: [
              BoxShadow(color: p.primary.withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 6)),
            ],
          ),
          child: const Icon(Icons.mic_rounded, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}
