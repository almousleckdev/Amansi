import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AmansiButton extends StatelessWidget {
  const AmansiButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.secondary = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool secondary;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final child = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator.adaptive(
              strokeWidth: 2,
              valueColor: foregroundColor != null
                  ? AlwaysStoppedAnimation<Color>(foregroundColor!)
                  : null,
            ),
          )
        : Text(
            label,
            style: foregroundColor != null ? TextStyle(color: foregroundColor) : null,
          );

    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      if (secondary) {
        return CupertinoButton(
          color: backgroundColor,
          onPressed: loading ? null : onPressed,
          child: child,
        );
      }
      return CupertinoButton.filled(
        color: backgroundColor,
        onPressed: loading ? null : onPressed,
        child: child,
      );
    }

    if (secondary) {
      return OutlinedButton(
        style: (backgroundColor != null || foregroundColor != null)
            ? OutlinedButton.styleFrom(
                backgroundColor: backgroundColor,
                foregroundColor: foregroundColor,
                side: foregroundColor != null ? BorderSide(color: foregroundColor!) : null,
              )
            : null,
        onPressed: loading ? null : onPressed,
        child: child,
      );
    }
    return ElevatedButton(
      style: (backgroundColor != null || foregroundColor != null)
          ? ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
            )
          : null,
      onPressed: loading ? null : onPressed,
      child: child,
    );
  }
}
