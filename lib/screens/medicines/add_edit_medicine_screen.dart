import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/datetime_utils.dart';
import '../../models/medicine.dart';
import '../../providers/medicine_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/responsive_container.dart';
import '../../widgets/app_image_widget.dart';
import '../../services/medicine_recommendation_service.dart';
import '../../models/scanner_models.dart';
import '../scanner/smart_scanner_screen.dart';

class MedicineFormData {
  final String id;
  
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dosageController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();

  String get dosage => dosageController.text.trim();
  set dosage(String value) => dosageController.text = value;

  String type = 'Tablet';
  String frequency = 'Once a day';
  List<String> reminderTimes = ['08:00'];
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now().add(const Duration(days: 7));
  String? get notes {
    final trimmed = notesController.text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  set notes(String? value) => notesController.text = value ?? '';

  String? instructions;

  int? get quantity {
    final trimmed = quantityController.text.trim();
    return trimmed.isEmpty ? null : int.tryParse(trimmed);
  }
  set quantity(int? value) => quantityController.text = value?.toString() ?? '';

  List<MedicineRecommendation> suggestions = [];
  final GlobalKey<FormFieldState<String>> typeDropdownKey = GlobalKey<FormFieldState<String>>();
  final GlobalKey<FormFieldState<String>> frequencyDropdownKey = GlobalKey<FormFieldState<String>>();

  String? existingImagePath;
  XFile? pickedImageFile;
  Uint8List? pickedImageBytes;
  bool imageRemoved = false;

  bool isCollapsed = false;

  MedicineFormData({
    required this.id,
    String? name,
    String? initialDosage,
    String? initialType,
    String? initialFrequency,
    List<String>? initialReminderTimes,
    DateTime? initialStartDate,
    DateTime? initialEndDate,
    String? initialNotes,
    String? initialInstructions,
    int? initialQuantity,
    String? imagePath,
  }) {
    nameController.text = name ?? '';
    dosageController.text = initialDosage ?? '';
    type = initialType ?? 'Tablet';
    frequency = initialFrequency ?? 'Once a day';
    final defaultStart = DateTimeUtils.defaultStartDate();
    startDate = initialStartDate ?? defaultStart;
    endDate = initialEndDate ?? startDate.add(const Duration(days: 7));
    reminderTimes = initialReminderTimes != null
        ? List.from(initialReminderTimes)
        : [DateTimeUtils.defaultReminderTimeForDate(startDate)];
    notesController.text = initialNotes ?? '';
    instructions = initialInstructions;
    quantityController.text = initialQuantity?.toString() ?? '';
    existingImagePath = imagePath;
  }

  bool get hasImage {
    if (imageRemoved) return false;
    return pickedImageBytes != null || pickedImageFile != null || existingImagePath != null;
  }

  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    quantityController.dispose();
    notesController.dispose();
    nameFocusNode.dispose();
  }
}

class AddEditMedicineScreen extends StatefulWidget {
  final Medicine? medicine;

  const AddEditMedicineScreen({super.key, this.medicine});

  @override
  State<AddEditMedicineScreen> createState() => _AddEditMedicineScreenState();
}

class _AddEditMedicineScreenState extends State<AddEditMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<MedicineFormData> _formDataList = [];
  bool _isSaving = false;

  final List<String> _types = [
    'Tablet',
    'Capsule',
    'Syrup',
    'Injection',
    'Drops',
    'Inhaler',
    'Ointment',
    'Gel',
    'Suspension',
    'Other',
  ];
  final List<String> _frequencies = [
    'Once a day',
    'Twice a day',
    'Three times a day',
    'Four times a day',
    'Custom'
  ];
  final List<String> _instructionOptions = ['Before food', 'After food', 'With water', 'On empty stomach'];

  @override
  void initState() {
    super.initState();
    final med = widget.medicine;
    if (med != null) {
      final form = MedicineFormData(
        id: med.id,
        name: med.name,
        initialDosage: med.dosage,
        initialType: med.type,
        initialFrequency: med.frequency,
        initialReminderTimes: med.reminderTimes,
        initialStartDate: med.startDate,
        initialEndDate: med.endDate,
        initialNotes: med.notes,
        initialInstructions: med.instructions,
        initialQuantity: med.quantity,
        imagePath: med.imagePath,
      );
      _formDataList.add(form);
      _setupAutocompleteListeners(form);
    } else {
      final form = MedicineFormData(id: const Uuid().v4());
      _formDataList.add(form);
      _setupAutocompleteListeners(form);
    }
  }

  @override
  void dispose() {
    for (var form in _formDataList) {
      form.dispose();
    }
    super.dispose();
  }

  void _setupAutocompleteListeners(MedicineFormData form) {
    List<MedicineRecommendation> computeSuggestions() {
      final query = form.nameController.text.trim();
      if (query.isEmpty) {
        return MedicineRecommendationService.getPopularSuggestions();
      }
      return MedicineRecommendationService.getSuggestions(query);
    }

    form.nameController.addListener(() {
      if (form.nameFocusNode.hasFocus) {
        setState(() {
          form.suggestions = computeSuggestions();
        });
      }
    });

    form.nameFocusNode.addListener(() {
      if (!form.nameFocusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) {
            setState(() {
              form.suggestions = [];
            });
          }
        });
      } else {
        setState(() {
          form.suggestions = computeSuggestions();
        });
      }
    });
  }

  void _onFrequencyChanged(MedicineFormData form, String value) {
    setState(() {
      form.frequency = value;
      if (value == 'Once a day') {
        form.reminderTimes = ['08:00'];
      } else if (value == 'Twice a day') {
        form.reminderTimes = ['08:00', '20:00'];
      } else if (value == 'Three times a day') {
        form.reminderTimes = ['08:00', '14:00', '20:00'];
      } else if (value == 'Four times a day') {
        form.reminderTimes = ['08:00', '12:00', '16:00', '20:00'];
      } else if (value == 'Custom' && form.reminderTimes.isEmpty) {
        form.reminderTimes = ['08:00'];
      }
    });
  }

  Future<void> _selectTime(MedicineFormData form, int index) async {
    final existingTime = DateTimeUtils.stringToTime(form.reminderTimes[index]);
    final initialTime = DateTimeUtils.isPastTimeForDate(existingTime, form.startDate) &&
            DateTimeUtils.isToday(form.startDate)
        ? DateTimeUtils.nextFutureTime(minutesAhead: 5)
        : existingTime;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null) {
      if (DateTimeUtils.isToday(form.startDate) &&
          DateTimeUtils.isPastTimeForDate(picked, form.startDate)) {
        if (mounted) {
          final nowLabel = DateTimeUtils.formatTimeOfDay(TimeOfDay.now());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Cannot select a past time for today. Please choose a time after $nowLabel.',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }
      final newTime = DateTimeUtils.timeToString(picked);
      setState(() {
        form.reminderTimes[index] = newTime;
        form.reminderTimes = form.reminderTimes.toSet().toList()..sort();
      });
    }
  }

  Future<void> _addCustomTime(MedicineFormData form) async {
    final initialTime = DateTimeUtils.isToday(form.startDate)
        ? DateTimeUtils.nextFutureTime(minutesAhead: 5)
        : const TimeOfDay(hour: 8, minute: 0);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null) {
      if (DateTimeUtils.isToday(form.startDate) &&
          DateTimeUtils.isPastTimeForDate(picked, form.startDate)) {
        if (mounted) {
          final nowLabel = DateTimeUtils.formatTimeOfDay(TimeOfDay.now());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Cannot select a past time for today. Please choose a time after $nowLabel.',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }
      final newTime = DateTimeUtils.timeToString(picked);
      if (form.reminderTimes.contains(newTime)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Reminder time $newTime is already added.')),
          );
        }
        return;
      }
      setState(() {
        form.reminderTimes.add(newTime);
        form.reminderTimes.sort();
      });
    }
  }

  Future<void> _selectStartDate(MedicineFormData form) async {
    final today = DateTimeUtils.dateOnly(DateTime.now());
    final currentStart = DateTimeUtils.dateOnly(form.startDate);
    final safeInitial = currentStart.isBefore(today) ? today : currentStart;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      final pickedDay = DateTimeUtils.dateOnly(picked);
      setState(() {
        form.startDate = pickedDay;
        if (DateTimeUtils.dateOnly(form.endDate).isBefore(pickedDay)) {
          form.endDate = pickedDay;
        }
      });
      if (mounted && DateTimeUtils.isToday(pickedDay)) {
        final pastTimes = form.reminderTimes
            .where((t) => DateTimeUtils.isPastTimeForDate(DateTimeUtils.stringToTime(t), pickedDay))
            .map((t) => DateTimeUtils.formatTimeOfDay(DateTimeUtils.stringToTime(t)))
            .toList();
        if (pastTimes.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Reminder time(s) ${pastTimes.join(', ')} have already passed today. Please update them to a future time.',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _selectEndDate(MedicineFormData form) async {
    final today = DateTimeUtils.dateOnly(DateTime.now());
    final startDay = DateTimeUtils.dateOnly(form.startDate);
    final minDate = startDay.isBefore(today) ? today : startDay;
    final currentEnd = DateTimeUtils.dateOnly(form.endDate);
    final safeInitial = currentEnd.isBefore(minDate) ? minDate : currentEnd;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: minDate,
      lastDate: today.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() {
        form.endDate = DateTimeUtils.dateOnly(picked);
      });
    }
  }

  Future<void> _pickImage(MedicineFormData form, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          form.pickedImageFile = picked;
          form.pickedImageBytes = bytes;
          form.imageRemoved = false;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  void _showImagePickerOptions(MedicineFormData form) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               Padding(
                padding: const EdgeInsets.all(AppConstants.paddingM),
                child: Text(
                  'Select Medicine Photo',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(form, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(form, ImageSource.gallery);
                },
              ),
              if (form.hasImage)
                ListTile(
                  leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                  title: Text('Remove Photo', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      form.imageRemoved = true;
                      form.pickedImageFile = null;
                      form.pickedImageBytes = null;
                    });
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhotoWidget(MedicineProvider provider, MedicineFormData form) {
    final theme = Theme.of(context);

    if (form.imageRemoved) {
      return Icon(
        Icons.medication_outlined,
        size: 56,
        color: theme.colorScheme.primary.withValues(alpha: 0.5),
      );
    }

    if (form.pickedImageBytes != null) {
      return Image.memory(
        form.pickedImageBytes!,
        fit: BoxFit.cover,
      );
    }

    if (form.existingImagePath != null && form.existingImagePath!.isNotEmpty) {
      final cachedImage = provider.getCachedImage(form.existingImagePath);
      if (cachedImage != null) {
        return AppImageWidget(
          image: cachedImage,
          fit: BoxFit.cover,
          fallback: Icon(
            Icons.medication_outlined,
            size: 56,
            color: theme.colorScheme.primary.withValues(alpha: 0.5),
          ),
        );
      }
    }

    return Icon(
      Icons.medication_outlined,
      size: 56,
      color: theme.colorScheme.primary.withValues(alpha: 0.5),
    );
  }

  void _confirmRemoveCard(MedicineFormData form, int index) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Remove Section?'),
          content: Text('Are you sure you want to remove the form section for Medicine ${index + 1}? Any information entered in this card will be discarded.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _formDataList.removeAt(index);
                  form.dispose();
                });
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }

  void _submitForm() async {
    final theme = Theme.of(context);
    
    final isEdit = widget.medicine != null;
    for (int i = 0; i < _formDataList.length; i++) {
      final form = _formDataList[i];
      final nameStr = form.nameController.text.trim();
      final dosageStr = form.dosageController.text.trim();
      final qtyText = form.quantityController.text.trim();
      final qtyVal = qtyText.isEmpty ? null : int.tryParse(qtyText);

      bool cardHasErrors = false;
      String? errorMessage;
      if (nameStr.isEmpty || dosageStr.isEmpty || form.reminderTimes.isEmpty) {
        cardHasErrors = true;
        errorMessage = 'Please complete all required fields in Medicine ${i + 1}.';
      } else if (qtyText.isNotEmpty && (qtyVal == null || qtyVal < 0)) {
        cardHasErrors = true;
        errorMessage = 'Please enter a valid quantity in Medicine ${i + 1}.';
      } else {
        final startDay = DateTimeUtils.dateOnly(form.startDate);
        final endDay = DateTimeUtils.dateOnly(form.endDate);
        final startChanged = !isEdit ||
            !DateTimeUtils.isSameDay(startDay, widget.medicine!.startDate);
        final endChanged = !isEdit ||
            !DateTimeUtils.isSameDay(endDay, widget.medicine!.endDate);

        if (startChanged && DateTimeUtils.isPastDate(startDay)) {
          cardHasErrors = true;
          errorMessage = 'Start date cannot be in the past (Medicine ${i + 1}).';
        } else if (endChanged && DateTimeUtils.isPastDate(endDay)) {
          cardHasErrors = true;
          errorMessage = 'End date cannot be in the past (Medicine ${i + 1}).';
        } else if (endDay.isBefore(startDay)) {
          cardHasErrors = true;
          errorMessage = 'End date cannot be before start date (Medicine ${i + 1}).';
        } else if (DateTimeUtils.isToday(startDay)) {
          final originalTimes = isEdit ? widget.medicine!.reminderTimes.toSet() : <String>{};
          final pastTimes = form.reminderTimes
              .where((t) {
                final isNewOrChanged = !isEdit || !originalTimes.contains(t) || startChanged;
                return isNewOrChanged &&
                    DateTimeUtils.isPastTimeForDate(DateTimeUtils.stringToTime(t), startDay);
              })
              .map((t) => DateTimeUtils.formatTimeOfDay(DateTimeUtils.stringToTime(t)))
              .toList();
          if (pastTimes.isNotEmpty) {
            cardHasErrors = true;
            errorMessage =
                'Cannot save past reminder time(s) for today (${pastTimes.join(', ')}) in Medicine ${i + 1}. Pick a future time or set Start Date to tomorrow.';
          }
        }
      }

      if (cardHasErrors) {
        setState(() {
          form.isCollapsed = false; // Expand invalid section
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage!),
            backgroundColor: theme.colorScheme.error,
          ),
        );
        return;
      }
    }

    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() {
      _isSaving = true;
    });

    final provider = Provider.of<MedicineProvider>(context, listen: false);

    try {
      for (var form in _formDataList) {
        final String medicineId = form.id;
        String? imagePathResult = form.existingImagePath;

        if (form.imageRemoved) {
          if (form.existingImagePath != null) {
            try {
              await provider.repository.deleteImage(form.existingImagePath);
            } catch (e) {
              debugPrint('Error removing old photo file: $e');
            }
          }
          imagePathResult = null;
        }

        if (form.pickedImageFile != null) {
          try {
            if (form.existingImagePath != null) {
              await provider.repository.deleteImage(form.existingImagePath);
            }
            imagePathResult = await provider.repository.saveImage(medicineId, form.pickedImageFile!);
          } catch (e) {
            debugPrint('Error saving photo file: $e');
          }
        }

        if (isEdit) {
          final med = widget.medicine!;
          final updatedMed = med.copyWith(
            name: form.nameController.text.trim(),
            dosage: form.dosage,
            type: _types.contains(form.type) ? form.type : 'Other',
            frequency: form.frequency,
            reminderTimes: form.reminderTimes.toSet().toList()..sort(),
            startDate: form.startDate,
            endDate: form.endDate,
            notes: form.notes,
            instructions: form.instructions,
            quantity: form.quantity,
            imagePath: imagePathResult,
          );
          await provider.updateMedicine(updatedMed);
        } else {
          final newMed = Medicine(
            id: medicineId,
            name: form.nameController.text.trim(),
            dosage: form.dosage,
            type: _types.contains(form.type) ? form.type : 'Other',
            frequency: form.frequency,
            reminderTimes: form.reminderTimes.toSet().toList()..sort(),
            startDate: form.startDate,
            endDate: form.endDate,
            notes: form.notes,
            instructions: form.instructions,
            quantity: form.quantity,
            imagePath: imagePathResult,
            createdAt: DateTime.now(),
          );
          await provider.addMedicine(newMed);
        }
      }

      if (mounted) {
        final warning = provider.reminderWarning;
        if (warning != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(warning)),
          );
        }
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Error saving medicine: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save medicines: $e'),
            backgroundColor: theme.colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildMedicineCard(BuildContext context, MedicineFormData form, int index, ThemeData theme, MedicineProvider provider) {
    final cardTitle = form.nameController.text.trim().isNotEmpty
        ? 'Medicine ${index + 1}: ${form.nameController.text.trim()}'
        : 'Medicine ${index + 1}';

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(
                    form.isCollapsed ? Icons.keyboard_arrow_right : Icons.keyboard_arrow_down,
                    color: theme.colorScheme.primary,
                  ),
                  onPressed: () {
                    setState(() {
                      form.isCollapsed = !form.isCollapsed;
                    });
                  },
                ),
                Expanded(
                  child: Text(
                    cardTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_formDataList.length > 1) ...[
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                    onPressed: () => _confirmRemoveCard(form, index),
                  ),
                ],
              ],
            ),
            
            if (!form.isCollapsed) ...[
              const Divider(height: 24),
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _showImagePickerOptions(form),
                      child: Stack(
                        children: [
                          Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(55),
                              border: Border.all(
                                color: theme.colorScheme.primary.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(55),
                              child: _buildPhotoWidget(provider, form),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: theme.colorScheme.primary,
                              child: Icon(
                                form.hasImage ? Icons.edit : Icons.add_a_photo,
                                size: 16,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Medicine Photo',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppConstants.paddingM),
                  ],
                ),
              ),
              
              TextFormField(
                controller: form.nameController,
                focusNode: form.nameFocusNode,
                decoration: const InputDecoration(
                  labelText: 'Medicine Name *',
                  hintText: 'e.g. Paracetamol',
                  prefixIcon: Icon(Icons.medication_outlined),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Please enter medicine name' : null,
              ),
              if (form.nameFocusNode.hasFocus &&
                  (form.suggestions.isNotEmpty ||
                      form.nameController.text.trim().isNotEmpty)) ...[
                const SizedBox(height: 4),
                Container(
                  constraints: const BoxConstraints(maxHeight: 250),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color ?? theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.colorScheme.outline,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Material(
                      color: Colors.transparent,
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: form.suggestions.isEmpty ? 1 : form.suggestions.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          color: theme.colorScheme.outline,
                        ),
                        itemBuilder: (context, index) {
                          if (form.suggestions.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Text(
                                'No matching medicines found',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            );
                          }
                          final suggestion = form.suggestions[index];
                          final isPopularList = form.nameController.text.trim().isEmpty;
                          return ListTile(
                            leading: Icon(
                              isPopularList
                                  ? Icons.trending_up_rounded
                                  : Icons.medication_outlined,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                            title: Text(
                              suggestion.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              suggestion.genericName != null
                                  ? '${suggestion.type} • ${suggestion.genericName}'
                                  : suggestion.type,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            onTap: () {
                              setState(() {
                                form.nameController.text = suggestion.name;
                                if (_types.contains(suggestion.type)) {
                                  form.type = suggestion.type;
                                  form.typeDropdownKey.currentState?.didChange(suggestion.type);
                                }
                                final strengthMatch = RegExp(
                                  r'\b(\d+(?:\.\d+)?)\s*(mg|g|mcg|ml|iu)?\b',
                                  caseSensitive: false,
                                ).firstMatch(suggestion.name);
                                if (strengthMatch != null &&
                                    form.dosageController.text.trim().isEmpty) {
                                  final unit = strengthMatch.group(2) ?? 'mg';
                                  form.dosageController.text =
                                      '${strengthMatch.group(1)} $unit';
                                }
                                form.suggestions = [];
                              });
                              form.nameFocusNode.unfocus();
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.paddingM),
              
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: TextFormField(
                      controller: form.dosageController,
                      decoration: const InputDecoration(
                        labelText: 'Dosage *',
                        hintText: 'e.g. 500 mg or 1 pill',
                        prefixIcon: Icon(Icons.donut_small_outlined),
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty) ? 'Enter dosage' : null,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingM),
                  Expanded(
                    flex: 5,
                    child: DropdownButtonFormField<String>(
                      key: form.typeDropdownKey,
                      initialValue: _types.contains(form.type) ? form.type : 'Other',
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Type *',
                      ),
                      items: _types.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => form.type = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingM),
              
              DropdownButtonFormField<String>(
                key: form.frequencyDropdownKey,
                initialValue: _frequencies.contains(form.frequency) ? form.frequency : 'Custom',
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Frequency *',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                items: _frequencies.map((freq) {
                  return DropdownMenuItem(
                    value: freq,
                    child: Text(freq, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) _onFrequencyChanged(form, val);
                },
              ),
              const SizedBox(height: AppConstants.paddingL),
              
              Text(
                'Reminder Times',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppConstants.paddingS),
              
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: form.reminderTimes.length,
                itemBuilder: (context, idx) {
                  final timeStr = form.reminderTimes[idx];
                  final timeOfDay = DateTimeUtils.stringToTime(timeStr);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
                    child: Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppConstants.radiusM),
                              side: BorderSide(color: theme.colorScheme.outlineVariant),
                            ),
                            leading: const Icon(Icons.access_time),
                            title: Text(
                              DateTimeUtils.formatTimeOfDay(timeOfDay),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.arrow_drop_down),
                            onTap: () => _selectTime(form, idx),
                          ),
                        ),
                        if (form.frequency == 'Custom' && form.reminderTimes.length > 1) ...[
                          const SizedBox(width: AppConstants.paddingS),
                          IconButton(
                            icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                            onPressed: () {
                              setState(() => form.reminderTimes.removeAt(idx));
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
              if (form.frequency == 'Custom') ...[
                TextButton.icon(
                  onPressed: () => _addCustomTime(form),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Time Slot'),
                ),
              ],
              const SizedBox(height: AppConstants.paddingL),
              
              Text(
                'Duration',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppConstants.paddingS),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectStartDate(form),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Start Date',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          suffixIcon: Icon(Icons.calendar_month, size: 20),
                        ),
                        child: Text(
                          DateFormat('dd MMM yyyy').format(form.startDate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectEndDate(form),
                      borderRadius: BorderRadius.circular(AppConstants.radiusM),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'End Date',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          suffixIcon: Icon(Icons.calendar_month, size: 20),
                        ),
                        child: Text(
                          DateFormat('dd MMM yyyy').format(form.endDate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingL),
              
              TextFormField(
                controller: form.quantityController,
                decoration: const InputDecoration(
                  labelText: 'Total Quantity (Optional)',
                  hintText: 'e.g. 20',
                  prefixIcon: Icon(Icons.assessment_outlined),
                ),
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final parsed = int.tryParse(val.trim());
                    if (parsed == null || parsed < 0) return 'Enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppConstants.paddingM),
              
              Text(
                'Instructions (Optional)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppConstants.paddingS),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _instructionOptions.map((opt) {
                  final isSelected = form.instructions == opt;
                  return ChoiceChip(
                    label: Text(opt),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        form.instructions = selected ? opt : null;
                      });
                    },
                    selectedColor: theme.colorScheme.primaryContainer,
                    labelStyle: TextStyle(
                      color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppConstants.paddingM),
              
              TextFormField(
                controller: form.notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'e.g. Take with water, avoid dairy products...',
                  prefixIcon: Icon(Icons.note_alt_outlined),
                ),
                maxLines: 3,
              ),
            ]
          ],
        ),
      ),
    );
  }

  Future<void> _openScanner(ScannerMode mode) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (context) => SmartScannerScreen(initialMode: mode),
      ),
    );

    if (result == null || !mounted) return;

    if (result is Map<String, dynamic>) {
      final String resultMode = result['mode'] ?? '';

      if (resultMode == 'package') {
        final name = result['name'] as String? ?? '';
        final dosage = result['dosage'] as String? ?? '';
        final type = result['type'] as String? ?? 'Tablet';
        final imageBytes = result['imageBytes'] as Uint8List?;

        setState(() {
          MedicineFormData targetForm;
          if (_formDataList.isNotEmpty && _formDataList.first.nameController.text.trim().isEmpty) {
            targetForm = _formDataList.first;
          } else {
            targetForm = MedicineFormData(id: const Uuid().v4());
            _formDataList.add(targetForm);
            _setupAutocompleteListeners(targetForm);
          }

          targetForm.nameController.text = name;
          targetForm.dosageController.text = dosage;
          final safeType = _types.contains(type) ? type : 'Other';
          targetForm.type = safeType;
          targetForm.typeDropdownKey.currentState?.didChange(safeType);
          if (imageBytes != null) {
            targetForm.pickedImageBytes = imageBytes;
            targetForm.imageRemoved = false;
          }
          targetForm.isCollapsed = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Medicine packaging "$name" loaded into form. Please verify and save.'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      } else if (resultMode == 'prescription') {
        final medicines = result['medicines'] as List<dynamic>? ?? [];
        if (medicines.isEmpty) return;

        setState(() {
          bool isFirstCardReplaced = false;

          for (int i = 0; i < medicines.length; i++) {
            final medMap = medicines[i] as Map<String, dynamic>;
            final name = medMap['name'] as String? ?? '';
            final dosage = medMap['dosage'] as String? ?? '';
            final type = medMap['type'] as String? ?? 'Tablet';
            final frequency = medMap['frequency'] as String? ?? 'Once a day';
            final reminderTimes = (medMap['reminderTimes'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['08:00'];
            final today = DateTimeUtils.dateOnly(DateTime.now());
            final rawStart = DateTimeUtils.dateOnly(medMap['startDate'] as DateTime? ?? today);
            final startDate = rawStart.isBefore(today) ? today : rawStart;
            final rawEnd = DateTimeUtils.dateOnly(medMap['endDate'] as DateTime? ?? startDate.add(const Duration(days: 7)));
            final endDate = rawEnd.isBefore(startDate) ? startDate : rawEnd;
            final instructions = medMap['instructions'] as String?;
            final imageBytes = medMap['imageBytes'] as Uint8List?;

            MedicineFormData form;
            if (!isFirstCardReplaced && _formDataList.isNotEmpty && _formDataList.first.nameController.text.trim().isEmpty) {
              form = _formDataList.first;
              isFirstCardReplaced = true;
            } else {
              form = MedicineFormData(id: const Uuid().v4());
              _formDataList.add(form);
              _setupAutocompleteListeners(form);
            }

            form.nameController.text = name;
            form.dosageController.text = dosage;
            final safeType = _types.contains(type) ? type : 'Other';
            final safeFreq = _frequencies.contains(frequency) ? frequency : 'Custom';
            form.type = safeType;
            form.typeDropdownKey.currentState?.didChange(safeType);
            form.frequency = safeFreq;
            form.frequencyDropdownKey.currentState?.didChange(safeFreq);
            form.reminderTimes = reminderTimes;
            form.startDate = startDate;
            form.endDate = endDate;
            form.instructions = instructions;
            if (imageBytes != null) {
              form.pickedImageBytes = imageBytes;
              form.imageRemoved = false;
            }
            form.isCollapsed = false;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${medicines.length} prescription medicines loaded into form. Please verify and save.'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    }
  }

  Widget _buildSmartScannerBanner(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Medicine Scanner',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      'Scan packaging or doctor\'s prescription to auto-fill details',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingM),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _openScanner(ScannerMode.package),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.medication_outlined,
                          color: theme.colorScheme.primary,
                          size: 26,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Scan Medicine\nPackage',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => _openScanner(ScannerMode.prescription),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: theme.colorScheme.secondary.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          color: theme.colorScheme.primary,
                          size: 26,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Scan Doctor\'s\nPrescription',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.medicine != null;
    final provider = Provider.of<MedicineProvider>(context);

    // Save button text dynamically switches to plural if multiple cards are loaded
    final String submitButtonText = isEdit
        ? 'Update Medicine'
        : (_formDataList.length > 1 ? 'Add Medicines' : 'Add Medicine');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Medicine' : 'Add Medicine',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!isEdit)
            IconButton(
              icon: const Icon(Icons.document_scanner_outlined),
              tooltip: 'Smart Medicine Scanner',
              onPressed: () => _openScanner(ScannerMode.package),
            ),
        ],
      ),
      body: SafeArea(
        child: _isSaving
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: ResponsiveContainer(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Smart Medicine Scanner Entry Point
                        if (!isEdit) _buildSmartScannerBanner(theme),

                        // Dynamically render list of cards
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _formDataList.length,
                          itemBuilder: (context, idx) {
                            return _buildMedicineCard(context, _formDataList[idx], idx, theme, provider);
                          },
                        ),
                        
                        // Outline button to add another medicine (visible only in ADD mode)
                        if (!isEdit) ...[
                          const SizedBox(height: AppConstants.paddingM),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                final newForm = MedicineFormData(id: const Uuid().v4());
                                _formDataList.add(newForm);
                                _setupAutocompleteListeners(newForm);
                              });
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Add Another Medicine'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: theme.colorScheme.primary,
                              side: BorderSide(color: theme.colorScheme.primary),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ],
                        
                        const SizedBox(height: AppConstants.paddingXL),
                        
                        // Save Button
                        CustomButton(
                          text: submitButtonText,
                          onPressed: _submitForm,
                          width: double.infinity,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
