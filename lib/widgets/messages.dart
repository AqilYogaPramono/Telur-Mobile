import 'dart:async';

import 'package:flutter/material.dart';

String formatErrorMessage(Object error) {
  var text = (error is String ? error : error.toString()).trim();
  text = text.replaceFirst(RegExp(r'^[A-Za-z]*Exception:\s*'), '');
  return text.trim();
}

class AppMessage extends StatefulWidget {
  const AppMessage({
    super.key,
    required this.message,
    required this.onDismiss,
    this.isError = true,
  });

  final String message;
  final VoidCallback onDismiss;
  final bool isError;

  @override
  State<AppMessage> createState() => _AppMessageState();
}

class _AppMessageState extends State<AppMessage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  Timer? _autoHideTimer;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
    _startAutoHideTimer();
  }

  @override
  void didUpdateWidget(covariant AppMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message) {
      _dragOffset = 0;
      _startAutoHideTimer();
      if (!_controller.isCompleted) {
        _controller.forward();
      }
    }
  }

  void _startAutoHideTimer() {
    _autoHideTimer?.cancel();
    _autoHideTimer = Timer(const Duration(seconds: 3), _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    _autoHideTimer?.cancel();
    _controller.reverse().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _autoHideTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bgColor = widget.isError ? const Color(0xFFFFEBEE) : const Color(0xFFE9F1E3);
    final fgColor = widget.isError ? const Color(0xFFC62828) : const Color(0xFF2F4A2B);
    final borderColor = widget.isError ? const Color(0xFFEF9A9A) : const Color(0xFFB8C9A8);

    return Positioned(
      top: topPadding + 8,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slideAnimation,
        child: GestureDetector(
          onVerticalDragUpdate: (details) {
            if (details.delta.dy < 0) {
              setState(() => _dragOffset += details.delta.dy);
            }
          },
          onVerticalDragEnd: (details) {
            final velocity = details.velocity.pixelsPerSecond.dy;
            if (_dragOffset < -40 || velocity < -400) {
              _dismiss();
            } else {
              setState(() => _dragOffset = 0);
            }
          },
          child: Transform.translate(
            offset: Offset(0, _dragOffset),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  formatErrorMessage(widget.message),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: fgColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
