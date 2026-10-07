import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_input_style.dart';
import 'amansi_input.dart';
import 'amansi_otp_input_controller.dart';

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
    widget.controller.textController.addListener(_onTextChanged);
    _focusNode.addListener(() {
      setState(() {});
    });
  }
  
  @override
  void didUpdateWidget(AmansiOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.textController.removeListener(_onTextChanged);
      widget.controller.textController.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.textController.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = widget.controller.textController.text;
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
            Opacity(
              opacity: 0,
              child: AmansiInput(
                hintText: '',
                controller: widget.controller.textController,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                maxLength: widget.length,
                autofocus: true,
                style: AmansiInputStyle.plain,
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
                    height: 52,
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
                                fontSize: 22,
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
