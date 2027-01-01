import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_input.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.placeholder,
    this.errorText,
    this.autofocus = false,
    this.textInputAction,
    this.onSubmitted,
    this.focusNode,
  });

  final TextEditingController controller;
  final String placeholder;
  final String? errorText;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller.text.isNotEmpty;
    return AmansiInput(
      controller: widget.controller,
      hintText: widget.placeholder,
      obscureText: _obscure,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      focusNode: widget.focusNode,
      errorText: widget.errorText,
      suffix: hasText
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: widget.controller.clear,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: AmansiIcon(AmansiIcons.close, size: 20, color: AmansiColors.hint),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _obscure = !_obscure),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, right: 12),
                    child: AmansiIcon(
                      _obscure ? AmansiIcons.eyeOff : AmansiIcons.eye,
                      size: 24,
                      color: AmansiColors.hint,
                    ),
                  ),
                ),
              ],
            )
          : null,
    );
  }
}
