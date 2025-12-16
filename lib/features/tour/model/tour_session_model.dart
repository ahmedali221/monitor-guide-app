import 'package:uuid/uuid.dart';

class TourSessionModel {
  final String id;
  final String sessionId;
  final String name;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;
  final int totalRecords;

  TourSessionModel({
    required this.id,
    required this.sessionId,
    required this.name,
    required this.startTime,
    this.endTime,
    required this.status,
    required this.totalRecords,
  });

  factory TourSessionModel.fromJson(Map<String, dynamic> json) {
    return TourSessionModel(
      id: json['id'] ?? const Uuid().v4(),
      sessionId: json['sessionId'] ?? '',
      name: json['name'] ?? 'Untitled Tour',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      status: json['status'] ?? 'active',
      totalRecords: json['totalRecords'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sessionId': sessionId,
      'name': name,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'status': status,
      'totalRecords': totalRecords,
    };
  }

  TourSessionModel copyWith({
    String? id,
    String? sessionId,
    String? name,
    DateTime? startTime,
    DateTime? endTime,
    String? status,
    int? totalRecords,
  }) {
    return TourSessionModel(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      totalRecords: totalRecords ?? this.totalRecords,
    );
  }
}
