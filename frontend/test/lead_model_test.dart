import 'package:flutter_test/flutter_test.dart';
import 'package:upscale_leads/models/lead.dart';
import 'package:upscale_leads/models/lead_status.dart';

void main() {
  test('Lead parses API JSON and LeadDraft emits the API contract', () {
    final lead = Lead.fromJson({
      'id': 3,
      'name': 'Nour Saad',
      'company': 'Blue Orbit Studio',
      'email': 'nour@example.com',
      'phone': null,
      'status': 'Contacted',
      'lastContactDate': '2026-08-07T00:00:00',
      'createdAt': '2026-08-01T10:00:00Z',
      'updatedAt': '2026-08-07T10:00:00Z',
    });

    expect(lead.status, LeadStatus.contacted);
    expect(lead.company, 'Blue Orbit Studio');

    final payload = LeadDraft(
      name: lead.name,
      company: lead.company,
      email: lead.email,
      phone: lead.phone,
      status: LeadStatus.won,
      lastContactDate: DateTime(2026, 8, 9),
    ).toJson();

    expect(payload['status'], 'Won');
    expect(payload['lastContactDate'], '2026-08-09');
  });
}
