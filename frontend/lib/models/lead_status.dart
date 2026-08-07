enum LeadStatus { newLead, contacted, qualified, won, lost }

extension LeadStatusValues on LeadStatus {
  String get apiValue => switch (this) {
    LeadStatus.newLead => 'New',
    LeadStatus.contacted => 'Contacted',
    LeadStatus.qualified => 'Qualified',
    LeadStatus.won => 'Won',
    LeadStatus.lost => 'Lost',
  };

  String get displayName => apiValue;

  static LeadStatus fromApi(String value) {
    return LeadStatus.values.firstWhere(
      (status) => status.apiValue.toLowerCase() == value.toLowerCase(),
      orElse: () => throw FormatException('Unknown lead status: $value'),
    );
  }
}
