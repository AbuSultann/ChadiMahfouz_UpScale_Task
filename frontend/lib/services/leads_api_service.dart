import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/lead.dart';
import '../models/lead_status.dart';
import 'api_config.dart';
import 'api_exception.dart';

class LeadsApiService {
  LeadsApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;
  static const _timeout = Duration(seconds: 12);

  Future<List<Lead>> getLeads({String? search, LeadStatus? status}) async {
    final query = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (status != null) {
      query['status'] = status.apiValue;
    }

    final response = await _send(
      () => _client.get(_uri('/api/leads', query: query)),
    );
    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => Lead.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<Lead> createLead(LeadDraft draft) async {
    final response = await _send(
      () => _client.post(
        _uri('/api/leads'),
        headers: _jsonHeaders,
        body: jsonEncode(draft.toJson()),
      ),
      expectedStatuses: const {201},
    );
    return Lead.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Lead> updateLead(int id, LeadDraft draft) async {
    final response = await _send(
      () => _client.put(
        _uri('/api/leads/$id'),
        headers: _jsonHeaders,
        body: jsonEncode(draft.toJson()),
      ),
    );
    return Lead.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteLead(int id) async {
    await _send(
      () => _client.delete(_uri('/api/leads/$id')),
      expectedStatuses: const {204},
    );
  }

  void close() => _client.close();

  Uri _uri(String path, {Map<String, String>? query}) => Uri.parse(
    '$_baseUrl$path',
  ).replace(queryParameters: query?.isEmpty == true ? null : query);

  Future<http.Response> _send(
    Future<http.Response> Function() request, {
    Set<int> expectedStatuses = const {200},
  }) async {
    try {
      final response = await request().timeout(_timeout);
      if (!expectedStatuses.contains(response.statusCode)) {
        throw ApiException(
          _messageFrom(response),
          statusCode: response.statusCode,
        );
      }
      return response;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Could not reach the API. Check that the backend is running and try again.',
      );
    } on FormatException {
      throw const ApiException('The server returned an unexpected response.');
    }
  }

  String _messageFrom(http.Response response) {
    if (response.statusCode == 404) {
      return 'The requested lead could not be found.';
    }
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final errors = body['errors'];
      if (errors is Map<String, dynamic>) {
        final messages = errors.values
            .whereType<List<dynamic>>()
            .expand((items) => items)
            .whereType<String>();
        if (messages.isNotEmpty) {
          return messages.join(' ');
        }
      }
      return (body['detail'] ??
              body['title'] ??
              'The request could not be completed.')
          .toString();
    } on FormatException {
      return 'The request could not be completed.';
    }
  }

  static const _jsonHeaders = {'Content-Type': 'application/json'};
}
