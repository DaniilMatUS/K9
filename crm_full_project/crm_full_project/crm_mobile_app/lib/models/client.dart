class Client {
  final String id;
  final String fullName;
  final String? phone;
  final String? email;
  final String source;
  final String status;
  final String responsibleManagerId;
  final String? responsibleManagerName;
  final String? comments;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastStatusChangeAt;
  final bool isArchived;

  const Client({
    required this.id,
    required this.fullName,
    this.phone,
    this.email,
    required this.source,
    required this.status,
    required this.responsibleManagerId,
    this.responsibleManagerName,
    this.comments,
    required this.createdAt,
    required this.updatedAt,
    required this.lastStatusChangeAt,
    required this.isArchived,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'].toString(),
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      phone: json['phone'],
      email: json['email'],
      source: json['source'] ?? 'other',
      status: json['status'] ?? 'lead',
      responsibleManagerId: (json['responsible_manager_id'] ?? json['responsibleManagerId'] ?? '').toString(),
      responsibleManagerName: json['responsible_manager_name'],
      comments: json['comments'],
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt']),
      updatedAt: DateTime.parse(json['updated_at'] ?? json['updatedAt']),
      lastStatusChangeAt: DateTime.parse(json['last_status_change_at'] ?? json['lastStatusChangeAt']),
      isArchived: json['is_archived'] ?? false,
    );
  }
}

class ClientPayload {
  final String fullName;
  final String? phone;
  final String? email;
  final String source;
  final String status;
  final String? responsibleManagerId;
  final String? comments;
  final DateTime? createdAt;

  const ClientPayload({
    required this.fullName,
    this.phone,
    this.email,
    required this.source,
    required this.status,
    this.responsibleManagerId,
    this.comments,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phone': phone?.isEmpty == true ? null : phone,
      'email': email?.isEmpty == true ? null : email,
      'source': source,
      'status': status,
      'responsibleManagerId': responsibleManagerId,
      'comments': comments,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

class StatusHistoryItem {
  final String id;
  final String? oldStatus;
  final String newStatus;
  final String changedByName;
  final DateTime changedAt;

  const StatusHistoryItem({
    required this.id,
    this.oldStatus,
    required this.newStatus,
    required this.changedByName,
    required this.changedAt,
  });

  factory StatusHistoryItem.fromJson(Map<String, dynamic> json) {
    return StatusHistoryItem(
      id: json['id'].toString(),
      oldStatus: json['old_status'],
      newStatus: json['new_status'],
      changedByName: json['changed_by_name'] ?? '',
      changedAt: DateTime.parse(json['changed_at']),
    );
  }
}
