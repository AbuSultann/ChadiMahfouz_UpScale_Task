import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:upscale_leads/app.dart';
import 'package:upscale_leads/providers/leads_provider.dart';
import 'package:upscale_leads/services/leads_api_service.dart';

void main() {
  testWidgets(
    'complete lead workflow validates, searches, filters, edits, and confirms delete',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1200, 900);
      addTearDown(tester.view.reset);

      final server = _InMemoryLeadServer();
      final service = LeadsApiService(
        client: MockClient(server.handle),
        baseUrl: 'http://example.test',
      );
      addTearDown(service.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [leadsApiServiceProvider.overrideWithValue(service)],
          child: const UpscaleLeadsApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Maya Haddad'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Add lead'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Add lead').last);
      await tester.pump();
      expect(find.text('Name is required.'), findsOneWidget);
      expect(find.text('Company is required.'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Flow Lead');
      await tester.enterText(fields.at(1), 'Flow Company');
      await tester.enterText(fields.at(2), 'flow.lead@example.com');
      await tester.enterText(fields.at(3), '+1 202 555 0111');
      await tester.tap(find.widgetWithText(FilledButton, 'Add lead').last);
      await tester.pumpAndSettle();
      expect(find.text('Flow Lead'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Flow');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Flow Lead'), findsOneWidget);
      expect(find.text('Maya Haddad'), findsNothing);

      await tester.tap(find.text('All statuses'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New').last);
      await tester.pumpAndSettle();
      expect(find.text('Flow Lead'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit Flow Lead'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Flow Company Updated',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
      await tester.pumpAndSettle();
      expect(find.text('Flow Company Updated'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete Flow Lead'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('This action cannot be undone.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Flow Lead'), findsOneWidget);

      await tester.tap(find.byTooltip('Delete Flow Lead'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Flow Lead'), findsNothing);
    },
  );
}

class _InMemoryLeadServer {
  final List<Map<String, dynamic>> _leads = [
    {
      'id': 1,
      'name': 'Maya Haddad',
      'company': 'Cedar & Co.',
      'email': 'maya@example.com',
      'phone': '+961 70 555 014',
      'status': 'Qualified',
      'lastContactDate': '2026-08-07T00:00:00',
      'createdAt': '2026-08-01T10:00:00Z',
      'updatedAt': '2026-08-07T10:00:00Z',
    },
  ];

  Future<http.Response> handle(http.Request request) async {
    final segments = request.url.pathSegments;
    final id = segments.length == 3 ? int.tryParse(segments.last) : null;

    if (request.method == 'GET') {
      final search = request.url.queryParameters['search']?.toLowerCase();
      final status = request.url.queryParameters['status'];
      final matches = _leads.where((lead) {
        final searchable = '${lead['name']} ${lead['company']}'.toLowerCase();
        return (search == null || searchable.contains(search)) &&
            (status == null || lead['status'] == status);
      }).toList();
      return _json(matches);
    }

    if (request.method == 'POST') {
      final input = jsonDecode(request.body) as Map<String, dynamic>;
      final created = _withServerFields(input, 2);
      _leads.add(created);
      return _json(created, statusCode: 201);
    }

    if (request.method == 'PUT' && id != null) {
      final index = _leads.indexWhere((lead) => lead['id'] == id);
      final input = jsonDecode(request.body) as Map<String, dynamic>;
      final updated = {
        ..._leads[index],
        ...input,
        'updatedAt': '2026-08-07T12:00:00Z',
      };
      _leads[index] = updated;
      return _json(updated);
    }

    if (request.method == 'DELETE' && id != null) {
      _leads.removeWhere((lead) => lead['id'] == id);
      return http.Response('', 204);
    }

    return http.Response('', 404);
  }

  Map<String, dynamic> _withServerFields(Map<String, dynamic> input, int id) =>
      {
        ...input,
        'id': id,
        'lastContactDate': '${input['lastContactDate']}T00:00:00',
        'createdAt': '2026-08-07T12:00:00Z',
        'updatedAt': '2026-08-07T12:00:00Z',
      };

  http.Response _json(Object value, {int statusCode = 200}) => http.Response(
    jsonEncode(value),
    statusCode,
    headers: {'content-type': 'application/json'},
  );
}
