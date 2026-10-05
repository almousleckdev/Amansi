import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../adaptive/amansi_platform.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

enum AmansiInputStyle { underline, plain }

class AmansiInput extends StatelessWidget {
  const AmansiInput({
    super.key,
    required this.hintText,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.textInputAction,
    this.focusNode,
    this.readOnly = false,
    this.autofocus = false,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.errorText,
    this.prefix,
    this.suffix,
    this.style = AmansiInputStyle.underline,
  });

  final String hintText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool readOnly;
  final bool autofocus;
  final int? minLines;
  final int maxLines;
  final int? maxLength;
  final String? errorText;
  final Widget? prefix;
  final Widget? suffix;
  final AmansiInputStyle style;

  bool get _plain => style == AmansiInputStyle.plain;

  TextStyle get _textStyle => _plain
      ? const TextStyle(fontSize: 14, fontWeight: FontWeight.w400)
      : const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.8);

  TextStyle get _hintStyle => _plain
      ? TextStyle(color: Colors.grey.shade500, fontSize: 14, fontWeight: FontWeight.normal)
      : const TextStyle(color: Color(0xFFCCCCCC), fontSize: 14, fontWeight: FontWeight.normal);

  EdgeInsets get _padding => EdgeInsets.symmetric(vertical: _plain ? AmansiSpacing.s : AmansiSpacing.m);

  @override
  Widget build(BuildContext context) {
    return isCupertinoPlatform(context) ? _cupertino() : _material();
  }

  Widget _cupertino() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CupertinoTextField(
          controller: controller,
          placeholder: hintText,
          placeholderStyle: _hintStyle,
          style: _textStyle,
          keyboardType: keyboardType,
          obscureText: obscureText,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onTap: onTap,
          textInputAction: textInputAction,
          focusNode: focusNode,
          readOnly: readOnly,
          autofocus: autofocus,
          minLines: minLines,
          maxLines: obscureText ? 1 : maxLines,
          maxLength: maxLength,
          padding: _padding,
          prefix: prefix,
          suffix: suffix,
          decoration: _plain
              ? null
              : BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: errorText == null ? Colors.grey.shade300 : AmansiColors.danger),
                  ),
                ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: AmansiSpacing.xs),
            child: Text(errorText!, style: const TextStyle(color: AmansiColors.danger, fontSize: 12)),
          ),
      ],
    );
  }

  Widget _material() {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      focusNode: focusNode,
      readOnly: readOnly,
      onTap: onTap,
      minLines: minLines,
      maxLines: obscureText ? 1 : maxLines,
      maxLength: maxLength,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
      style: _textStyle,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: _hintStyle,
        errorText: errorText,
        isDense: _plain,
        contentPadding: _padding,
        prefixIconConstraints: prefix != null ? const BoxConstraints(minWidth: 0, minHeight: 0) : null,
        prefixIcon: prefix != null ? Padding(padding: const EdgeInsets.only(right: AmansiSpacing.s), child: prefix) : null,
        suffixIconConstraints: suffix != null ? const BoxConstraints(minWidth: 0, minHeight: 0) : null,
        suffixIcon: suffix != null ? Padding(padding: const EdgeInsets.only(right: AmansiSpacing.m - 4), child: suffix) : null,
        border: _plain ? InputBorder.none : null,
        enabledBorder: _plain
            ? InputBorder.none
            : UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300, width: 1)),
        focusedBorder: _plain
            ? InputBorder.none
            : const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 1)),
        errorBorder: _plain
            ? InputBorder.none
            : const UnderlineInputBorder(borderSide: BorderSide(color: Colors.red, width: 1)),
      ),
    );
  }
}
