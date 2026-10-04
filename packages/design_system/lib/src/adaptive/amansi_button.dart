import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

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
    return isCupertinoPlatform(context) ? _buildCupertino() : _buildMaterial();
  }

  Widget _buildContent() {
    if (loading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator.adaptive(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            foregroundColor ?? (secondary ? AmansiColors.primary : AmansiColors.surface),
          ),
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
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AmansiColors.primary,
        foregroundColor: foregroundColor ?? AmansiColors.surface,
        disabledBackgroundColor: AmansiColors.shimmerBase,
        disabledForegroundColor: AmansiColors.textMuted,
        elevation: 0,
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      onPressed: _effectiveOnPressed,
      child: _buildContent(),
    );
  }
}
