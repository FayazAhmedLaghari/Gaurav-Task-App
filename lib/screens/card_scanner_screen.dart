import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/card_details.dart';
import '../parsers/card_parser.dart';
import '../services/ocr_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import '../widgets/scan_image_preview.dart';
import '../widgets/scan_result_panel.dart';
import '../widgets/scanner_action_bar.dart';

class CardScannerScreen extends StatefulWidget {
  const CardScannerScreen({super.key});

  @override
  State<CardScannerScreen> createState() => _CardScannerScreenState();
}

class _CardScannerScreenState extends State<CardScannerScreen> {
  final _picker = ImagePicker();
  final _ocr = OcrService();

  File? _imageFile;
  CardDetails? _details;
  bool _isProcessing = false;
  String? _scanError;

  static const _accent = AppColors.cardGradientStart;

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 90,
      );
      if (picked == null) return;

      setState(() {
        _imageFile = File(picked.path);
        _details = null;
        _scanError = null;
        _isProcessing = true;
      });

      await _processImage(File(picked.path));
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _scanError = 'Failed to capture image. Please try again.';
      });
    }
  }

  Future<void> _processImage(File file) async {
    try {
      final rawText = await _ocr.recognizeFromFile(file);
      final parsed = parseCard(rawText);

      setState(() {
        _isProcessing = false;
        if (!parsed.hasData) {
          _scanError = parsed.errorMessage ?? 'No card data found in scan.';
          _details = null;
        } else {
          _details = parsed;
          _scanError = parsed.errorMessage;
        }
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _scanError = 'OCR failed. Try better lighting or a steadier shot.';
        _details = null;
      });
    }
  }

  void _reset() {
    setState(() {
      _imageFile = null;
      _details = null;
      _scanError = null;
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Card Scanner'),
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_back_rounded, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_imageFile != null)
            IconButton(
              onPressed: _isProcessing ? null : _reset,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.refresh_rounded, size: 20),
              ),
              tooltip: 'Scan again',
            ),
        ],
      ),
      body: GradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              ScanImagePreview(
                imageFile: _imageFile,
                isProcessing: _isProcessing,
                placeholder: 'Position your card inside the frame',
                icon: Icons.credit_card_rounded,
                accentColor: _accent,
              ),
              const SizedBox(height: 20),
              ScannerActionBar(
                isProcessing: _isProcessing,
                accentColor: _accent,
                onCamera: () => _pickImage(ImageSource.camera),
                onGallery: () => _pickImage(ImageSource.gallery),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Tap a field to copy • Numbers are masked',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary.withOpacity(0.8),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: _buildResultSection(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    if (_isProcessing) {
      return const SizedBox.shrink(key: ValueKey('loading'));
    }
    if (_scanError != null && _details == null) {
      return ScanResultPanel(
        key: const ValueKey('error'),
        title: 'Scan Failed',
        fields: const [],
        errorMessage: _scanError,
        accentColor: _accent,
      );
    }
    if (_details != null) {
      return _buildResult(_details!);
    }
    return const SizedBox.shrink(key: ValueKey('empty'));
  }

  Widget _buildResult(CardDetails details) {
    final isValid = details.isValid;

    return ScanResultPanel(
      key: const ValueKey('success'),
      title: 'Extracted Card Details',
      accentColor: _accent,
      successMessage: isValid ? 'Card verified with Luhn algorithm' : null,
      warningMessage: details.cardNumber != null && !isValid
          ? details.errorMessage
          : null,
      fields: [
        ScanField(
          label: 'Card Number',
          value: details.maskedCardNumber,
          icon: Icons.credit_card,
          highlight: true,
        ),
        ScanField(
          label: 'Expiry Date',
          value: details.expiryDate,
          icon: Icons.calendar_today_outlined,
        ),
        ScanField(
          label: 'Card Holder',
          value: details.cardHolderName,
          icon: Icons.person_outline_rounded,
        ),
        ScanField(
          label: 'Luhn Valid',
          value: details.cardNumber != null ? (isValid ? 'Yes ✓' : 'No ✗') : null,
          icon: Icons.verified_user_outlined,
        ),
      ],
    );
  }
}
