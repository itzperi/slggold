import 'package:flutter/material.dart';

class SLGTextField extends StatefulWidget {
  final String hint;
  final String? label;
  final TextEditingController? controller;
  final bool obscure;
  final bool obscureText;
  final Widget? suffix;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final int? maxLength;
  final TextInputType keyboardType;
  final bool isReadOnly;
  final VoidCallback? onTap;
  final int maxLines;

  const SLGTextField({
    super.key,
    required this.hint,
    this.label,
    this.controller,
    this.obscure = false,
    this.obscureText = false,
    this.suffix,
    this.suffixIcon,
    this.prefixIcon,
    this.onChanged,
    this.validator,
    this.maxLength,
    this.keyboardType = TextInputType.text,
    this.isReadOnly = false,
    this.onTap,
    this.maxLines = 1,
  });

  @override
  State<SLGTextField> createState() => _SLGTextFieldState();
}

class _SLGTextFieldState extends State<SLGTextField> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: const TextStyle(fontFamily: 'DMSans', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF4F4634))),
          const SizedBox(height: 6),
        ],
        Focus(
          onFocusChange: (focused) => setState(() => _isFocused = focused),
          child: Container(
            decoration: BoxDecoration(
              color: widget.isReadOnly ? const Color(0xFFF3F4F6) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isFocused ? const Color(0xFFD4A017) : const Color(0xFFE5E7EB),
                width: _isFocused ? 1.5 : 1.0,
              ),
            ),
            child: TextFormField(
              controller: widget.controller,
              obscureText: widget.obscure || widget.obscureText,
              onChanged: widget.onChanged,
              validator: widget.validator,
              maxLength: widget.maxLength,
              keyboardType: widget.keyboardType,
              readOnly: widget.isReadOnly,
              onTap: widget.onTap,
              maxLines: widget.maxLines,
              style: const TextStyle(
                fontFamily: 'DMSans',
                fontSize: 15,
                color: Color(0xFF1A1A2E),
              ),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: const TextStyle(
                  fontFamily: 'DMSans',
                  color: Color(0xFF9CA3AF),
                ),
                counterText: '',
                prefixIcon: widget.prefixIcon,
                suffixIcon: widget.suffixIcon ?? widget.suffix,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
