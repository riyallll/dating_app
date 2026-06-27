import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class RoseButton extends StatefulWidget {
  final VoidCallback onTap;
  final double size;

  const RoseButton({super.key, required this.onTap, this.size = 56});

  @override
  State<RoseButton> createState() => _RoseButtonState();
}

class _RoseButtonState extends State<RoseButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.cardBg,
            boxShadow: [
              // BoxShadow(
              //   color: AppColors.cardBg,
              //   blurRadius: 15,
              //   spreadRadius: 2,
              //   offset: Offset(0, 8),
              // ),
            ],
          ),
          child: const Center(
            child: Text('🌹', style: TextStyle(fontSize: 24)),
          ),
        ),
      ),
    );
  }
}
