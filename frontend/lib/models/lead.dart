import 'lead_status.dart';

class Lead {
  const Lead({
    required this.id,
    required this.name,
    required this.company,
    required this.status,
    required this.lastContactDate,
    required this.createdAt,
    required this.updatedAt,
    this.email,
    this.phone,
  });

  final int id;
  final String name;
  final String company;
  final String? email;
  final String? phone;
  final LeadStatus status;
  final DateTime lastContactDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Lead.fromJson(Map<String, dynamic> json) {
    return Lead(
      id: json['id'] as int,
      name: json['name'] as String,
      company: json['company'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      status: LeadStatusValues.fromApi(json['status'] as String),
      lastContactDate: DateTime.parse(json['lastContactDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class LeadDraft {
  const LeadDraft({
    required this.name,
    required this.company,
    required this.status,
    required this.lastContactDate,
    this.email,
    this.phone,
  });

  final String name;
  final String company;
  final String? email;
  final String? phone;
  final LeadStatus status;
  final DateTime lastContactDate;

  Map<String, dynamic> toJson() => {
    'name': name,
    'company': company,
    'email': email,
    'phone': phone,
    'status': status.apiValue,
    'lastContactDate': _dateOnly(lastContactDate),
  };

  static String _dateOnly(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';
  }
}
