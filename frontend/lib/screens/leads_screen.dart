import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lead.dart';
import '../models/lead_status.dart';
import '../providers/leads_provider.dart';
import '../services/api_exception.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/lead_card.dart';
import '../widgets/leads_table.dart';
import '../widgets/metric_card.dart';
import 'lead_form_screen.dart';

class LeadsScreen extends ConsumerStatefulWidget {
  const LeadsScreen({super.key});

  @override
  ConsumerState<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends ConsumerState<LeadsScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(leadsControllerProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leadsControllerProvider);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 20,
        title: const _Brand(),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 860;
          if (!isDesktop) {
            return _buildMobileBody(state);
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PageHeader(isDesktop: true, onAdd: () => _openForm()),
                    const SizedBox(height: 16),
                    _Metrics(leads: state.leads),
                    const SizedBox(height: 16),
                    _Toolbar(
                      isDesktop: true,
                      searchController: _searchController,
                      state: state,
                      onSearchChanged: _onSearchChanged,
                      onStatusChanged: (status) => ref
                          .read(leadsControllerProvider.notifier)
                          .updateStatus(status),
                      onClear: _clearFilters,
                    ),
                    if (state.isLoading) ...[
                      const SizedBox(height: 10),
                      const LinearProgressIndicator(minHeight: 2),
                    ],
                    if (state.errorMessage != null &&
                        state.leads.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _InlineError(
                        message: state.errorMessage!,
                        onRetry: () =>
                            ref.read(leadsControllerProvider.notifier).load(),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Expanded(child: _buildContent(state, true)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: MediaQuery.sizeOf(context).width < 860
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add lead'),
            )
          : null,
    );
  }

  Widget _buildMobileBody(LeadsState state) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate.fixed([
                  _PageHeader(isDesktop: false, onAdd: () => _openForm()),
                  const SizedBox(height: 16),
                  _Metrics(leads: state.leads),
                  const SizedBox(height: 16),
                  _Toolbar(
                    isDesktop: false,
                    searchController: _searchController,
                    state: state,
                    onSearchChanged: _onSearchChanged,
                    onStatusChanged: (status) => ref
                        .read(leadsControllerProvider.notifier)
                        .updateStatus(status),
                    onClear: _clearFilters,
                  ),
                  if (state.isLoading) ...[
                    const SizedBox(height: 10),
                    const LinearProgressIndicator(minHeight: 2),
                  ],
                  if (state.errorMessage != null && state.leads.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _InlineError(
                      message: state.errorMessage!,
                      onRetry: () =>
                          ref.read(leadsControllerProvider.notifier).load(),
                    ),
                  ],
                ]),
              ),
            ),
            ..._buildMobileContent(state),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMobileContent(LeadsState state) {
    if (state.leads.isEmpty) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
          sliver: SliverFillRemaining(
            hasScrollBody: false,
            child: _buildContent(state, false),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index.isOdd) {
              return const SizedBox(height: 12);
            }

            final lead = state.leads[index ~/ 2];
            return LeadCard(
              lead: lead,
              onEdit: () => _openForm(lead),
              onDelete: () => _confirmDelete(lead),
            );
          }, childCount: state.leads.length * 2 - 1),
        ),
      ),
    ];
  }

  Widget _buildContent(LeadsState state, bool isDesktop) {
    if (state.isLoading && state.leads.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null && state.leads.isEmpty) {
      return EmptyState(
        title: 'Unable to load leads',
        message: state.errorMessage!,
        icon: Icons.cloud_off_outlined,
        actionLabel: 'Retry',
        onAction: () => ref.read(leadsControllerProvider.notifier).load(),
      );
    }
    if (state.leads.isEmpty) {
      return EmptyState(
        title: state.hasFilters ? 'No matching leads' : 'No leads yet',
        message: state.hasFilters
            ? 'Try changing the search term or status filter.'
            : 'Add your first lead to start building the pipeline.',
        icon: state.hasFilters
            ? Icons.search_off_outlined
            : Icons.people_outline,
        actionLabel: state.hasFilters ? 'Clear filters' : 'Add lead',
        onAction: state.hasFilters ? _clearFilters : () => _openForm(),
      );
    }

    if (isDesktop) {
      return LeadsTable(
        leads: state.leads,
        onEdit: _openForm,
        onDelete: _confirmDelete,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: state.leads.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final lead = state.leads[index];
        return LeadCard(
          lead: lead,
          onEdit: () => _openForm(lead),
          onDelete: () => _confirmDelete(lead),
        );
      },
    );
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(leadsControllerProvider.notifier).updateSearch(value.trim());
    });
  }

  Future<void> _clearFilters() async {
    _searchDebounce?.cancel();
    _searchController.clear();
    await ref.read(leadsControllerProvider.notifier).clearFilters();
  }

  Future<void> _openForm([Lead? lead]) async {
    final saved = await showLeadForm(context, lead: lead);
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lead == null
                ? 'Lead added successfully.'
                : 'Lead updated successfully.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(Lead lead) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Delete Lead?'),
        content: Text(
          'Are you sure you want to delete ${lead.name}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(leadsControllerProvider.notifier).delete(lead.id);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${lead.name} was deleted.')));
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.trending_up_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upscale Leads',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (MediaQuery.sizeOf(context).width >= 600)
              Text(
                'Business development workspace',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: const Color(0xFF667085)),
              ),
          ],
        ),
      ],
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.isDesktop, required this.onAdd});

  final bool isDesktop;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lead pipeline',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Track opportunities and keep every follow-up moving.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF667085),
                ),
              ),
            ],
          ),
        ),
        if (isDesktop)
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add lead'),
          ),
      ],
    );
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics({required this.leads});

  final List<Lead> leads;

  @override
  Widget build(BuildContext context) {
    int count(LeadStatus status) =>
        leads.where((lead) => lead.status == status).length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final width = wide
            ? (constraints.maxWidth - 36) / 4
            : (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: MetricCard(
                label: 'Visible leads',
                value: leads.length,
                icon: Icons.groups_outlined,
                color: AppTheme.primary,
              ),
            ),
            SizedBox(
              width: width,
              child: MetricCard(
                label: 'New',
                value: count(LeadStatus.newLead),
                icon: Icons.fiber_new_outlined,
                color: const Color(0xFF4F46E5),
              ),
            ),
            SizedBox(
              width: width,
              child: MetricCard(
                label: 'Qualified',
                value: count(LeadStatus.qualified),
                icon: Icons.workspace_premium_outlined,
                color: const Color(0xFFB66300),
              ),
            ),
            SizedBox(
              width: width,
              child: MetricCard(
                label: 'Won',
                value: count(LeadStatus.won),
                icon: Icons.emoji_events_outlined,
                color: const Color(0xFF23824A),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.isDesktop,
    required this.searchController,
    required this.state,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onClear,
  });

  final bool isDesktop;
  final TextEditingController searchController;
  final LeadsState state;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<LeadStatus?> onStatusChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final search = TextField(
      controller: searchController,
      onChanged: onSearchChanged,
      decoration: InputDecoration(
        hintText: 'Search by name or company',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: state.search.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  searchController.clear();
                  onSearchChanged('');
                },
                icon: const Icon(Icons.close),
              )
            : null,
      ),
    );
    final filter = DropdownButtonFormField<String>(
      key: ValueKey(state.status),
      initialValue: state.status?.apiValue ?? 'All',
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Status',
        prefixIcon: Icon(Icons.filter_list),
      ),
      items: [
        const DropdownMenuItem(value: 'All', child: Text('All statuses')),
        ...LeadStatus.values.map(
          (status) => DropdownMenuItem(
            value: status.apiValue,
            child: Text(status.displayName),
          ),
        ),
      ],
      onChanged: (value) => onStatusChanged(
        value == null || value == 'All'
            ? null
            : LeadStatusValues.fromApi(value),
      ),
    );

    if (isDesktop) {
      return Row(
        children: [
          Expanded(flex: 3, child: search),
          const SizedBox(width: 12),
          SizedBox(width: 230, child: filter),
          if (state.hasFilters) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Clear'),
            ),
          ],
        ],
      );
    }

    return Column(
      children: [
        search,
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: filter),
            if (state.hasFilters) ...[
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Clear filters',
                onPressed: onClear,
                icon: const Icon(Icons.filter_alt_off_outlined),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
