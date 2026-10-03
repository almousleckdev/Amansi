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

  bool get _hasColorOverride => backgroundColor != null || foregroundColor != null;

  VoidCallback? get _effectiveOnPressed => loading ? null : onPressed;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      return _buildCupertino();
    }
    return _buildMaterial();
  }

  Widget _buildContent() {
    if (loading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator.adaptive(
          strokeWidth: 2,
          valueColor: foregroundColor == null
              ? null
              : AlwaysStoppedAnimation<Color>(foregroundColor!),
        ),
      );
    }
    return Text(
      label,
      style: foregroundColor == null ? null : TextStyle(color: foregroundColor),
    );
  }

  Widget _buildCupertino() {
    if (secondary) {
      return CupertinoButton(
        color: backgroundColor,
        onPressed: _effectiveOnPressed,
        child: _buildContent(),
      );
    }
    return CupertinoButton.filled(
      color: backgroundColor,
      onPressed: _effectiveOnPressed,
      child: _buildContent(),
    );
  }

  Widget _buildMaterial() {
    if (secondary) {
      return OutlinedButton(
        style: _hasColorOverride
            ? OutlinedButton.styleFrom(
                backgroundColor: backgroundColor,
                foregroundColor: foregroundColor,
                side: foregroundColor == null ? null : BorderSide(color: foregroundColor!),
              )
            : null,
        onPressed: _effectiveOnPressed,
        child: _buildContent(),
      );
    }
    return ElevatedButton(
      style: _hasColorOverride
          ? ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
            )
          : null,
      onPressed: _effectiveOnPressed,
      child: _buildContent(),
    );
  }
}
