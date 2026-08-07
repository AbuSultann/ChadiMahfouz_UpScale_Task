import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:upscale_leads/models/lead_status.dart';
import 'package:upscale_leads/services/leads_api_service.dart';

void main() {
  test(
    'getLeads sends search and status query parameters and parses results',
    () async {
      Uri? requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode([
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
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final service = LeadsApiService(
        client: client,
        baseUrl: 'http://example.test',
      );

      final leads = await service.getLeads(
        search: '  cedar  ',
        status: LeadStatus.qualified,
      );

      expect(requestedUri?.path, '/api/leads');
      expect(requestedUri?.queryParameters, {
        'search': 'cedar',
        'status': 'Qualified',
      });
      expect(leads.single.name, 'Maya Haddad');
      service.close();
    },
  );
}
