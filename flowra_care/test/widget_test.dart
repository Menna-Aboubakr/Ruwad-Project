import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flowra_care/data/disease_database.dart';
import 'package:flowra_care/main.dart';
import 'package:flowra_care/models/diagnosis_result.dart';
import 'package:flowra_care/screens/diagnosis_result_screen.dart';
import 'package:flowra_care/screens/home_screen.dart';
import 'package:flowra_care/screens/treatment_screen.dart';

void main() {
  testWidgets('Splash screen transitions to Home screen', (tester) async {
    await tester.pumpWidget(const PlantCareApp());

    expect(find.text('Flora Care'), findsOneWidget);
    expect(find.text('Smart Plant Disease Detection'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Scan with Camera'), findsOneWidget);
    expect(find.text('Upload from Gallery'), findsOneWidget);
  });

  testWidgets('Diseased result navigates to Treatment & Prevention screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DiagnosisResultScreen(
          imageInput: const LeafImageInput(sampleType: SampleLeafType.earlyBlight),
          diagnosis: DiseaseDatabase.tomatoEarlyBlight,
        ),
      ),
    );

    expect(find.text('Diagnosis Result'), findsOneWidget);
    expect(find.text('Early Blight'), findsOneWidget);
    expect(find.text('94%'), findsOneWidget);
    expect(find.text('Moderate'), findsOneWidget);
    expect(find.text('View Treatment'), findsOneWidget);

    await tester.tap(find.text('View Treatment'));
    await tester.pumpAndSettle();

    expect(find.byType(TreatmentScreen), findsOneWidget);
    expect(find.text('Treatment & Prevention'), findsOneWidget);
    expect(find.text('Tomato Early Blight'), findsOneWidget);
    expect(find.text('Treatment suggestions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Scan Another Plant'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Scan Another Plant'), findsOneWidget);
  });

  testWidgets('Healthy result displays healthy leaf card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DiagnosisResultScreen(
          imageInput: const LeafImageInput(sampleType: SampleLeafType.healthy),
          diagnosis: DiseaseDatabase.healthyTomato,
        ),
      ),
    );

    expect(find.text('Healthy leaf'), findsOneWidget);
    expect(find.text('Scan Another Plant'), findsOneWidget);
  });

  testWidgets('Low confidence result displays guidance and retry actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DiagnosisResultScreen(
          imageInput: const LeafImageInput(sampleType: SampleLeafType.blurry),
          diagnosis: DiseaseDatabase.lowConfidence,
        ),
      ),
    );

    expect(find.text('We can’t tell for sure'), findsOneWidget);
    expect(find.text('For a better photo'), findsOneWidget);
    expect(find.text('Upload Another Image'), findsOneWidget);
    expect(find.text('Retake with Camera'), findsOneWidget);
  });
}
