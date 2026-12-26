import 'package:epst_app/vues/ige/documents_certificatifs/payment_notice_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> afficher(WidgetTester tester, double prix) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PaymentNoticeBanner(
              prix: prix,
              expanded: true,
              onToggle: () {},
              onClose: () {},
            ),
          ),
        ),
      );

  testWidgets('annonce le prix fixé par l’administration', (tester) async {
    await afficher(tester, 5);

    expect(
      find.text(
        'Total à payer : 5 dollars, dont 1 dollar pour les frais de maintenance.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('(4 dollars)'), findsOneWidget);
    expect(find.textContaining('8 dollar'), findsNothing);
  });

  testWidgets('un document à 1 dollar ne paie que la maintenance', (
    tester,
  ) async {
    await afficher(tester, 1);

    expect(find.textContaining('est gratuit, mais 1 dollar'), findsOneWidget);
  });
}
