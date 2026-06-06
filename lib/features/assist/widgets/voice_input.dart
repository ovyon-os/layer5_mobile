import 'package:flutter/material.dart';
import 'dart:async';

class VoiceInputButton extends StatefulWidget {
  final VoidCallback onTextSubmitted;
  final TextEditingController controller;

  const VoiceInputButton({
    super.key,
    required this.onTextSubmitted,
    required this.controller,
  });

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton> {
  bool _isListening = false;

  void _toggleListening() {
    setState(() => _isListening = !_isListening);
    if (_isListening) {
      _simulateVoiceInput();
    }
  }

  void _simulateVoiceInput() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _isListening) {
        widget.controller.text = 'Allume les lumières du salon';
        setState(() => _isListening = false);
        widget.onTextSubmitted();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IconButton(
      onPressed: _toggleListening,
      icon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _isListening
              ? theme.colorScheme.error
              : theme.colorScheme.primaryContainer,
        ),
        child: Icon(
          _isListening ? Icons.mic : Icons.mic_none,
          color: _isListening
              ? theme.colorScheme.onError
              : theme.colorScheme.primary,
        ),
      ),
    );
  }
}
