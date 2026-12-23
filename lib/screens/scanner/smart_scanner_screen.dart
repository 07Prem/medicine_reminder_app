import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_constants.dart';
import '../../models/scanner_models.dart';
import '../../services/scanner_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive_container.dart';
import 'scanner_review_screen.dart';

class SmartScannerScreen extends StatefulWidget {
  final ScannerMode initialMode;

  const SmartScannerScreen({
    super.key,
    this.initialMode = ScannerMode.package,
  });

  @override
  State<SmartScannerScreen> createState() => _SmartScannerScreenState();
}

class _SmartScannerScreenState extends State<SmartScannerScreen> {
  late ScannerMode _currentMode;
  Uint8List? _imageBytes;
  String? _imagePath;
  bool _isProcessing = false;
  String _processingStatus = '';
  int _imageRotationQuarterTurns = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _currentMode = widget.initialMode;
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() {
      _errorMessage = null;
    });

    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );

      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imagePath = picked.path;
          _imageRotationQuarterTurns = 0;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      setState(() {
        _errorMessage = 'Could not access ${source == ImageSource.camera ? 'camera' : 'gallery'}. Check device permissions or try gallery.';
      });
    }
  }

  void _rotateImage() {
    setState(() {
      _imageRotationQuarterTurns = (_imageRotationQuarterTurns + 1) % 4;
    });
  }

  void _clearImage() {
    setState(() {
      _imageBytes = null;
      _imagePath = null;
      _imageRotationQuarterTurns = 0;
      _errorMessage = null;
    });
  }

  Future<void> _showInvalidScanDialog(String title, String message) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error_outline_rounded, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Expanded(child: Text(title)),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
              child: const Text('Choose Gallery'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
              child: const Text('Retake Photo'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _processScan({String? presetText}) async {
    if (_imageBytes == null && presetText == null) {
      setState(() {
        _errorMessage = 'Please capture or select an image to scan.';
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
      _processingStatus = 'Reading text with on-device OCR...';
    });

    try {
      final effectiveBytes = _imageBytes ?? Uint8List(0);

      if (_currentMode == ScannerMode.package) {
        final result = await ScannerService.scanMedicinePackage(
          imageBytes: effectiveBytes,
          imagePath: _imagePath,
          rawInputText: presetText,
        );

        if (!mounted) return;
        setState(() => _isProcessing = false);

        final confirmedResult = await Navigator.push<dynamic>(
          context,
          MaterialPageRoute(
            builder: (context) => ScannerReviewScreen.forPackage(
              packageResult: result,
            ),
          ),
        );

        if (confirmedResult != null && mounted) {
          Navigator.pop(context, confirmedResult);
        }
      } else {
        final result = await ScannerService.scanDoctorPrescription(
          imageBytes: effectiveBytes,
          imagePath: _imagePath,
          rawInputText: presetText,
        );

        if (!mounted) return;
        setState(() => _isProcessing = false);

        final confirmedResult = await Navigator.push<dynamic>(
          context,
          MaterialPageRoute(
            builder: (context) => ScannerReviewScreen.forPrescription(
              prescriptionResult: result,
            ),
          ),
        );

        if (confirmedResult != null && mounted) {
          Navigator.pop(context, confirmedResult);
        }
      }
    } on InvalidScanException catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _errorMessage = e.message;
        });
        await _showInvalidScanDialog(e.title, e.message);
      }
    } catch (e) {
      debugPrint('Error processing scan: $e');
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _errorMessage = 'Scan processing error: $e';
        });
      }
    }
  }

  void _showTestSampleDialog() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.science_outlined, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Load Test Sample',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Instantly test the OCR extraction, uncertainty flagging, and catalogue matching without needing physical medicine packaging or camera.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppConstants.paddingM),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  leading: const Icon(Icons.medication),
                  title: const Text('Sample Medicine Package (Dolo 650)'),
                  subtitle: const Text('Paracetamol 650 mg strip • Micro Labs'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _currentMode = ScannerMode.package;
                    });
                    _processScan(presetText: '''
DOLO 650
Paracetamol Tablets IP 650 mg
Batch No: DL2489
Mfg: Micro Labs Ltd
For relief of fever and body pain
''');
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  leading: const Icon(Icons.receipt_long),
                  title: const Text('Sample Multi-Medicine Prescription'),
                  subtitle: const Text('4 medicines • OD/BD/TDS/HS clinical abbreviations'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _currentMode = ScannerMode.prescription;
                    });
                    _processScan(presetText: '''
Dr. R. Sharma, MD (Internal Medicine)
City Health Clinic | Reg No: 84920
Patient: Alex Doe (Age 42) | Date: 12-Oct-2026

Rx:
1. Tab. Dolo 650 mg - 1 tab - TDS - After food - for 5 days
2. Cap. Amoxicillin 500 mg - 1 cap - BD - After food - for 7 days
3. Tab. Pantoprazole 40 mg - 1 tab - OD - Before food - for 7 days
4. Tab. Cetirizine 10 mg - 1 tab - HS - for 3 days
''');
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  leading: const Icon(Icons.warning_amber),
                  title: const Text('Sample Ambiguous / Handwritten Prescription'),
                  subtitle: const Text('Tests uncertainty handling and "Needs confirmation" markers'),
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _currentMode = ScannerMode.prescription;
                    });
                    _processScan(presetText: '''
Rx:
1. Azithromycin 500 mg - for 3 days
2. UnknownSyrup - TDS
''');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showApiConfigDialog() {
    showDialog(
      context: context,
      builder: (ctx) => const _ApiConfigDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Medicine Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.dns_outlined),
            tooltip: 'PHP Backend Settings',
            onPressed: _showApiConfigDialog,
          ),
          IconButton(
            icon: const Icon(Icons.science_outlined),
            tooltip: 'Load Sample',
            onPressed: _showTestSampleDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Segmented Scanner Mode Switcher
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _isProcessing
                            ? null
                            : () => setState(() => _currentMode = ScannerMode.package),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _currentMode == ScannerMode.package
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.medication_outlined,
                                size: 18,
                                color: _currentMode == ScannerMode.package
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onSurface,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Package',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _currentMode == ScannerMode.package
                                        ? theme.colorScheme.onPrimary
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: _isProcessing
                            ? null
                            : () => setState(() => _currentMode = ScannerMode.prescription),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _currentMode == ScannerMode.prescription
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 18,
                                color: _currentMode == ScannerMode.prescription
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onSurface,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Prescription',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _currentMode == ScannerMode.prescription
                                        ? theme.colorScheme.onPrimary
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.paddingM),

              // Description banner
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingM),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(
                      _currentMode == ScannerMode.package
                          ? Icons.photo_camera_back_outlined
                          : Icons.description_outlined,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _currentMode == ScannerMode.package
                            ? 'Capture medicine strips, bottles, or boxes to extract name, strength, and dosage form.'
                            : 'Scan printed or doctor\'s handwritten prescriptions. Extracts separate medicines with clinical abbreviations (OD, BD, TDS).',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.error),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: theme.colorScheme.error),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: theme.colorScheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppConstants.paddingM),

              // Image Preview or Capture Placeholder
              Expanded(
                child: _isProcessing
                    ? _buildProcessingView(theme)
                    : _imageBytes != null
                        ? _buildImagePreview(theme)
                        : _buildEmptyState(theme),
              ),

              const SizedBox(height: AppConstants.paddingM),

              // Privacy Notice
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.security_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Privacy & Security: Prescription images are processed securely without third-party exposure. Image scanning assists input and does not substitute medical advice.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppConstants.paddingM),

              // Bottom Actions
              if (_imageBytes != null && !_isProcessing) ...[
                CustomButton(
                  text: _currentMode == ScannerMode.package
                      ? 'Process & Extract Medicine'
                      : 'Process & Extract Prescription',
                  icon: Icons.auto_awesome,
                  onPressed: () => _processScan(),
                  width: double.infinity,
                ),
              ] else if (!_isProcessing) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Camera', maxLines: 1, overflow: TextOverflow.ellipsis),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: theme.colorScheme.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Gallery', maxLines: 1, overflow: TextOverflow.ellipsis),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(
          color: theme.colorScheme.outlineVariant,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingL),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _currentMode == ScannerMode.package
                        ? Icons.document_scanner_outlined
                        : Icons.receipt_long,
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _currentMode == ScannerMode.package
                      ? 'Scan Medicine Package'
                      : 'Scan Doctor\'s Prescription',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose camera to take a photo or select an existing image from your gallery.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: _showTestSampleDialog,
                  icon: const Icon(Icons.science_outlined),
                  label: const Text('Try with sample prescription / package'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview(ThemeData theme) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RotatedBox(
            quarterTurns: _imageRotationQuarterTurns,
            child: Image.memory(
              _imageBytes!,
              fit: BoxFit.contain,
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.rotate_right, color: Colors.white),
                    tooltip: 'Rotate 90°',
                    onPressed: _rotateImage,
                  ),
                  IconButton(
                    icon: const Icon(Icons.camera_alt_outlined, color: Colors.white),
                    tooltip: 'Retake',
                    onPressed: () => _pickImage(ImageSource.camera),
                  ),
                  IconButton(
                    icon: const Icon(Icons.photo_library_outlined, color: Colors.white),
                    tooltip: 'Change Image',
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    tooltip: 'Remove',
                    onPressed: _clearImage,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Ready for OCR processing',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingView(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Analyzing Medicine Data',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _processingStatus,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                backgroundColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApiConfigDialog extends StatefulWidget {
  const _ApiConfigDialog();

  @override
  State<_ApiConfigDialog> createState() => _ApiConfigDialogState();
}

class _ApiConfigDialogState extends State<_ApiConfigDialog> {
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    ScannerService.getApiBaseUrl().then((val) {
      if (mounted) {
        _textController.text = val;
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.dns_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          const Text('PHP API Backend'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Configure the PHP REST API endpoint running on your Apache/Nginx + MySQL server.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            decoration: const InputDecoration(
              labelText: 'PHP API Base URL',
              hintText: 'http://localhost/api or http://10.0.2.2/api',
              prefixIcon: Icon(Icons.link),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Expected endpoints:\n• POST /api/scanner/extract-package\n• POST /api/scanner/extract-prescription\n• POST /api/medicines/bulk-create\n\nIf server is offline, intelligent catalogue matching continues to function.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await ScannerService.setApiBaseUrl(_textController.text.trim());
            if (context.mounted) Navigator.pop(context);
            messenger.showSnackBar(
              const SnackBar(content: Text('PHP API URL updated.')),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
