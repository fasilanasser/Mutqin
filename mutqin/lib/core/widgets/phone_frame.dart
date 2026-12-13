import 'package:flutter/material.dart';

/// On wide screens (desktop browsers, projectors) the app is centred inside a
/// phone-sized frame so the mobile layout reads as deliberate, not stretched.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const double _maxWidth = 430;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // On a real phone, render untouched.
        if (constraints.maxWidth <= _maxWidth + 40) return child;

        return ColoredBox(
          color: const Color(0xFF0E1520),
          child: Center(
            child: Container(
              width: _maxWidth,
              height: constraints.maxHeight,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 60,
                    offset: const Offset(0, 24),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
