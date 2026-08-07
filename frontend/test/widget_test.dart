import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upscale_leads/models/lead.dart';
import 'package:upscale_leads/models/lead_status.dart';
import 'package:upscale_leads/widgets/lead_card.dart';

void main() {
  testWidgets('lead card displays required fields and exposes actions', (
    tester,
  ) async {
    var edited = false;
    var deleted = false;
    final lead = Lead(
      id: 1,
      name: 'Maya Haddad',
      company: 'Cedar & Co.',
      email: 'maya@example.com',
      phone: '+961 70 555 014',
      status: LeadStatus.qualified,
      lastContactDate: DateTime(2026, 8, 7),
      createdAt: DateTime(2026, 8, 1),
      updatedAt: DateTime(2026, 8, 7),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LeadCard(
            lead: lead,
            onEdit: () => edited = true,
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );

    expect(find.text('Maya Haddad'), findsOneWidget);
    expect(find.text('Cedar & Co.'), findsOneWidget);
    expect(find.text('Qualified'), findsOneWidget);
    expect(find.textContaining('Last contact'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit Maya Haddad'));
    await tester.tap(find.byTooltip('Delete Maya Haddad'));
    expect(edited, isTrue);
    expect(deleted, isTrue);
  });
}
