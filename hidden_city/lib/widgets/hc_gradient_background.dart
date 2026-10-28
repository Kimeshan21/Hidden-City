import 'package:flutter/material.dart';

import '../theme/hidden_city_theme.dart';

/// Green-to-blue gradient with soft splashes in the logo colours.
class HCGradientBackground extends StatelessWidget {
  const HCGradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(gradient: HC.loginGradient),
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -50,
            child: _Splash(color: HC.amber.withValues(alpha: 0.45), size: 220),
          ),
          Positioned(
            bottom: 120,
            left: -80,
            child: _Splash(color: HC.purple.withValues(alpha: 0.30), size: 230),
          ),
          Positioned(
            bottom: -60,
            right: -30,
            child: _Splash(color: HC.orange.withValues(alpha: 0.35), size: 190),
          ),
          child,
        ],
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// The app logo in a rounded frame with a white border and soft shadow.
class HCLogoBadge extends StatelessWidget {
  const HCLogoBadge({super.key, this.size = 150});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.2),
        child: Image.asset(
          'assets/images/hidden_city_icon.png',
          width: size,
          height: size,
        ),
      ),
    );
  }
}

/// White card that holds the form fields on top of the gradient.
class HCFormCard extends StatelessWidget {
  const HCFormCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: HC.amber, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Soft mint-to-sky page background used behind the main app screens.
class HCSoftBackground extends StatelessWidget {
  const HCSoftBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(gradient: HC.softGradient),
      child: child,
    );
  }
}

/// Green-to-blue gradient used as the AppBar background (flexibleSpace).
class HCBarBackground extends StatelessWidget {
  const HCBarBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(gradient: HC.barGradient),
      child: SizedBox.expand(),
    );
  }
}
