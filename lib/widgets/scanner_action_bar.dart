import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class ScannerActionBar extends StatelessWidget {
  const ScannerActionBar({
    super.key,
    required this.onCamera,
    required this.onGallery,
    required this.isProcessing,
    this.accentColor = AppColors.primary,
  });

  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final bool isProcessing;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: 'Camera',
            icon: Icons.camera_alt_rounded,
            isPrimary: true,
            accentColor: accentColor,
            onTap: isProcessing ? null : onCamera,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            label: 'Gallery',
            icon: Icons.photo_library_rounded,
            isPrimary: false,
            accentColor: accentColor,
            onTap: isProcessing ? null : onGallery,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isPrimary;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 100),
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.5,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: widget.isPrimary
                  ? LinearGradient(
                      colors: [
                        widget.accentColor,
                        widget.accentColor.withOpacity(0.85),
                      ],
                    )
                  : null,
              color: widget.isPrimary ? null : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: widget.isPrimary
                  ? null
                  : Border.all(
                      color: widget.accentColor.withOpacity(0.3),
                    ),
              boxShadow: [
                if (widget.isPrimary)
                  BoxShadow(
                    color: widget.accentColor.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                else
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  size: 22,
                  color: widget.isPrimary ? Colors.white : widget.accentColor,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color:
                        widget.isPrimary ? Colors.white : widget.accentColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
