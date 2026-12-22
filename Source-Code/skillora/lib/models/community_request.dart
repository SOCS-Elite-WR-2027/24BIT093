/// Workflow statuses for community requests.
enum RequestStatus {
  open,
  inProgress,
  completed;

  String get label {
    switch (this) {
      case RequestStatus.open:
        return 'Open';
      case RequestStatus.inProgress:
        return 'In Progress';
      case RequestStatus.completed:
        return 'Completed';
    }
  }

  static RequestStatus fromStorage(String? value) {
    switch (value) {
      case 'inProgress':
        return RequestStatus.inProgress;
      case 'completed':
        return RequestStatus.completed;
      case 'open':
      default:
        return RequestStatus.open;
    }
  }
}

/// Represents a neighbourhood need or help request posted by a resident.
class CommunityRequest {
  final String id;
  final String title;
  final String category;
  final String requestedBy;
  final String neighbourhood;
  final String description;
  final RequestStatus status;
  final String notes;
  final DateTime createdAt;

  const CommunityRequest({
    required this.id,
    required this.title,
    required this.category,
    required this.requestedBy,
    required this.neighbourhood,
    required this.description,
    this.status = RequestStatus.open,
    this.notes = '',
    required this.createdAt,
  });

  CommunityRequest copyWith({
    String? id,
    String? title,
    String? category,
    String? requestedBy,
    String? neighbourhood,
    String? description,
    RequestStatus? status,
    String? notes,
    DateTime? createdAt,
  }) {
    return CommunityRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      requestedBy: requestedBy ?? this.requestedBy,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      description: description ?? this.description,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'requestedBy': requestedBy,
      'neighbourhood': neighbourhood,
      'description': description,
      'status': status.name,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CommunityRequest.fromJson(Map<String, dynamic> json) {
    return CommunityRequest(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      requestedBy: json['requestedBy'] as String? ?? '',
      neighbourhood: json['neighbourhood'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: RequestStatus.fromStorage(json['status'] as String?),
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
