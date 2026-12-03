import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Loading spinner, centred in the space that is left on screen.
///
/// - With a fixed height (e.g. a page body): centred in it.
/// - Inside a scroll view (e.g. under a filter bar): fills the visible space
///   below its own position and is centred there.
class AppLoader extends StatefulWidget {
  const AppLoader({super.key});

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> {
  /// Height used before the free space is measured, or when it can't be.
  static const _minHeight = 120.0;

  double? _height;
  bool _measured = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spinner = Center(child: CircularProgressIndicator());
        if (constraints.hasBoundedHeight) return spinner;

        if (!_measured) {
          _measured = true;
          WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
        }
        return SizedBox(height: _height ?? _minHeight, child: spinner);
      },
    );
  }

  /// Visible height of the scroll view below the spinner's top edge
  /// (minus the screen's bottom padding, so the page doesn't scroll).
  void _measure() {
    if (!mounted) return;
    final scrollBox = Scrollable.maybeOf(context)?.context.findRenderObject();
    final box = context.findRenderObject();
    if (scrollBox is! RenderBox || box is! RenderBox || !box.attached) return;

    final top = box.localToGlobal(Offset.zero, ancestor: scrollBox).dy;
    final free = scrollBox.size.height - top - AppSpacing.screen;
    setState(() => _height = math.max(free, _minHeight));
  }
}
