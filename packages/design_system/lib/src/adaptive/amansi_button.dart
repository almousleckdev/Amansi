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
    this.pill = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool secondary;
  final bool pill;
  final Color? backgroundColor;
  final Color? foregroundColor;

  bool get _hasColorOverride =>
      backgroundColor != null || foregroundColor != null;

  static const _buttonHeight = 44.0;
  static const _pillHeight = 46.0;
  static const _pillRadius = _pillHeight / 2;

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
            foregroundColor ??
                (secondary ? AmansiColors.primary : AmansiColors.surface),
          ),
        ),
      );
    }
    return Text(
      label,
      style: TextStyle(
        color: foregroundColor,
        fontSize: pill ? 15 : null,
        fontWeight: pill ? FontWeight.w700 : null,
      ),
    );
  }

  Widget _buildCupertino() {
    if (secondary) {
      final button = CupertinoButton(
        color: backgroundColor,
        borderRadius: pill ? BorderRadius.circular(_pillRadius) : null,
        minimumSize: Size(0, pill ? _pillHeight : _buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        onPressed: _effectiveOnPressed,
        child: _buildContent(),
      );
      if (!pill) return button;
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_pillRadius),
          border: Border.all(
            color: foregroundColor ?? AmansiColors.shimmerBase,
          ),
        ),
        child: button,
      );
    }
    return CupertinoButton.filled(
      color: backgroundColor,
      borderRadius: pill ? BorderRadius.circular(_pillRadius) : null,
      minimumSize: Size(0, pill ? _pillHeight : _buttonHeight),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      onPressed: _effectiveOnPressed,
      child: _buildContent(),
    );
  }

  Widget _buildMaterial() {
    if (secondary) {
      return OutlinedButton(
        style: _hasColorOverride || pill
            ? OutlinedButton.styleFrom(
                backgroundColor: backgroundColor,
                foregroundColor: foregroundColor,
                side: foregroundColor == null
                    ? null
                    : BorderSide(color: foregroundColor!),
                shape: pill ? const StadiumBorder() : null,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size(64, pill ? _pillHeight : _buttonHeight),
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
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: Size(64, pill ? _pillHeight : _buttonHeight),
        shape: pill ? const StadiumBorder() : null,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      onPressed: _effectiveOnPressed,
      child: _buildContent(),
    );
  }
}
