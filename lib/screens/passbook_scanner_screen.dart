import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/bank_details.dart';
import '../parsers/passbook_parser.dart';
import '../services/ocr_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';
import '../widgets/scan_image_preview.dart';
import '../widgets/scan_result_panel.dart';
import '../widgets/scanner_action_bar.dart';

class PassbookScannerScreen extends StatefulWidget {
  const PassbookScannerScreen({super.key});

  @override
  State<PassbookScannerScreen> createState() => _PassbookScannerScreenState();
}

class _PassbookScannerScreenState extends State<PassbookScannerScreen> {
  final _picker = ImagePicker();
  final _ocr = OcrService();

  File? _imageFile;
  BankDetails? _details;
  bool _isProcessing = false;
  String? _scanError;

  static const _accent = AppColors.passbookGradientStart;

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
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
        _scanError = 'Failed to load image. Please try again.';
      });
    }
  }

  Future<void> _processImage(File file) async {
    try {
      final rawText = await _ocr.recognizeFromFile(file);
      final parsed = parsePassbook(rawText);

      setState(() {
        _isProcessing = false;
        if (!parsed.hasData) {
          _scanError =
              parsed.errorMessage ?? 'No bank details found in document.';
          _details = null;
        } else {
          _details = parsed;
          _scanError = null;
        }
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _scanError = 'OCR failed. Try a clearer, well-lit photo.';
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

  String? _maskAccountNumber(String? number) {
    if (number == null || number.length < 4) return number;
    final visible = number.substring(number.length - 4);
    return '•••• •••• $visible';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Passbook Scanner'),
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
                placeholder: 'Capture or upload a passbook page',
                icon: Icons.menu_book_rounded,
                aspectRatio: 3 / 4,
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
                  'Tap a field to copy • Account number is masked',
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

  Widget _buildResult(BankDetails details) {
    return ScanResultPanel(
      key: const ValueKey('success'),
      title: 'Extracted Bank Details',
      accentColor: _accent,
      successMessage: 'Document parsed successfully',
      fields: [
        ScanField(
          label: 'Account Holder',
          value: details.accountHolderName,
          icon: Icons.person_outline_rounded,
        ),
        ScanField(
          label: 'Account Number',
          value: _maskAccountNumber(details.accountNumber),
          icon: Icons.numbers_rounded,
          highlight: true,
        ),
        ScanField(
          label: 'IFSC Code',
          value: details.ifscCode,
          icon: Icons.account_balance_outlined,
        ),
      ],
    );
  }
}
