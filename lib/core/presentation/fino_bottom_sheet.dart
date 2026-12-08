import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Opens a Material bottom sheet with the app's shared backdrop treatment.
Future<T?> showFinoBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  bool? showDragHandle,
  Color? backgroundColor,
}) {
  final navigator = Navigator.of(context);
  final localizations = MaterialLocalizations.of(context);
  return navigator.push(
    _FinoBottomSheetRoute<T>(
      builder: builder,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(
        localizations.bottomSheetLabel,
      ),
      modalBarrierColor: Theme.of(context).bottomSheetTheme.modalBarrierColor,
      backgroundColor: backgroundColor,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      showDragHandle: showDragHandle,
    ),
  );
}

class _FinoBottomSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _FinoBottomSheetRoute({
    required super.builder,
    required super.isScrollControlled,
    super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.modalBarrierColor,
    super.backgroundColor,
    super.useSafeArea,
    super.showDragHandle,
  });

  static const _blurSigma = 4.0;

  @override
  Widget buildModalBarrier() {
    final barrier = super.buildModalBarrier();
    final progress = animation;
    if (offstage || progress == null) return barrier;

    return ClipRect(
      child: AnimatedBuilder(
        animation: progress,
        child: barrier,
        builder: (context, child) {
          final sigma = _blurSigma * progress.value;
          if (sigma <= 0) return child!;
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: child,
          );
        },
      ),
    );
  }
}
