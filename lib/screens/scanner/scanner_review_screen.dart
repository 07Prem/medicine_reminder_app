import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/datetime_utils.dart';
import '../../models/scanner_models.dart';
import '../../services/medicine_recommendation_service.dart';
import '../../services/scanner_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive_container.dart';

class ScannerReviewScreen extends StatefulWidget {
  final ScannerMode mode;
  final ScannedPackageResult? packageResult;
  final ScannedPrescriptionResult? prescriptionResult;

  const ScannerReviewScreen.forPackage({
    super.key,
    required this.packageResult,
  })  : mode = ScannerMode.package,
        prescriptionResult = null;

  const ScannerReviewScreen.forPrescription({
    super.key,
    required this.prescriptionResult,
  })  : mode = ScannerMode.prescription,
        packageResult = null;

  @override
  State<ScannerReviewScreen> createState() => _ScannerReviewScreenState();
}

class _ScannerReviewScreenState extends State<ScannerReviewScreen> {
  // Package editing state
  late TextEditingController _packageNameController;
  late TextEditingController _packageGenericController;
  late TextEditingController _packageStrengthController;
  late String _packageForm;
  late MatchConfidence _packageConfidence;
  String? _packageManufacturer;
  List<MedicineRecommendation> _packageAlternatives = [];
  Uint8List? _packageImageBytes;

  // Prescription editing state
  final List<_EditablePrescriptionItem> _prescriptionItems = [];
  Uint8List? _prescriptionImageBytes;
  final ScrollController _scrollController = ScrollController();

  final List<String> _dosageForms = ScannerService.commonDosageForms;
  final List<String> _clinicalFrequencies = [
    'OD (Once a day)',
    'BD (Twice a day)',
    'TDS (Three times a day)',
    'QID (Four times a day)',
    'SOS (As needed)',
    'HS (At bedtime)',
    'Custom',
  ];
  final List<String> _timingOptions = ['Before food', 'After food', 'With food', 'None'];

  @override
  void initState() {
    super.initState();

    if (widget.mode == ScannerMode.package) {
      final res = widget.packageResult;
      _packageNameController = TextEditingController(text: res?.brandName ?? '');
      _packageGenericController = TextEditingController(text: res?.genericName ?? '');
      _packageStrengthController = TextEditingController(text: res?.strength ?? '');
      _packageForm = res?.dosageForm ?? 'Tablet';
      _packageConfidence = res?.confidence ?? MatchConfidence.uncertain;
      _packageManufacturer = res?.manufacturer;
      _packageAlternatives = res?.alternativeMatches ?? [];
      _packageImageBytes = res?.imageBytes;
    } else {
      final res = widget.prescriptionResult;
      _prescriptionImageBytes = res?.imageBytes;
      if (res != null && res.items.isNotEmpty) {
        for (final item in res.items) {
          _prescriptionItems.add(_EditablePrescriptionItem.fromItem(item));
        }
      } else {
        // If empty prescription detected, add an initial item
        _prescriptionItems.add(_EditablePrescriptionItem(id: const Uuid().v4()));
      }
    }
  }

  @override
  void dispose() {
    if (widget.mode == ScannerMode.package) {
      _packageNameController.dispose();
      _packageGenericController.dispose();
      _packageStrengthController.dispose();
    } else {
      for (final item in _prescriptionItems) {
        item.dispose();
      }
    }
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildConfidenceBadge(MatchConfidence confidence) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (confidence) {
      case MatchConfidence.high:
        bg = Colors.green.withValues(alpha: 0.15);
        fg = Colors.green.shade800;
        label = 'Verified Match';
        icon = Icons.verified;
        break;
      case MatchConfidence.medium:
        bg = Colors.orange.withValues(alpha: 0.15);
        fg = Colors.orange.shade900;
        label = 'Moderate Match';
        icon = Icons.info_outline;
        break;
      case MatchConfidence.low:
      case MatchConfidence.uncertain:
        bg = const Color(0xFFB85C38).withValues(alpha: 0.15);
        fg = const Color(0xFFB85C38);
        label = 'Needs Confirmation';
        icon = Icons.warning_amber_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  // --- PACKAGE CONFIRMATION ---

  void _confirmPackage() {
    final name = _packageNameController.text.trim();
    final strength = _packageStrengthController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter or select a valid medicine name.'),
          backgroundColor: Color(0xFFB85C38),
        ),
      );
      return;
    }

    final confirmedData = {
      'mode': 'package',
      'name': name,
      'genericName': _packageGenericController.text.trim(),
      'strength': strength,
      'dosage': strength.isNotEmpty ? '1 $_packageForm ($strength)' : '1 $_packageForm',
      'type': _packageForm,
      'manufacturer': _packageManufacturer,
      'imageBytes': _packageImageBytes,
    };

    Navigator.pop(context, confirmedData);
  }

  // --- PRESCRIPTION CONFIRMATION ---

  void _confirmPrescription() {
    if (_prescriptionItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one medicine.'),
          backgroundColor: Color(0xFFB85C38),
        ),
      );
      return;
    }

    // Validate each item independently
    for (int i = 0; i < _prescriptionItems.length; i++) {
      final item = _prescriptionItems[i];
      final name = item.nameController.text.trim();
      final dosage = item.dosageController.text.trim();
      final freq = item.frequency;

      if (name.isEmpty) {
        _highlightItemError(i, 'Medicine ${i + 1} requires a valid medicine name.');
        return;
      }

      if (dosage.isEmpty || dosage.toLowerCase().contains('needs confirmation')) {
        _highlightItemError(i, 'Medicine ${i + 1} ($name) requires a confirmed dosage.');
        return;
      }

      if (freq == null || freq.toLowerCase().contains('needs confirmation')) {
        _highlightItemError(i, 'Medicine ${i + 1} ($name) requires a confirmed frequency (OD, BD, TDS, etc.).');
        return;
      }
    }

    final List<Map<String, dynamic>> resultList = [];
    for (final item in _prescriptionItems) {
      // Map frequency to standard reminder times
      List<String> reminderTimes = ['08:00'];
      String cleanFrequency = item.frequency ?? 'Once a day';

      if (item.frequency?.startsWith('OD') == true) {
        cleanFrequency = 'Once a day';
        reminderTimes = ['08:00'];
      } else if (item.frequency?.startsWith('BD') == true) {
        cleanFrequency = 'Twice a day';
        reminderTimes = ['08:00', '20:00'];
      } else if (item.frequency?.startsWith('TDS') == true) {
        cleanFrequency = 'Three times a day';
        reminderTimes = ['08:00', '14:00', '20:00'];
      } else if (item.frequency?.startsWith('QID') == true) {
        cleanFrequency = 'Four times a day';
        reminderTimes = ['08:00', '12:00', '16:00', '20:00'];
      } else if (item.frequency?.startsWith('HS') == true) {
        cleanFrequency = 'Once a day';
        reminderTimes = ['21:30'];
      } else if (item.frequency?.startsWith('SOS') == true) {
        cleanFrequency = 'Custom';
        reminderTimes = ['08:00'];
      }

      resultList.add({
        'id': item.id,
        'name': item.nameController.text.trim(),
        'genericName': item.genericController.text.trim(),
        'strength': item.strengthController.text.trim(),
        'dosage': item.dosageController.text.trim(),
        'type': item.dosageForm,
        'frequency': cleanFrequency,
        'reminderTimes': reminderTimes,
        'timing': item.timing,
        'instructions': item.instructionsController.text.trim().isNotEmpty
            ? item.instructionsController.text.trim()
            : (item.timing != null && item.timing != 'None' ? item.timing : null),
        'duration': item.durationController.text.trim(),
        'startDate': item.startDate,
        'endDate': item.endDate,
        'imageBytes': _prescriptionImageBytes,
      });
    }

    Navigator.pop(context, {
      'mode': 'prescription',
      'medicines': resultList,
    });
  }

  void _highlightItemError(int index, String errorMsg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMsg),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _addPrescriptionItem() {
    setState(() {
      _prescriptionItems.add(_EditablePrescriptionItem(id: const Uuid().v4()));
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _removePrescriptionItem(int index) {
    if (_prescriptionItems.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('At least one medicine is required.')),
      );
      return;
    }

    setState(() {
      final removed = _prescriptionItems.removeAt(index);
      removed.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPackage = widget.mode == ScannerMode.package;

    return Scaffold(
      appBar: AppBar(
        title: Text(isPackage ? 'Review Scanned Package' : 'Review Prescription'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.refresh),
            label: const Text('Retake'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Informational header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPackage ? Icons.check_circle_outline : Icons.edit_note_outlined,
                      color: theme.colorScheme.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isPackage
                            ? 'Verify extracted medicine details below before confirming.'
                            : 'Review and verify each detected medicine. Unconfirmed fields must be resolved before scheduling reminders.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.paddingM),

              // Main review body
              Expanded(
                child: isPackage ? _buildPackageReview(theme) : _buildPrescriptionReview(theme),
              ),

              const SizedBox(height: AppConstants.paddingM),

              // Bottom Actions
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: isPackage ? 'Confirm Medicine' : 'Confirm All Medicines',
                      icon: Icons.check,
                      onPressed: isPackage ? _confirmPackage : _confirmPrescription,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- PACKAGE REVIEW VIEW ---

  Widget _buildPackageReview(ThemeData theme) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Thumbnail & Confidence
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Row(
                children: [
                  if (_packageImageBytes != null && _packageImageBytes!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        _packageImageBytes!,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.medication, color: theme.colorScheme.primary, size: 36),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Medicine Packaging',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (_packageManufacturer != null)
                          Text(
                            'Mfg: $_packageManufacturer',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(height: 6),
                        _buildConfidenceBadge(_packageConfidence),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppConstants.paddingM),

          // Editable Fields Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detected Details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingM),

                  // Brand Name
                  TextFormField(
                    controller: _packageNameController,
                    decoration: const InputDecoration(
                      labelText: 'Medicine Name *',
                      prefixIcon: Icon(Icons.medication_outlined),
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingM),

                  // Generic Name
                  TextFormField(
                    controller: _packageGenericController,
                    decoration: const InputDecoration(
                      labelText: 'Generic / Active Ingredient',
                      prefixIcon: Icon(Icons.science_outlined),
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingM),

                  // Strength
                  TextFormField(
                    controller: _packageStrengthController,
                    decoration: const InputDecoration(
                      labelText: 'Strength (e.g. 500 mg, 650 mg)',
                      prefixIcon: Icon(Icons.fitness_center_outlined),
                    ),
                  ),
                  const SizedBox(height: AppConstants.paddingM),

                  // Dosage Form Chips
                  Text(
                    'Dosage Form',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _dosageForms.map((form) {
                      final isSelected = _packageForm == form;
                      return ChoiceChip(
                        label: Text(form),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) setState(() => _packageForm = form);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          // Alternative catalogue matches
          if (_packageAlternatives.isNotEmpty) ...[
            const SizedBox(height: AppConstants.paddingM),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Possible Catalogue Matches',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap to replace detected name if OCR matched a different brand:',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _packageAlternatives.map((alt) {
                        return ActionChip(
                          avatar: const Icon(Icons.check, size: 14),
                          label: Text('${alt.name} (${alt.type})'),
                          onPressed: () {
                            setState(() {
                              _packageNameController.text = alt.name;
                              if (alt.genericName != null) {
                                _packageGenericController.text = alt.genericName!;
                              }
                              _packageForm = alt.type;
                              _packageConfidence = MatchConfidence.high;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- PRESCRIPTION REVIEW VIEW ---

  Widget _buildPrescriptionReview(ThemeData theme) {
    return Column(
      children: [
        // Prescription summary badge
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Detected Medicines (${_prescriptionItems.length})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _addPrescriptionItem,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Missing'),
              ),
            ],
          ),
        ),

        // Scrollable list of editable medicine cards
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            itemCount: _prescriptionItems.length,
            itemBuilder: (context, index) {
              return _buildPrescriptionItemCard(theme, _prescriptionItems[index], index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPrescriptionItemCard(
    ThemeData theme,
    _EditablePrescriptionItem item,
    int index,
  ) {
    final hasUncertainty = item.needsDosageConfirmation ||
        item.needsFrequencyConfirmation ||
        item.needsDurationConfirmation;

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        side: BorderSide(
          color: hasUncertainty
              ? const Color(0xFFE7A83E)
              : theme.colorScheme.outlineVariant,
          width: hasUncertainty ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.nameController.text.trim().isNotEmpty
                        ? item.nameController.text.trim()
                        : 'Medicine ${index + 1}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _buildConfidenceBadge(item.confidence),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: theme.colorScheme.error,
                  tooltip: 'Remove Item',
                  onPressed: () => _removePrescriptionItem(index),
                ),
              ],
            ),

            if (item.rawSnippet.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Extracted text: "${item.rawSnippet}"',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],

            const Divider(height: 24),

            // Medicine Name
            TextFormField(
              controller: item.nameController,
              decoration: const InputDecoration(
                labelText: 'Medicine Name *',
                prefixIcon: Icon(Icons.medication_outlined),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppConstants.paddingM),

            // Strength & Form Row
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: item.strengthController,
                    decoration: const InputDecoration(
                      labelText: 'Strength',
                      hintText: 'e.g. 500 mg',
                      prefixIcon: Icon(Icons.fitness_center_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _dosageForms.contains(item.dosageForm) ? item.dosageForm : 'Other',
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Form',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: _dosageForms.map((f) {
                      return DropdownMenuItem(
                        value: f,
                        child: Text(f, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => item.dosageForm = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingM),

            // Dosage
            TextFormField(
              controller: item.dosageController,
              decoration: InputDecoration(
                labelText: 'Dosage as Written *',
                hintText: 'e.g. 1 Tablet (650 mg)',
                prefixIcon: const Icon(Icons.numbers_outlined),
                helperText: item.needsDosageConfirmation ? 'Requires confirmation' : null,
                helperStyle: const TextStyle(color: Color(0xFFB85C38)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppConstants.paddingM),

            // Clinical Frequency Selector
            Text(
              'Frequency / Schedule *',
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: _clinicalFrequencies.map((freq) {
                final isSelected = item.frequency == freq;
                return ChoiceChip(
                  label: Text(freq),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      item.frequency = selected ? freq : null;
                    });
                  },
                );
              }).toList(),
            ),
            if (item.needsFrequencyConfirmation)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Frequency unconfirmed. Select an exact schedule.',
                  style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFFB85C38)),
                ),
              ),

            const SizedBox(height: AppConstants.paddingM),

            // Timing (Relation to food)
            Text(
              'Timing / Relation to Food',
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: _timingOptions.map((t) {
                final isSelected = item.timing == t;
                return ChoiceChip(
                  label: Text(t),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      item.timing = selected ? t : null;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: AppConstants.paddingM),

            // Duration & Dates Row
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: item.durationController,
                    decoration: const InputDecoration(
                      labelText: 'Duration',
                      hintText: 'e.g. 5 days',
                      prefixIcon: Icon(Icons.timer_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final today = DateTimeUtils.dateOnly(DateTime.now());
                      final currentStart = DateTimeUtils.dateOnly(item.startDate);
                      final safeInitial = currentStart.isBefore(today) ? today : currentStart;
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: safeInitial,
                        firstDate: today,
                        lastDate: today.add(const Duration(days: 3650)),
                      );
                      if (picked != null) {
                        final pickedDay = DateTimeUtils.dateOnly(picked);
                        setState(() {
                          item.startDate = pickedDay;
                          if (item.endDate != null && DateTimeUtils.dateOnly(item.endDate!).isBefore(pickedDay)) {
                            item.endDate = pickedDay.add(const Duration(days: 7));
                          }
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Start Date',
                        prefixIcon: Icon(Icons.calendar_month_outlined),
                      ),
                      child: Text(
                        DateFormat('dd MMM yyyy').format(item.startDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingM),

            // Instructions
            TextFormField(
              controller: item.instructionsController,
              decoration: const InputDecoration(
                labelText: 'Additional Instructions (Optional)',
                hintText: 'e.g. Take with warm water, avoid milk',
                prefixIcon: Icon(Icons.note_alt_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditablePrescriptionItem {
  final String id;
  final TextEditingController nameController;
  final TextEditingController genericController;
  final TextEditingController strengthController;
  final TextEditingController dosageController;
  final TextEditingController durationController;
  final TextEditingController instructionsController;
  String dosageForm;
  String? frequency;
  String? timing;
  DateTime startDate;
  DateTime? endDate;
  MatchConfidence confidence;
  final String rawSnippet;

  _EditablePrescriptionItem({
    required this.id,
    String name = '',
    String generic = '',
    String strength = '',
    String dosage = '',
    String duration = '',
    String instructions = '',
    this.dosageForm = 'Tablet',
    this.frequency,
    this.timing,
    DateTime? start,
    this.endDate,
    this.confidence = MatchConfidence.uncertain,
    this.rawSnippet = '',
  })  : nameController = TextEditingController(text: name),
        genericController = TextEditingController(text: generic),
        strengthController = TextEditingController(text: strength),
        dosageController = TextEditingController(text: dosage),
        durationController = TextEditingController(text: duration),
        instructionsController = TextEditingController(text: instructions),
        startDate = start ?? DateTime.now();

  factory _EditablePrescriptionItem.fromItem(ScannedPrescriptionItem item) {
    return _EditablePrescriptionItem(
      id: item.id,
      name: item.name == 'Needs confirmation' ? '' : item.name,
      generic: item.genericName ?? '',
      strength: item.strength == 'Needs confirmation' ? '' : (item.strength ?? ''),
      dosage: item.dosage == 'Needs confirmation' ? '' : (item.dosage ?? ''),
      duration: item.duration == 'Needs confirmation' ? '' : (item.duration ?? ''),
      instructions: item.instructions ?? '',
      dosageForm: item.dosageForm,
      frequency: item.frequency == 'Needs confirmation' ? null : item.frequency,
      timing: item.timing,
      start: item.startDate,
      endDate: item.endDate,
      confidence: item.confidence,
      rawSnippet: item.rawSnippet,
    );
  }

  bool get needsDosageConfirmation =>
      dosageController.text.trim().isEmpty ||
      dosageController.text.toLowerCase().contains('needs confirmation');

  bool get needsFrequencyConfirmation =>
      frequency == null || frequency!.toLowerCase().contains('needs confirmation');

  bool get needsDurationConfirmation =>
      durationController.text.trim().isEmpty ||
      durationController.text.toLowerCase().contains('needs confirmation');

  void dispose() {
    nameController.dispose();
    genericController.dispose();
    strengthController.dispose();
    dosageController.dispose();
    durationController.dispose();
    instructionsController.dispose();
  }
}
