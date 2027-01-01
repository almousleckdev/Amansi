import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../adaptive/amansi_platform.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_input_style.dart';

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

  bool get _plain => style != AmansiInputStyle.underline;

  bool get _search => style == AmansiInputStyle.search;

  TextStyle get _textStyle => _search
      ? const TextStyle(fontSize: 13, height: 1.2, fontWeight: FontWeight.w400)
      : _plain
      ? const TextStyle(fontSize: 14, fontWeight: FontWeight.w400)
      : const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.8);

  TextStyle get _hintStyle => _plain
      ? TextStyle(
          color: Colors.grey.shade500,
          fontSize: _search ? 13 : 14,
          height: _search ? 1.2 : null,
          fontWeight: FontWeight.normal,
        )
      : const TextStyle(color: AmansiColors.hint, fontSize: 14, fontWeight: FontWeight.normal);

  EdgeInsets get _padding =>
      _search ? EdgeInsets.zero : EdgeInsets.symmetric(vertical: _plain ? AmansiSpacing.s : AmansiSpacing.m);

  static const _searchLineHeight = 18.0;

  static void _closeKeyboard(PointerDownEvent _) => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    final field = isCupertinoPlatform(context) ? _cupertino() : _material();
    return _search
        ? SizedBox(
            height: MediaQuery.textScalerOf(context).scale(_searchLineHeight),
            child: Center(child: field),
          )
        : field;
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
          onTapOutside: _closeKeyboard,
          textInputAction: textInputAction,
          focusNode: focusNode,
          readOnly: readOnly,
          autofocus: autofocus,
          minLines: minLines,
          maxLines: obscureText ? 1 : maxLines,
          maxLength: maxLength,
          padding: _padding,
          textAlignVertical: TextAlignVertical.center,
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
      onTapOutside: _closeKeyboard,
      minLines: minLines,
      maxLines: obscureText ? 1 : maxLines,
      maxLength: maxLength,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
      style: _textStyle,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: _hintStyle,
        errorText: errorText,
        isDense: _plain,
        isCollapsed: _search,
        contentPadding: _padding,
        prefixIconConstraints: prefix != null ? const BoxConstraints(minWidth: 0, minHeight: 0) : null,
        prefixIcon: prefix != null
            ? Padding(
                padding: const EdgeInsets.only(right: AmansiSpacing.s),
                child: prefix,
              )
            : null,
        suffixIconConstraints: suffix != null ? const BoxConstraints(minWidth: 0, minHeight: 0) : null,
        suffixIcon: suffix != null
            ? Padding(
                padding: const EdgeInsets.only(right: AmansiSpacing.m - 4),
                child: suffix,
              )
            : null,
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
