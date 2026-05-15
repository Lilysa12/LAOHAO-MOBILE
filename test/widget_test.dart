import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:laohao/main.dart';

void main() {
  testWidgets('Smoke test for Lao Hao App', (WidgetTester tester) async {
    // 1. Ubah MyApp menjadi LaoHaoApp agar sesuai dengan main.dart kita
    await tester.pumpWidget(const LaoHaoApp());

    // 2. Karena aplikasi counter (angka 0 dan tombol +) sudah kita hapus,
    // kita ubah test-nya menjadi sekadar mengecek apakah aplikasi berhasil 
    // dibangun (build) tanpa mengalami crash/error.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}