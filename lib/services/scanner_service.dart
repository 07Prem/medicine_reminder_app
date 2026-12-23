import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scanner_models.dart';
import 'medicine_recommendation_service.dart';

/// Thrown when a captured or gallery-selected image is not a valid
/// medicine package or doctor's prescription, or contains no readable text.
class InvalidScanException implements Exception {
  final String title;
  final String message;

  const InvalidScanException({
    required this.title,
    required this.message,
  });

  @override
  String toString() => message;
}

class ScannerService {
  static const String _prefApiUrlKey = 'php_scanner_api_url';
  static const String _defaultApiUrl = 'http://localhost/api';

  static const List<String> commonDosageForms = [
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

  static const List<String> commonManufacturers = [
    'Cipla Ltd',
    'Sun Pharma',
    'Dr. Reddy\'s Labs',
    'Abbott Healthcare',
    'GlaxoSmithKline',
    'Lupin Pharmaceuticals',
    'Torrent Pharma',
    'Mankind Pharma',
    'Alkem Laboratories',
    'Zydus Healthcare',
    'Intas Pharmaceuticals',
    'Glenmark Pharma',
    'Micro Labs Ltd',
    'Alembic Pharma',
    'Pfizer Ltd',
    'Sanofi India',
  ];

  static const Set<String> _stopWords = {
    'tab',
    'tabs',
    'tablet',
    'tablets',
    'cap',
    'caps',
    'capsule',
    'capsules',
    'syr',
    'syrup',
    'inj',
    'injection',
    'susp',
    'suspension',
    'drop',
    'drops',
    'for',
    'the',
    'and',
    'with',
    'days',
    'day',
    'week',
    'weeks',
    'month',
    'months',
    'after',
    'before',
    'food',
    'meal',
    'empty',
    'stomach',
    'take',
    'once',
    'twice',
    'thrice',
    'daily',
    'night',
    'bedtime',
    'sos',
    'prn',
    'bid',
    'tid',
    'qid',
    'tds',
    'od',
    'bd',
    'hs',
    'mfg',
    'exp',
    'mrp',
    'batch',
    'lot',
    'store',
    'below',
    'keep',
    'reach',
    'children',
    'warning',
    'prescription',
    'doctor',
    'clinic',
    'hospital',
    'patient',
    'date',
    'relief',
    'fever',
    'pain',
  };

  static final _strengthRegex = RegExp(
    r'\b(\d+(?:\.\d+)?)\s*(mg|g|mcg|ml|iu|%|mg\/ml)\b',
    caseSensitive: false,
  );

  static final _prescriptionContextRegex = RegExp(
    r'\b(rx|dr\.?|doctor|clinic|hospital|patient|mbbs|md|tab\.?|cap\.?|syr\.?|inj\.?|drops|inhaler|od|bd|bid|tds|tid|qid|hs|sos|prn|before food|after food|empty stomach|for\s+\d+\s*(?:days?|weeks?|months?))\b',
    caseSensitive: false,
  );

  static final _packageContextRegex = RegExp(
    r'\b(tablets?|capsules?|syrup|suspension|injection|drops|inhaler|ointment|cream|gel|ip|bp|usp|batch|b\.?\s*no|mfg|exp|mrp|composition|each\s+film|dosage|contains|pharma|labs?)\b',
    caseSensitive: false,
  );

  // Retrieve configured PHP API base URL
  static Future<String> getApiBaseUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefApiUrlKey) ?? _defaultApiUrl;
    } catch (e) {
      return _defaultApiUrl;
    }
  }

  // Set custom PHP API base URL
  static Future<void> setApiBaseUrl(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefApiUrlKey, url.trim());
    } catch (e) {
      debugPrint('Failed to save API URL: $e');
    }
  }

  /// Runs real on-device ML Kit OCR on an image file captured from camera or
  /// picked from the gallery. Works 100% offline on Android and iOS.
  static Future<String> extractTextFromImageFile(String filePath) async {
    if (kIsWeb) {
      throw const InvalidScanException(
        title: 'Mobile Device Required',
        message:
            'On-device camera and gallery OCR runs on Android and iOS devices. Please test scanning on your connected phone.',
      );
    }

    if (filePath.trim().isEmpty) {
      throw const InvalidScanException(
        title: 'Invalid Image',
        message:
            'Could not read the selected image file. Please retake the photo or select another image.',
      );
    }

    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(filePath);
      final recognizedText = await textRecognizer.processImage(inputImage);
      return recognizedText.text.trim();
    } catch (e) {
      debugPrint('ML Kit OCR error: $e');
      throw const InvalidScanException(
        title: 'Could Not Read Image',
        message:
            'Unable to read text from this image. Make sure the photo is clear, bright, and properly focused.',
      );
    } finally {
      await textRecognizer.close();
    }
  }

  /// Process medicine packaging image using real on-device ML Kit OCR
  /// (or explicit `rawInputText` for unit tests / clearly-labeled sample previews).
  /// Strictly rejects random non-medicine photos.
  static Future<ScannedPackageResult> scanMedicinePackage({
    required Uint8List imageBytes,
    String? imagePath,
    String? rawInputText,
  }) async {
    final bool isRealPhoto = rawInputText == null || rawInputText.trim().isEmpty;

    if (isRealPhoto) {
      final baseUrl = await getApiBaseUrl();
      final apiResult = await _queryBackendPackageOcr(baseUrl, imageBytes);
      if (apiResult != null) return apiResult;
    }

    final textToProcess = isRealPhoto
        ? await extractTextFromImageFile(imagePath ?? '')
        : rawInputText;

    if (textToProcess.trim().length < 4) {
      throw const InvalidScanException(
        title: 'No Text Detected',
        message:
            'This photo does not contain readable medicine label text. Please capture a clear, close-up photo of the medicine strip, bottle, or box.',
      );
    }

    final result = parsePackageText(
      textToProcess,
      imageBytes: imageBytes,
      imagePath: imagePath,
    );

    // Reject random non-medicine images (selfies, walls, food, receipts, etc.)
    if (isRealPhoto) {
      _validatePackageResult(result, textToProcess);
    }

    return result;
  }

  /// Process doctor's prescription image using real on-device ML Kit OCR
  /// (or explicit `rawInputText` for unit tests / clearly-labeled sample previews).
  /// Strictly rejects non-prescription images.
  static Future<ScannedPrescriptionResult> scanDoctorPrescription({
    required Uint8List imageBytes,
    String? imagePath,
    String? rawInputText,
  }) async {
    final bool isRealPhoto = rawInputText == null || rawInputText.trim().isEmpty;

    if (isRealPhoto) {
      final baseUrl = await getApiBaseUrl();
      final apiResult = await _queryBackendPrescriptionOcr(baseUrl, imageBytes);
      if (apiResult != null) return apiResult;
    }

    final textToProcess = isRealPhoto
        ? await extractTextFromImageFile(imagePath ?? '')
        : rawInputText;

    if (textToProcess.trim().length < 6) {
      throw const InvalidScanException(
        title: 'No Prescription Text Detected',
        message:
            'No readable prescription text was found in this image. Please capture a clear, well-lit photo of the doctor\'s prescription.',
      );
    }

    final result = parsePrescriptionText(
      textToProcess,
      imageBytes: imageBytes,
      imagePath: imagePath,
    );

    // Reject random photos that are not doctor prescriptions.
    if (isRealPhoto) {
      _validatePrescriptionResult(result, textToProcess);
    }

    return result;
  }

  @visibleForTesting
  static void validatePackageTextForTest(String rawText) {
    final result = parsePackageText(rawText);
    _validatePackageResult(result, rawText);
  }

  @visibleForTesting
  static void validatePrescriptionTextForTest(String rawText) {
    final result = parsePrescriptionText(rawText);
    _validatePrescriptionResult(result, rawText);
  }

  static void _validatePackageResult(
    ScannedPackageResult result,
    String rawText,
  ) {
    final hasStrongMatch = result.confidence == MatchConfidence.high ||
        result.confidence == MatchConfidence.medium;
    final hasStrength =
        result.strength != null && result.strength!.trim().isNotEmpty;
    final packageKeywords =
        _packageContextRegex.allMatches(rawText).map((m) => m.group(0)!.toLowerCase()).toSet();

    final isLikelyMedicinePackage =
        hasStrongMatch || (hasStrength && packageKeywords.isNotEmpty) || packageKeywords.length >= 2;

    if (!isLikelyMedicinePackage) {
      throw const InvalidScanException(
        title: 'Not a Medicine Package',
        message:
            'This image does not appear to be a valid medicine strip, bottle, or box. Please take a clear photo showing the medicine name and dosage.',
      );
    }
  }

  static void _validatePrescriptionResult(
    ScannedPrescriptionResult result,
    String rawText,
  ) {
    final contextSignals = _prescriptionContextRegex
        .allMatches(rawText)
        .map((m) => m.group(0)!.toLowerCase())
        .toSet()
        .length;
    final matchedMeds = result.items
        .where(
          (i) =>
              i.confidence == MatchConfidence.high ||
              i.confidence == MatchConfidence.medium,
        )
        .length;
    final hasStrengths = _strengthRegex.hasMatch(rawText);

    final isValidPrescription = result.items.isNotEmpty &&
        (matchedMeds >= 1 && (contextSignals >= 1 || hasStrengths) ||
            (contextSignals >= 3 && hasStrengths));

    if (!isValidPrescription) {
      throw const InvalidScanException(
        title: 'Invalid Prescription Photo',
        message:
            'This image does not appear to be a valid doctor\'s prescription. No clear prescription format or medicine names were detected. Please upload a sharp photo of the doctor\'s prescription.',
      );
    }
  }

  /// Parse text extracted from a medicine package
  static ScannedPackageResult parsePackageText(
    String rawText, {
    Uint8List? imageBytes,
    String? imagePath,
  }) {
    final cleanText = rawText.trim();
    if (cleanText.isEmpty) {
      return ScannedPackageResult(
        confidence: MatchConfidence.uncertain,
        rawExtractedText: rawText,
        imageBytes: imageBytes,
        imagePath: imagePath,
      );
    }

    // 1. Detect Strength (e.g. 650 mg, 500mg, 10 mg/ml, 250 mcg)
    final strengthMatch = _strengthRegex.firstMatch(cleanText);
    final detectedStrength = strengthMatch?.group(0)?.trim();

    // 2. Detect Dosage Form
    final detectedForm = _detectDosageForm(cleanText.toLowerCase());

    // 3. Detect Manufacturer
    String? detectedManufacturer;
    final lowerText = cleanText.toLowerCase();
    for (final mfg in commonManufacturers) {
      final keyword = mfg.split(' ').first.toLowerCase();
      if (lowerText.contains(keyword)) {
        detectedManufacturer = mfg;
        break;
      }
    }

    // 4. Match against Medicine Recommendation catalogue (multi-word + fuzzy OCR)
    final matchInfo = _findCatalogueMatchInText(cleanText);

    return ScannedPackageResult(
      brandName: matchInfo.best?.name,
      genericName: matchInfo.best?.genericName,
      strength: detectedStrength,
      dosageForm: detectedForm ?? matchInfo.best?.type ?? 'Tablet',
      manufacturer: detectedManufacturer,
      confidence: matchInfo.confidence,
      alternativeMatches: matchInfo.alternatives,
      rawExtractedText: rawText,
      imageBytes: imageBytes,
      imagePath: imagePath,
    );
  }

  /// Parse text extracted from a doctor's prescription
  static ScannedPrescriptionResult parsePrescriptionText(
    String rawText, {
    Uint8List? imageBytes,
    String? imagePath,
  }) {
    final cleanText = rawText.trim();
    if (cleanText.isEmpty) {
      return ScannedPrescriptionResult(
        items: [],
        rawExtractedText: rawText,
        imageBytes: imageBytes,
        imagePath: imagePath,
      );
    }

    final lines = cleanText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !_isHeaderOrFooterLine(l))
        .toList();

    final List<ScannedPrescriptionItem> parsedItems = [];
    final seenNames = <String>{};

    for (final line in lines) {
      final item = _parsePrescriptionLine(line);
      if (item != null) {
        final dedupeKey = '${item.name.toLowerCase()}|${item.strength ?? ''}';
        if (seenNames.add(dedupeKey)) {
          parsedItems.add(item);
        }
      }
    }

    return ScannedPrescriptionResult(
      items: parsedItems,
      rawExtractedText: rawText,
      imageBytes: imageBytes,
      imagePath: imagePath,
    );
  }

  static String? _detectDosageForm(String lowerText) {
    if (RegExp(r'\b(tablet|tablets|tab\.?|tabs)\b').hasMatch(lowerText)) {
      return 'Tablet';
    } else if (RegExp(r'\b(capsule|capsules|cap\.?|caps)\b').hasMatch(lowerText)) {
      return 'Capsule';
    } else if (RegExp(r'\b(syrup|syr\.?|liquid)\b').hasMatch(lowerText)) {
      return 'Syrup';
    } else if (RegExp(r'\b(suspension|susp\.?)\b').hasMatch(lowerText)) {
      return 'Suspension';
    } else if (RegExp(r'\b(injection|inj\.?)\b').hasMatch(lowerText)) {
      return 'Injection';
    } else if (RegExp(r'\b(drops|eye drops|ear drops)\b').hasMatch(lowerText)) {
      return 'Drops';
    } else if (RegExp(r'\b(inhaler|rotacap)\b').hasMatch(lowerText)) {
      return 'Inhaler';
    } else if (RegExp(r'\b(ointment|cream)\b').hasMatch(lowerText)) {
      return 'Ointment';
    } else if (RegExp(r'\bgel\b').hasMatch(lowerText)) {
      return 'Gel';
    }
    return null;
  }

  static ({
    MedicineRecommendation? best,
    MatchConfidence confidence,
    List<MedicineRecommendation> alternatives,
  }) _findCatalogueMatchInText(String text) {
    final words = text
        .split(RegExp(r'[\s,\n\r\t\-–:;()\/]+'))
        .map((w) => w.replaceAll(RegExp(r'^[^A-Za-z0-9]+|[^A-Za-z0-9]+$'), ''))
        .where((w) => w.length >= 2)
        .toList();

    MedicineRecommendation? bestMatch;
    MatchConfidence confidence = MatchConfidence.uncertain;
    final alternatives = <MedicineRecommendation>[];

    void addAlt(MedicineRecommendation rec) {
      if (!alternatives.any((a) => a.name.toLowerCase() == rec.name.toLowerCase())) {
        alternatives.add(rec);
      }
    }

    // 1. Try 2-word phrases first (e.g. "Dolo 650", "Alex Syrup", "Montair LC")
    for (var i = 0; i < words.length - 1; i++) {
      final phrase = '${words[i]} ${words[i + 1]}';
      final exact = MedicineRecommendationService.findBestMatch(phrase);
      if (exact != null && exact.isExact) {
        addAlt(exact.match);
        bestMatch = exact.match;
        confidence = MatchConfidence.high;
        break;
      }
    }

    // 2. Try single words with exact then OCR-fuzzy matching
    for (final word in words) {
      if (word.length < 3 ||
          RegExp(r'^\d+$').hasMatch(word) ||
          _stopWords.contains(word.toLowerCase())) {
        continue;
      }

      final fuzzy = MedicineRecommendationService.findBestMatch(word);
      if (fuzzy != null) {
        addAlt(fuzzy.match);
        if (fuzzy.isExact) {
          if (confidence != MatchConfidence.high) {
            bestMatch = fuzzy.match;
            confidence = MatchConfidence.high;
          }
        } else if (confidence == MatchConfidence.uncertain ||
            confidence == MatchConfidence.low) {
          bestMatch = fuzzy.match;
          confidence = MatchConfidence.medium;
        }
      }

      final suggestions = MedicineRecommendationService.getSuggestions(word, limit: 4);
      for (final s in suggestions) {
        addAlt(s);
      }

      if (confidence == MatchConfidence.high) break;
    }

    if (bestMatch == null && alternatives.isNotEmpty) {
      bestMatch = alternatives.first;
      confidence = MatchConfidence.low;
    }

    return (best: bestMatch, confidence: confidence, alternatives: alternatives);
  }

  static bool _isHeaderOrFooterLine(String line) {
    final lower = line.toLowerCase();
    if (lower.startsWith('dr.') ||
        lower.startsWith('doctor') ||
        lower.contains('clinic') ||
        lower.contains('hospital') ||
        lower == 'rx' ||
        lower == 'rx:' ||
        lower.contains('date:') ||
        lower.contains('patient') ||
        lower.startsWith('age:') ||
        lower.startsWith('signature') ||
        lower.contains('reg. no') ||
        lower.contains('reg no') ||
        lower.contains('health center') ||
        lower.contains('address') ||
        lower.contains('phone') ||
        lower.contains('contact') ||
        lower.contains('follow up') ||
        lower.contains('diagnosis') ||
        lower.contains('chief complaint')) {
      return true;
    }
    return false;
  }

  static ScannedPrescriptionItem? _parsePrescriptionLine(String line) {
    final cleanLine = line
        .replaceAll(RegExp(r'^\s*(?:rx[:\s]+)?\d+[\.\)]\s*', caseSensitive: false), '')
        .trim();
    if (cleanLine.length < 3) return null;

    final lowerLine = cleanLine.toLowerCase();

    // 1. Detect Strength
    final strengthMatch = _strengthRegex.firstMatch(cleanLine);
    final detectedStrength = strengthMatch?.group(0)?.trim();

    // 2. Detect Clinical Frequency Abbreviations (never invent a schedule)
    String detectedFrequency;
    if (RegExp(r'\b(od|o\.d\.|1-0-0|0-1-0|0-0-1|once daily|once a day)\b').hasMatch(lowerLine)) {
      detectedFrequency = 'OD (Once a day)';
    } else if (RegExp(r'\b(bd|b\.d\.|bid|b\.i\.d\.|1-0-1|0-1-1|1-1-0|twice daily|twice a day)\b').hasMatch(lowerLine)) {
      detectedFrequency = 'BD (Twice a day)';
    } else if (RegExp(r'\b(tds|t\.d\.s\.|tid|t\.i\.d\.|1-1-1|thrice daily|three times)\b').hasMatch(lowerLine)) {
      detectedFrequency = 'TDS (Three times a day)';
    } else if (RegExp(r'\b(qid|q\.i\.d\.|1-1-1-1|four times)\b').hasMatch(lowerLine)) {
      detectedFrequency = 'QID (Four times a day)';
    } else if (RegExp(r'\b(sos|s\.o\.s\.|prn|as needed)\b').hasMatch(lowerLine)) {
      detectedFrequency = 'SOS (As needed)';
    } else if (RegExp(r'\b(hs|h\.s\.|bedtime|at night)\b').hasMatch(lowerLine)) {
      detectedFrequency = 'HS (At bedtime)';
    } else {
      detectedFrequency = 'Needs confirmation';
    }

    // 3. Detect Timing / Food relation (word-boundary safe)
    String? detectedTiming;
    if (RegExp(r'\b(before food|b\/f|empty stomach|ac|a\.c\.)\b').hasMatch(lowerLine)) {
      detectedTiming = 'Before food';
    } else if (RegExp(r'\b(after food|a\/f|pc|p\.c\.|post meal)\b').hasMatch(lowerLine)) {
      detectedTiming = 'After food';
    } else if (RegExp(r'\b(with food|with meal)\b').hasMatch(lowerLine)) {
      detectedTiming = 'With food';
    }

    // 4. Detect Duration
    final durationRegex = RegExp(r'\b(for\s+)?(\d+\s*(?:days?|weeks?|months?))\b', caseSensitive: false);
    final durationMatch = durationRegex.firstMatch(cleanLine);
    final detectedDuration =
        durationMatch != null ? durationMatch.group(2)?.trim() : 'Needs confirmation';

    // 5. Detect Dosage Form
    final detectedForm = _detectDosageForm(lowerLine) ?? 'Tablet';

    // 6. Match Medicine Name against Catalogue (multi-word + fuzzy OCR)
    final matchInfo = _findCatalogueMatchInText(cleanLine);
    final hasFormPrefix =
        RegExp(r'\b(tab|cap|syr|inj|drops|inhaler|susp|oint|gel)\.?\b').hasMatch(lowerLine);

    if (matchInfo.best == null &&
        detectedStrength == null &&
        detectedFrequency == 'Needs confirmation' &&
        !hasFormPrefix) {
      return null;
    }

    final fallbackTokens = cleanLine
        .split(RegExp(r'[\s,\-]+'))
        .where((t) =>
            t.length > 2 &&
            !RegExp(r'^\d').hasMatch(t) &&
            !_stopWords.contains(t.toLowerCase()))
        .toList();

    final medicineName = matchInfo.best?.name ??
        (fallbackTokens.isNotEmpty ? fallbackTokens.first : 'Needs confirmation');

    return ScannedPrescriptionItem(
      name: medicineName,
      genericName: matchInfo.best?.genericName,
      strength: detectedStrength ?? 'Needs confirmation',
      dosage: detectedStrength != null
          ? '1 $detectedForm ($detectedStrength)'
          : 'Needs confirmation',
      dosageForm: _detectDosageForm(lowerLine) ?? matchInfo.best?.type ?? detectedForm,
      frequency: detectedFrequency,
      timing: detectedTiming,
      duration: detectedDuration,
      startDate: DateTime.now(),
      endDate: _calculateEndDate(detectedDuration),
      instructions: detectedTiming != null ? 'Take $detectedTiming' : null,
      confidence: matchInfo.confidence,
      isConfirmed: false,
      rawSnippet: cleanLine,
      alternativeMatches: matchInfo.alternatives,
    );
  }

  static DateTime? _calculateEndDate(String? duration) {
    if (duration == null || duration.toLowerCase().contains('needs confirmation')) {
      return null;
    }
    final match = RegExp(r'(\d+)\s*(days?|weeks?|months?)', caseSensitive: false).firstMatch(duration);
    if (match != null) {
      final count = int.tryParse(match.group(1) ?? '7') ?? 7;
      final unit = match.group(2)?.toLowerCase() ?? 'day';
      if (unit.startsWith('day')) {
        return DateTime.now().add(Duration(days: count));
      } else if (unit.startsWith('week')) {
        return DateTime.now().add(Duration(days: count * 7));
      } else if (unit.startsWith('month')) {
        return DateTime.now().add(Duration(days: count * 30));
      }
    }
    return null;
  }

  // --- BACKEND API INTEGRATION BOUNDARY ---

  static Future<ScannedPackageResult?> _queryBackendPackageOcr(
    String baseUrl,
    Uint8List imageBytes,
  ) async {
    return null;
  }

  static Future<ScannedPrescriptionResult?> _queryBackendPrescriptionOcr(
    String baseUrl,
    Uint8List imageBytes,
  ) async {
    return null;
  }
}
