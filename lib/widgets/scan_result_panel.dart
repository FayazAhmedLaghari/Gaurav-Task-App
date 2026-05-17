import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class ScanResultPanel extends StatefulWidget {
  const ScanResultPanel({
    super.key,
    required this.title,
    required this.fields,
    this.errorMessage,
    this.warningMessage,
    this.successMessage,
    this.accentColor = AppColors.primary,
  });

  final String title;
  final List<ScanField> fields;
  final String? errorMessage;
  final String? warningMessage;
  final String? successMessage;
  final Color accentColor;

  @override
  State<ScanResultPanel> createState() => _ScanResultPanelState();
}

class _ScanResultPanelState extends State<ScanResultPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor.withOpacity(0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.accentColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.verified_outlined,
                        color: widget.accentColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (widget.successMessage != null) ...[
                  _StatusBanner(
                    message: widget.successMessage!,
                    icon: Icons.check_circle_outline,
                    background: const Color(0xFFDCFCE7),
                    foreground: const Color(0xFF166534),
                  ),
                  const SizedBox(height: 12),
                ],
                if (widget.errorMessage != null) ...[
                  _StatusBanner(
                    message: widget.errorMessage!,
                    icon: Icons.error_outline_rounded,
                    background: const Color(0xFFFEE2E2),
                    foreground: const Color(0xFFB91C1C),
                  ),
                  const SizedBox(height: 12),
                ],
                if (widget.warningMessage != null) ...[
                  _StatusBanner(
                    message: widget.warningMessage!,
                    icon: Icons.warning_amber_rounded,
                    background: const Color(0xFFFEF3C7),
                    foreground: const Color(0xFFB45309),
                  ),
                  const SizedBox(height: 12),
                ],
                ...widget.fields.asMap().entries.map((entry) {
                  final index = entry.key;
                  final field = entry.value;
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 300 + index * 80),
                    curve: Curves.easeOut,
                    builder: (context, value, child) => Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 12 * (1 - value)),
                        child: child,
                      ),
                    ),
                    child: _ResultFieldRow(
                      field: field,
                      accentColor: widget.accentColor,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ScanField {
  const ScanField({
    required this.label,
    this.value,
    this.icon,
    this.highlight = false,
  });

  final String label;
  final String? value;
  final IconData? icon;
  final bool highlight;
}

class _ResultFieldRow extends StatelessWidget {
  const _ResultFieldRow({
    required this.field,
    required this.accentColor,
  });

  final ScanField field;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final hasValue = field.value != null && field.value!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: field.highlight
            ? accentColor.withOpacity(0.06)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: hasValue
              ? () {
                  Clipboard.setData(ClipboardData(text: field.value!));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${field.label} copied'),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                if (field.icon != null) ...[
                  Icon(field.icon, size: 20, color: accentColor),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        field.label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        field.value ?? '—',
                        style: TextStyle(
                          fontSize: field.highlight ? 18 : 15,
                          fontWeight: FontWeight.w700,
                          color: hasValue
                              ? AppColors.textPrimary
                              : AppColors.textSecondary.withOpacity(0.5),
                          letterSpacing: field.highlight ? 1.2 : 0,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasValue)
                  Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.message,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String message;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: foreground,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
