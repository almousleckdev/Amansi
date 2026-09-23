import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AmansiButton extends StatelessWidget {
  const AmansiButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.secondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final child = loading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator.adaptive(strokeWidth: 2),
          )
        : Text(label);

    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      if (secondary) {
        return CupertinoButton(
          onPressed: loading ? null : onPressed,
          child: child,
        );
      }
      return CupertinoButton.filled(
        onPressed: loading ? null : onPressed,
        child: child,
      );
    }
    
    if (secondary) {
      return OutlinedButton(
        onPressed: loading ? null : onPressed,
        child: child,
      );
    }
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: child,
    );
  }
}
