import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lead.dart';
import '../models/lead_status.dart';
import '../services/api_exception.dart';
import '../services/leads_api_service.dart';

final leadsApiServiceProvider = Provider<LeadsApiService>((ref) {
  final service = LeadsApiService();
  ref.onDispose(service.close);
  return service;
});

final leadsControllerProvider = NotifierProvider<LeadsController, LeadsState>(
  LeadsController.new,
);

class LeadsState {
  const LeadsState({
    this.leads = const [],
    this.isLoading = true,
    this.search = '',
    this.status,
    this.errorMessage,
  });

  final List<Lead> leads;
  final bool isLoading;
  final String search;
  final LeadStatus? status;
  final String? errorMessage;

  bool get hasFilters => search.isNotEmpty || status != null;

  LeadsState copyWith({
    List<Lead>? leads,
    bool? isLoading,
    String? search,
    LeadStatus? status,
    bool clearStatus = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeadsState(
      leads: leads ?? this.leads,
      isLoading: isLoading ?? this.isLoading,
      search: search ?? this.search,
      status: clearStatus ? null : (status ?? this.status),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class LeadsController extends Notifier<LeadsState> {
  @override
  LeadsState build() => const LeadsState();

  Future<void> load({bool showLoading = true}) async {
    state = state.copyWith(
      isLoading: showLoading || state.leads.isEmpty,
      clearError: true,
    );
    try {
      final leads = await ref
          .read(leadsApiServiceProvider)
          .getLeads(search: state.search, status: state.status);
      state = state.copyWith(leads: leads, isLoading: false, clearError: true);
    } on ApiException catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.message);
    }
  }

  Future<void> updateSearch(String search) async {
    if (search == state.search) return;
    state = state.copyWith(search: search);
    await load();
  }

  Future<void> updateStatus(LeadStatus? status) async {
    if (status == state.status) return;
    state = state.copyWith(status: status, clearStatus: status == null);
    await load();
  }

  Future<void> clearFilters() async {
    state = state.copyWith(search: '', clearStatus: true);
    await load();
  }

  Future<void> create(LeadDraft draft) async {
    await ref.read(leadsApiServiceProvider).createLead(draft);
    await load(showLoading: false);
  }

  Future<void> update(int id, LeadDraft draft) async {
    await ref.read(leadsApiServiceProvider).updateLead(id, draft);
    await load(showLoading: false);
  }

  Future<void> delete(int id) async {
    await ref.read(leadsApiServiceProvider).deleteLead(id);
    await load(showLoading: false);
  }
}
