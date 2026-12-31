import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'splash_smile_painter.dart';

class AmansiSplash extends StatelessWidget {
  const AmansiSplash({super.key, required this.animation});

  static const duration = Duration(milliseconds: 2300);
  static const writtenAt = Duration(milliseconds: 1750);

  static const _word = 'NADDINA';
  static const _firstLetterAt = 100;
  static const _letterEvery = 110;
  static const _letterTakes = 420;
  static const _letterRise = 18.0;
  static const _letterStyle = TextStyle(
    fontSize: 46,
    height: 1,
    fontWeight: FontWeight.w700,
    color: AmansiColors.surface,
    decoration: TextDecoration.none,
  );
  static const _sunSize = 20.0;
  static const _smileSize = Size(84, 24);

  static Key letterKey(int index) => ValueKey('amansi_splash_letter_$index');

  final Animation<double> animation;

  double _progress(int from, int to, [Curve curve = Curves.easeOutCubic]) {
    final total = duration.inMilliseconds;
    return Interval(from / total, to / total, curve: curve).transform(animation.value);
  }

  Widget _letter(int index) {
    final start = _firstLetterAt + index * _letterEvery;
    final shown = _progress(start, start + _letterTakes);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, _letterRise * (1 - shown)),
          child: Text(_word[index], key: letterKey(index), style: _letterStyle, textScaler: TextScaler.noScaling),
        ),
      ),
    );
  }

  Widget _content() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < _word.length; i++) _letter(i)]),
      const SizedBox(height: AmansiSpacing.m),
      CustomPaint(
        size: _smileSize,
        painter: SplashSmilePainter(progress: _progress(1300, 1750)),
      ),
    ],
  );

  Widget _sun() => Transform.scale(
    scale: _progress(1150, 1550, Curves.easeOutBack),
    child: Container(
      width: _sunSize,
      height: _sunSize,
      decoration: const BoxDecoration(color: AmansiColors.accent, shape: BoxShape.circle),
    ),
  );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light.copyWith(
      systemNavigationBarColor: AmansiColors.primary,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: ColoredBox(
      color: AmansiColors.primary,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AmansiSpacing.l),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedBuilder(
              animation: animation,
              builder: (_, _) => Semantics(
                label: 'Naddina',
                excludeSemantics: true,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _content(),
                    Positioned(right: AmansiSpacing.s, top: -_sunSize - AmansiSpacing.s, child: _sun()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
