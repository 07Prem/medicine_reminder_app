import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../services/medicine_recommendation_service.dart';

enum ScannerMode {
  package,
  prescription,
}

enum MatchConfidence {
  high,
  medium,
  low,
  uncertain,
}

class ScannedPackageResult {
  final String? brandName;
  final String? genericName;
  final String? strength;
  final String? dosageForm;
  final String? manufacturer;
  final MatchConfidence confidence;
  final List<MedicineRecommendation> alternativeMatches;
  final String rawExtractedText;
  final Uint8List? imageBytes;
  final String? imagePath;

  const ScannedPackageResult({
    this.brandName,
    this.genericName,
    this.strength,
    this.dosageForm,
    this.manufacturer,
    this.confidence = MatchConfidence.uncertain,
    this.alternativeMatches = const [],
    this.rawExtractedText = '',
    this.imageBytes,
    this.imagePath,
  });

  bool get hasValidMedicineName =>
      brandName != null && brandName!.trim().isNotEmpty;

  ScannedPackageResult copyWith({
    String? brandName,
    String? genericName,
    String? strength,
    String? dosageForm,
    String? manufacturer,
    MatchConfidence? confidence,
    List<MedicineRecommendation>? alternativeMatches,
    String? rawExtractedText,
    Uint8List? imageBytes,
    String? imagePath,
  }) {
    return ScannedPackageResult(
      brandName: brandName ?? this.brandName,
      genericName: genericName ?? this.genericName,
      strength: strength ?? this.strength,
      dosageForm: dosageForm ?? this.dosageForm,
      manufacturer: manufacturer ?? this.manufacturer,
      confidence: confidence ?? this.confidence,
      alternativeMatches: alternativeMatches ?? this.alternativeMatches,
      rawExtractedText: rawExtractedText ?? this.rawExtractedText,
      imageBytes: imageBytes ?? this.imageBytes,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

class ScannedPrescriptionItem {
  final String id;
  String name;
  String? genericName;
  String? strength;
  String? dosage;
  String dosageForm;
  String? frequency;
  String? timing;
  String? duration;
  DateTime? startDate;
  DateTime? endDate;
  String? instructions;
  MatchConfidence confidence;
  bool isConfirmed;
  final String rawSnippet;
  List<MedicineRecommendation> alternativeMatches;

  ScannedPrescriptionItem({
    String? id,
    required this.name,
    this.genericName,
    this.strength,
    this.dosage,
    this.dosageForm = 'Tablet',
    this.frequency,
    this.timing,
    this.duration,
    this.startDate,
    this.endDate,
    this.instructions,
    this.confidence = MatchConfidence.uncertain,
    this.isConfirmed = false,
    this.rawSnippet = '',
    this.alternativeMatches = const [],
  }) : id = id ?? const Uuid().v4();

  // Helper flags to highlight fields needing user attention
  bool get needsNameConfirmation =>
      name.trim().isEmpty || confidence == MatchConfidence.uncertain;

  bool get needsDosageConfirmation =>
      dosage == null ||
      dosage!.trim().isEmpty ||
      dosage!.toLowerCase().contains('needs confirmation');

  bool get needsFrequencyConfirmation =>
      frequency == null ||
      frequency!.trim().isEmpty ||
      frequency!.toLowerCase().contains('needs confirmation');

  bool get needsDurationConfirmation =>
      duration == null ||
      duration!.trim().isEmpty ||
      duration!.toLowerCase().contains('needs confirmation');

  bool get hasUnresolvedConfirmation =>
      needsNameConfirmation ||
      needsDosageConfirmation ||
      needsFrequencyConfirmation;

  ScannedPrescriptionItem clone() {
    return ScannedPrescriptionItem(
      id: id,
      name: name,
      genericName: genericName,
      strength: strength,
      dosage: dosage,
      dosageForm: dosageForm,
      frequency: frequency,
      timing: timing,
      duration: duration,
      startDate: startDate,
      endDate: endDate,
      instructions: instructions,
      confidence: confidence,
      isConfirmed: isConfirmed,
      rawSnippet: rawSnippet,
      alternativeMatches: List.from(alternativeMatches),
    );
  }
}

class ScannedPrescriptionResult {
  final List<ScannedPrescriptionItem> items;
  final String rawExtractedText;
  final Uint8List? imageBytes;
  final String? imagePath;
  final DateTime scanDate;

  ScannedPrescriptionResult({
    required this.items,
    this.rawExtractedText = '',
    this.imageBytes,
    this.imagePath,
    DateTime? scanDate,
  }) : scanDate = scanDate ?? DateTime.now();
}
