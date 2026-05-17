import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ScanImagePreview extends StatefulWidget {
  const ScanImagePreview({
    super.key,
    required this.imageFile,
    required this.isProcessing,
    required this.placeholder,
    required this.icon,
    this.aspectRatio = 16 / 10,
    this.accentColor = AppColors.primary,
  });

  final File? imageFile;
  final bool isProcessing;
  final String placeholder;
  final IconData icon;
  final double aspectRatio;
  final Color accentColor;

  @override
  State<ScanImagePreview> createState() => _ScanImagePreviewState();
}

class _ScanImagePreviewState extends State<ScanImagePreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanLineController;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(ScanImagePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isProcessing) {
      _scanLineController.repeat(reverse: true);
    } else {
      _scanLineController.stop();
    }
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.isProcessing
                ? widget.accentColor
                : Colors.black.withOpacity(0.08),
            width: widget.isProcessing ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.accentColor.withOpacity(
                widget.isProcessing ? 0.2 : 0.08,
              ),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: widget.imageFile != null
                    ? Image.file(
                        widget.imageFile!,
                        key: ValueKey(widget.imageFile!.path),
                        fit: BoxFit.cover,
                      )
                    : _EmptyPlaceholder(
                        key: const ValueKey('empty'),
                        icon: widget.icon,
                        text: widget.placeholder,
                        accentColor: widget.accentColor,
                      ),
              ),
              if (widget.imageFile == null) _ScannerCorners(color: widget.accentColor),
              if (widget.imageFile != null && !widget.isProcessing)
                _ScannerCorners(color: widget.accentColor.withOpacity(0.7)),
              if (widget.isProcessing) ...[
                Container(color: Colors.black.withOpacity(0.45)),
                _ScanLineAnimation(
                  controller: _scanLineController,
                  color: widget.accentColor,
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: widget.accentColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Scanning document…',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'OCR + custom parsing',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder({
    super.key,
    required this.icon,
    required this.text,
    required this.accentColor,
  });

  final IconData icon;
  final String text;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: accentColor),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerCorners extends StatelessWidget {
  const _ScannerCorners({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: CustomPaint(
        painter: _CornerPainter(color: color),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 28.0;
    const inset = 0.0;

    void corner(Offset start, Offset hEnd, Offset vEnd) {
      canvas.drawLine(start, hEnd, paint);
      canvas.drawLine(start, vEnd, paint);
    }

    corner(
      const Offset(inset, inset),
      const Offset(inset + len, inset),
      const Offset(inset, inset + len),
    );
    corner(
      Offset(size.width - inset, inset),
      Offset(size.width - inset - len, inset),
      Offset(size.width - inset, inset + len),
    );
    corner(
      Offset(inset, size.height - inset),
      Offset(inset + len, size.height - inset),
      Offset(inset, size.height - inset - len),
    );
    corner(
      Offset(size.width - inset, size.height - inset),
      Offset(size.width - inset - len, size.height - inset),
      Offset(size.width - inset, size.height - inset - len),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScanLineAnimation extends StatelessWidget {
  const _ScanLineAnimation({
    required this.controller,
    required this.color,
  });

  final AnimationController controller;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Align(
          alignment: Alignment(0, -1 + 2 * controller.value),
          child: Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0),
                  color,
                  color.withOpacity(0),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.6),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
