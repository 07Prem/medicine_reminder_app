import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_reminder_app/models/scanner_models.dart';
import 'package:medicine_reminder_app/services/scanner_service.dart';

void main() {
  group('Smart Medicine Scanner Tests', () {
    test('Medicine packaging extraction correctly identifies brand, generic, strength, form and manufacturer', () {
      const samplePackageText = '''
DOLO 650
Paracetamol Tablets IP 650 mg
Batch No: DL2489
Mfg: Micro Labs Ltd
For relief of fever and mild to moderate pain
''';

      final result = ScannerService.parsePackageText(samplePackageText);

      expect(result.brandName, isNotNull);
      expect(result.brandName!.toLowerCase(), contains('dolo'));
      expect(result.genericName, equals('Paracetamol'));
      expect(result.strength, equals('650 mg'));
      expect(result.dosageForm, equals('Tablet'));
      expect(result.manufacturer, equals('Micro Labs Ltd'));
      expect(result.confidence, equals(MatchConfidence.high));
    });

    test('Doctor prescription extraction parses multiple medicines with clinical abbreviations', () {
      const samplePrescriptionText = '''
Dr. R. Sharma, MD
City Health Clinic
Patient: Alex Doe | Date: 12-Oct-2026

Rx:
1. Tab. Dolo 650 mg - 1 tab - TDS - After food - for 5 days
2. Cap. Amoxicillin 500 mg - 1 cap - BD - After food - for 7 days
3. Tab. Pantoprazole 40 mg - 1 tab - OD - Before food - for 7 days
4. Tab. Cetirizine 10 mg - 1 tab - HS - for 3 days
''';

      final result = ScannerService.parsePrescriptionText(samplePrescriptionText);

      expect(result.items.length, equals(4));

      // 1. Dolo
      final dolo = result.items[0];
      expect(dolo.name.toLowerCase(), contains('dolo'));
      expect(dolo.strength, equals('650 mg'));
      expect(dolo.frequency, equals('TDS (Three times a day)'));
      expect(dolo.timing, equals('After food'));
      expect(dolo.duration, equals('5 days'));

      // 2. Amoxicillin
      final amox = result.items[1];
      expect(amox.name, equals('Amoxicillin'));
      expect(amox.strength, equals('500 mg'));
      expect(amox.dosageForm, equals('Capsule'));
      expect(amox.frequency, equals('BD (Twice a day)'));
      expect(amox.timing, equals('After food'));
      expect(amox.duration, equals('7 days'));

      // 3. Pantoprazole
      final panto = result.items[2];
      expect(panto.name, equals('Pantoprazole'));
      expect(panto.strength, equals('40 mg'));
      expect(panto.frequency, equals('OD (Once a day)'));
      expect(panto.timing, equals('Before food'));

      // 4. Cetirizine
      final ceti = result.items[3];
      expect(ceti.name, equals('Cetirizine'));
      expect(ceti.strength, equals('10 mg'));
      expect(ceti.frequency, equals('HS (At bedtime)'));
    });

    test('Doctor prescription flags ambiguous or unwritten dosage as Needs confirmation and does not invent schedules', () {
      const ambiguousPrescription = '''
Rx:
1. Azithromycin 500 mg - for 3 days
2. SomeUnknownMed - TDS
''';

      final result = ScannerService.parsePrescriptionText(ambiguousPrescription);

      expect(result.items.length, equals(2));

      // Azithromycin has no frequency specified -> Must be flagged as 'Needs confirmation'
      final azithro = result.items[0];
      expect(azithro.name, equals('Azithromycin'));
      expect(azithro.strength, equals('500 mg'));
      expect(azithro.frequency, equals('Needs confirmation'));
      expect(azithro.needsFrequencyConfirmation, isTrue);

      // Unknown med has no strength/dosage specified -> Must be flagged as 'Needs confirmation'
      final unknown = result.items[1];
      expect(unknown.dosage, equals('Needs confirmation'));
      expect(unknown.needsDosageConfirmation, isTrue);
      expect(unknown.frequency, equals('TDS (Three times a day)'));
    });

    test('SOS frequency abbreviation is recognized without assuming daily schedule', () {
      const sosPrescription = '''
Rx:
1. Paracetamol 500 mg - SOS
''';

      final result = ScannerService.parsePrescriptionText(sosPrescription);
      expect(result.items.length, equals(1));
      expect(result.items.first.frequency, equals('SOS (As needed)'));
    });

    test('OCR typo normalization resolves proper medicine names', () {
      const noisyPrescription = '''
Dr. A. Patel
Rx:
1. Tab. Paracetam0l 500 mg - BD - After food - for 3 days
2. Cap. Am0xicillin 500 mg - TDS - for 5 days
''';

      final result = ScannerService.parsePrescriptionText(noisyPrescription);
      expect(result.items.length, equals(2));
      expect(result.items[0].name, equals('Paracetamol'));
      expect(result.items[1].name, equals('Amoxicillin'));
    });

    test('Strict validator rejects random non-medical photos for package and prescription', () {
      const randomReceipt = '''
Cafe Delight
Coffee Latte 150
Sandwich 220
Total 370
Thank you for visiting!
''';
      const randomSelfieText = 'Happy Birthday Alex!';

      expect(
        () => ScannerService.validatePackageTextForTest(randomReceipt),
        throwsA(isA<InvalidScanException>()),
      );
      expect(
        () => ScannerService.validatePackageTextForTest(randomSelfieText),
        throwsA(isA<InvalidScanException>()),
      );
      expect(
        () => ScannerService.validatePrescriptionTextForTest(randomReceipt),
        throwsA(isA<InvalidScanException>()),
      );
      expect(
        () => ScannerService.validatePrescriptionTextForTest(randomSelfieText),
        throwsA(isA<InvalidScanException>()),
      );

      // Valid prescription & package pass strict validation cleanly
      expect(
        () => ScannerService.validatePackageTextForTest(
          'DOLO 650\nParacetamol Tablets IP 650 mg\nBatch DL2489',
        ),
        returnsNormally,
      );
      expect(
        () => ScannerService.validatePrescriptionTextForTest(
          'Dr. Sharma\nRx:\n1. Tab. Dolo 650 mg - TDS - After food - for 5 days',
        ),
        returnsNormally,
      );
    });
  });
}
