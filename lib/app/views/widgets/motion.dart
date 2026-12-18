import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

extension PasarMotion on Widget {
  Animate pasarAnimate(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return animate(autoPlay: !reduced, value: reduced ? 1 : null);
  }
}

Duration pasarDuration(BuildContext context, Duration normal) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;

enum PasarEntrance {
  splash(Offset.zero, .97, .84),
  catalog(Offset(0, 8), 1, .88),
  search(Offset(0, 4), 1, .80),
  shop(Offset(0, 6), .99, .89),
  detail(Offset.zero, .98, .88),
  cart(Offset(10, 0), 1, .87),
  history(Offset(0, 10), 1, .89),
  profile(Offset.zero, .975, .87),
  login(Offset(0, 9), .99, .87),
  register(Offset(8, 0), 1, .86),
  checkout(Offset(0, 12), 1, .90),
  seller(Offset(0, 7), .99, .89),
  inventory(Offset(-8, 0), 1, .87),
  sellerOrders(Offset(0, 8), .99, .88),
  productForm(Offset(0, 14), 1, .90),
  shopForm(Offset(0, 11), .99, .87),
  orderSuccess(Offset.zero, .96, .85),
  productSuccess(Offset(0, 5), .98, .84);

  const PasarEntrance(this.offset, this.scale, this.opacity);
  final Offset offset;
  final double scale;
  final double opacity;
}

class PasarPageTransition extends CustomTransition {
  PasarPageTransition(this.entrance);

  final PasarEntrance entrance;

  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (_, child) {
        final remaining = 1 - Curves.easeOutCubic.transform(animation.value);
        return Opacity(
          opacity: 1 - (1 - entrance.opacity) * remaining,
          child: Transform.translate(
            offset: entrance.offset * remaining,
            child: Transform.scale(
              scale: 1 - (1 - entrance.scale) * remaining,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class PasarTabEntrance extends StatefulWidget {
  const PasarTabEntrance({
    super.key,
    required this.entrance,
    required this.child,
  });

  final PasarEntrance entrance;
  final Widget child;

  @override
  State<PasarTabEntrance> createState() => _PasarTabEntranceState();
}

class _PasarTabEntranceState extends State<PasarTabEntrance>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 220);
  late final _animation = AnimationController(
    vsync: this,
    duration: _duration,
    value: 1,
  );

  @override
  void didUpdateWidget(PasarTabEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.entrance != oldWidget.entrance &&
        !MediaQuery.disableAnimationsOf(context)) {
      _animation.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _animation.value = 1;
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entrance = widget.entrance;
    // Keep the effect wrappers stable so forms and scroll positions survive tab changes.
    return Animate(
      controller: _animation,
      autoPlay: false,
      effects: [
        FadeEffect(
          begin: entrance.opacity,
          duration: _duration,
          curve: Curves.easeOutCubic,
        ),
        MoveEffect(
          begin: entrance.offset,
          duration: _duration,
          curve: Curves.easeOutCubic,
        ),
        ScaleEffect(
          begin: Offset(entrance.scale, entrance.scale),
          duration: _duration,
          curve: Curves.easeOutCubic,
        ),
      ],
      child: widget.child,
    );
  }
}
