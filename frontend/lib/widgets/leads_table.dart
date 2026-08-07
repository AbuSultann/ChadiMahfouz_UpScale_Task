import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/lead.dart';
import 'status_badge.dart';

class LeadsTable extends StatelessWidget {
  const LeadsTable({
    required this.leads,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<Lead> leads;
  final ValueChanged<Lead> onEdit;
  final ValueChanged<Lead> onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const _Header(),
          Expanded(
            child: ListView.separated(
              itemCount: leads.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final lead = leads[index];
                return _LeadRow(
                  lead: lead,
                  onEdit: () => onEdit(lead),
                  onDelete: () => onDelete(lead),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: const Color(0xFF667085),
      fontWeight: FontWeight.w700,
    );
    return Container(
      color: const Color(0xFFF8FAFD),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('LEAD', style: style)),
          Expanded(flex: 2, child: Text('COMPANY', style: style)),
          Expanded(flex: 2, child: Text('STATUS', style: style)),
          Expanded(flex: 2, child: Text('LAST CONTACT', style: style)),
          const SizedBox(width: 88),
        ],
      ),
    );
  }
}

class _LeadRow extends StatelessWidget {
  const _LeadRow({
    required this.lead,
    required this.onEdit,
    required this.onDelete,
  });

  final Lead lead;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat(
      'MMM d, yyyy',
    ).format(lead.lastContactDate.toLocal());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    lead.name[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (lead.email case final email?)
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: const Color(0xFF667085)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              lead.company,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(status: lead.status),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(date, style: const TextStyle(color: Color(0xFF475467))),
          ),
          SizedBox(
            width: 88,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Edit ${lead.name}',
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
                IconButton(
                  tooltip: 'Delete ${lead.name}',
                  visualDensity: VisualDensity.compact,
                  color: Theme.of(context).colorScheme.error,
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
