import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upscale_leads/app.dart';
import 'package:upscale_leads/models/lead.dart';
import 'package:upscale_leads/models/lead_status.dart';
import 'package:upscale_leads/providers/leads_provider.dart';

void main() {
  setUpAll(() async {
    final robotoLoader = FontLoader('Roboto')
      ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([robotoLoader.load(), iconLoader.load()]);
  });

  final sizes = <String, Size>{
    'web': const Size(1440, 1000),
    'mobile': const Size(412, 915),
  };

  for (final entry in sizes.entries) {
    testWidgets('${entry.key} lead list screenshot', (tester) async {
      await _setSurface(tester, entry.value);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(UpscaleLeadsApp),
        matchesGoldenFile('../../screenshots/${entry.key}-leads.png'),
      );
    });

    testWidgets('${entry.key} add lead screenshot', (tester) async {
      await _setSurface(tester, entry.value);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      if (entry.key == 'web') {
        await tester.tap(find.widgetWithText(FilledButton, 'Add lead'));
      } else {
        await tester.tap(find.widgetWithText(FloatingActionButton, 'Add lead'));
      }
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(UpscaleLeadsApp),
        matchesGoldenFile('../../screenshots/${entry.key}-add-lead.png'),
      );
    });
  }
}

Widget _app() {
  return ProviderScope(
    overrides: [
      leadsControllerProvider.overrideWith(_FixtureLeadsController.new),
    ],
    child: const UpscaleLeadsApp(),
  );
}

Future<void> _setSurface(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

class _FixtureLeadsController extends LeadsController {
  @override
  LeadsState build() => LeadsState(leads: _fixtureLeads, isLoading: false);

  @override
  Future<void> load({bool showLoading = true}) async {}
}

final _fixtureLeads = <Lead>[
  _lead(1, 'Layla Farah', 'Juniper Health', LeadStatus.newLead, 0),
  _lead(2, 'Sophie Martin', 'Lumiere Retail', LeadStatus.newLead, 1),
  _lead(3, 'Maya Haddad', 'Cedar & Co.', LeadStatus.qualified, 2),
  _lead(4, 'Nour Saad', 'Blue Orbit Studio', LeadStatus.qualified, 4),
  _lead(5, 'Omar Nasser', 'Northstar Logistics', LeadStatus.contacted, 5),
  _lead(6, 'Elena Rossi', 'Vela Hospitality', LeadStatus.contacted, 7),
  _lead(7, 'Daniel Chen', 'Atlas Works', LeadStatus.won, 12),
  _lead(8, 'Karim Mansour', 'Vertex Advisory', LeadStatus.lost, 18),
];

Lead _lead(
  int id,
  String name,
  String company,
  LeadStatus status,
  int daysAgo,
) {
  final now = DateTime(2026, 8, 7, 12);
  return Lead(
    id: id,
    name: name,
    company: company,
    email: '${name.toLowerCase().replaceAll(' ', '.')}@example.com',
    phone: '+961 70 555 ${id.toString().padLeft(3, '0')}',
    status: status,
    lastContactDate: now.subtract(Duration(days: daysAgo)),
    createdAt: now.subtract(const Duration(days: 30)),
    updatedAt: now,
  );
}
