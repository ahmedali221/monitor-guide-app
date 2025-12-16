import 'package:uuid/uuid.dart';
import 'audio_chunk_model.dart';

class RecordModel {
  final String id;
  final String name;
  final String folderName;
  final String sessionId;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;
  final List<AudioChunkModel> chunks;

  RecordModel({
    required this.id,
    required this.name,
    required this.folderName,
    required this.sessionId,
    required this.startTime,
    this.endTime,
    required this.status,
    required this.chunks,
  });

  factory RecordModel.fromJson(Map<String, dynamic> json) {
    final chunksList = json['chunks'] as List<dynamic>? ?? [];
    return RecordModel(
      id: json['id'] ?? const Uuid().v4(),
      name: json['name'] ?? '',
      folderName: json['folderName'] ?? '',
      sessionId: json['sessionId'] ?? '',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      status: json['status'] ?? 'recording',
      chunks: chunksList
          .map((c) => AudioChunkModel.fromJson(Map<String, dynamic>.from(c)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'folderName': folderName,
      'sessionId': sessionId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'status': status,
      'chunks': chunks.map((c) => c.toJson()).toList(),
    };
  }

  RecordModel copyWith({
    String? id,
    String? name,
    String? folderName,
    String? sessionId,
    DateTime? startTime,
    DateTime? endTime,
    String? status,
    List<AudioChunkModel>? chunks,
  }) {
    return RecordModel(
      id: id ?? this.id,
      name: name ?? this.name,
      folderName: folderName ?? this.folderName,
      sessionId: sessionId ?? this.sessionId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      chunks: chunks ?? this.chunks,
    );
  }
}
