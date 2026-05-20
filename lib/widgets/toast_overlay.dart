import 'package:flutter/material.dart';

class ToastOverlay {
  static OverlayEntry? _current;

  static void show(BuildContext context, String message, {bool isOk = true}) {
    hide();
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => _ToastWidget(message: message, isOk: isOk),
    );
    _current = entry;
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 3), () {
      hide();
    });
  }

  static void hide() {
    _current?.remove();
    _current = null;
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final bool isOk;

  const _ToastWidget({required this.message, required this.isOk});

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(_controller);
    _offset = Tween<Offset>(begin: const Offset(0, -0.05), end: Offset.zero)
        .animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isOk ? const Color(0xFF1A3A1A) : const Color(0xFF3A1A1A);
    final borderColor = widget.isOk ? const Color(0xFF2D6A2D) : const Color(0xFF6A2D2D);
    final textColor = widget.isOk ? const Color(0xFF7DDA7D) : const Color(0xFFDA7D7D);

    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
      child: Center(
        child: FadeTransition(
          opacity: _opacity,
          child: SlideTransition(
            position: _offset,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: bgColor,
                  border: Border.all(color: borderColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.message,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontFamily: 'DMMono',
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
