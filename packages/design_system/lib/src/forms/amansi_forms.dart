import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens/amansi_spacing.dart';
import '../tokens/amansi_colors.dart';

class AmansiTextField extends StatelessWidget {
  const AmansiTextField({
    super.key,
    this.label,
    required this.hintText,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.errorText,
    this.inputFormatters,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.textInputAction,
    this.onSubmitted,
    this.dense = false,
    this.autofocus = false,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
  });

  final String? label;
  final String hintText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool dense;
  final bool autofocus;
  final FocusNode? focusNode;
  final bool readOnly;
  final VoidCallback? onTap;
  final int? minLines;
  final int maxLines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.xs),
        ],
        TextField(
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
          style: dense
              ? const TextStyle(fontSize: 15, fontWeight: FontWeight.w400)
              : const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, letterSpacing: 1.2),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: dense
                ? TextStyle(color: Colors.grey.shade500, fontSize: 15, fontWeight: FontWeight.normal)
                : const TextStyle(color: Color(0xFFCCCCCC), fontSize: 18, fontWeight: FontWeight.normal),
            errorText: errorText,
            isDense: dense,
            contentPadding: dense
                ? const EdgeInsets.symmetric(vertical: 8)
                : const EdgeInsets.symmetric(vertical: 16),
            prefixIconConstraints: prefixIcon != null ? const BoxConstraints(minWidth: 0, minHeight: 0) : null,
            prefixIcon: prefixIcon != null ? Padding(
              padding: const EdgeInsets.only(right: 8),
              child: prefixIcon,
            ) : null,
            suffixIconConstraints: suffixIcon != null ? const BoxConstraints(minWidth: 0, minHeight: 0) : null,
            suffixIcon: suffixIcon != null ? Padding(
              padding: const EdgeInsets.only(right: 12),
              child: suffixIcon,
            ) : null,
            border: dense ? InputBorder.none : null,
            enabledBorder: dense
                ? InputBorder.none
                : UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300, width: 1)),
            focusedBorder: dense
                ? InputBorder.none
                : const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 1)),
            errorBorder: dense
                ? InputBorder.none
                : const UnderlineInputBorder(borderSide: BorderSide(color: Colors.red, width: 1)),
          ),
        ),
      ],
    );
  }
}

class AmansiConsentCheckbox extends StatefulWidget {
  const AmansiConsentCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.controller,
    this.promptMessage,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;
  final InlineSpan label;
  final AmansiConsentCheckboxController? controller;
  final String? promptMessage;

  @override
  State<AmansiConsentCheckbox> createState() => _AmansiConsentCheckboxState();
}

class _AmansiConsentCheckboxState extends State<AmansiConsentCheckbox> {
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onPrompt);
  }

  @override
  void didUpdateWidget(AmansiConsentCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onPrompt);
      widget.controller?.addListener(_onPrompt);
    }
    if (widget.value && _showError) {
      _showError = false;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onPrompt);
    super.dispose();
  }

  void _onPrompt() {
    if (!widget.value && mounted) {
      setState(() {
        _showError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Checkbox(
              value: widget.value,
              onChanged: (val) {
                if (val == true && _showError) {
                  setState(() => _showError = false);
                }
                widget.onChanged(val);
              },
              isError: _showError,
            ),
            Expanded(child: Text.rich(widget.label)),
          ],
        ),
        if (_showError && widget.promptMessage != null)
          Padding(
            padding: const EdgeInsets.only(left: 48.0, top: 4.0),
            child: Text(
              widget.promptMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class AmansiConsentCheckboxController extends ChangeNotifier {
  void promptForConsent() {
    notifyListeners();
  }
}

class AmansiOtpInputController {
  final _textController = TextEditingController();
  
  void clear() {
    _textController.clear();
  }
}

class AmansiOtpInput extends StatefulWidget {
  const AmansiOtpInput({
    super.key,
    required this.length,
    required this.controller,
    required this.onCompleted,
    this.errorText,
  });

  final int length;
  final AmansiOtpInputController controller;
  final ValueChanged<String> onCompleted;
  final String? errorText;

  @override
  State<AmansiOtpInput> createState() => _AmansiOtpInputState();
}

class _AmansiOtpInputState extends State<AmansiOtpInput> {
  final FocusNode _focusNode = FocusNode();
  String _currentText = '';

  @override
  void initState() {
    super.initState();
    widget.controller._textController.addListener(_onTextChanged);
    _focusNode.addListener(() {
      setState(() {});
    });
  }
  
  @override
  void didUpdateWidget(AmansiOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller._textController.removeListener(_onTextChanged);
      widget.controller._textController.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller._textController.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = widget.controller._textController.text;
    if (text != _currentText) {
      setState(() {
        _currentText = text;
      });
      if (text.length == widget.length) {
        widget.onCompleted(text);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Invisible TextField to handle native keyboard, autofill, etc.
            Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller._textController,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                maxLength: widget.length,
                autofocus: true,
                showCursor: false,
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                ),
              ),
            ),
            // Visible Custom UI
            GestureDetector(
              onTap: () => _focusNode.requestFocus(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(widget.length, (index) {
                  final isFocused = _focusNode.hasFocus && _currentText.length == index;
                  final hasValue = index < _currentText.length;
                  final char = hasValue ? _currentText[index] : '';
                  
                  return Container(
                    width: 50,
                    height: 60,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: (hasValue || isFocused) ? Colors.black : Colors.grey.shade400,
                          width: (hasValue || isFocused) ? 2.0 : 1.0,
                        ),
                      ),
                    ),
                    child: Center(
                      child: isFocused
                          ? const _Cursor()
                          : Text(
                              char,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(widget.errorText!, style: const TextStyle(color: Colors.red)),
          ),
      ],
    );
  }
}

class _Cursor extends StatefulWidget {
  const _Cursor();

  @override
  State<_Cursor> createState() => _CursorState();
}

class _CursorState extends State<_Cursor> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2,
        height: 32,
        color: AmansiColors.primary,
      ),
    );
  }
}

class AmansiCountdownLink extends StatefulWidget {
  const AmansiCountdownLink({
    super.key,
    required this.label,
    required this.duration,
    required this.countdownLabelBuilder,
    required this.onPressed,
  });

  final String label;
  final Duration duration;
  final String Function(int) countdownLabelBuilder;
  final VoidCallback? onPressed;

  @override
  State<AmansiCountdownLink> createState() => _AmansiCountdownLinkState();
}

class _AmansiCountdownLinkState extends State<AmansiCountdownLink> {
  Timer? _timer;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _remainingSeconds = widget.duration.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _remainingSeconds--);
      if (_remainingSeconds <= 0) timer.cancel();
    });
  }

  void _handlePressed() {
    widget.onPressed?.call();
    setState(_startCountdown);
  }

  @override
  Widget build(BuildContext context) {
    final isCountingDown = _remainingSeconds > 0;
    if (isCountingDown) {
      return TextButton(
        onPressed: null,
        child: Text(
          widget.countdownLabelBuilder(_remainingSeconds),
          style: const TextStyle(color: AmansiColors.textMuted),
        ),
      );
    }
    return TextButton(
      onPressed: widget.onPressed == null ? null : _handlePressed,
      child: Text(
        widget.label,
        style: TextStyle(
          color: widget.onPressed == null ? AmansiColors.textMuted : AmansiColors.primary,
        ),
      ),
    );
  }
}
