import 'package:uuid/uuid.dart';

class AudioChunkModel {
  final String id;
  final String recordId;
  final String folderName;
  final int chunkIndex;
  final DateTime startTime;
  final DateTime endTime;
  final String filePath;
  final String syncStatus;
  final int duration;
  final int fileSize;

  AudioChunkModel({
    required this.id,
    required this.recordId,
    required this.folderName,
    required this.chunkIndex,
    required this.startTime,
    required this.endTime,
    required this.filePath,
    required this.syncStatus,
    required this.duration,
    required this.fileSize,
  });

  factory AudioChunkModel.fromJson(Map<String, dynamic> json) {
    return AudioChunkModel(
      id: json['id'] ?? const Uuid().v4(),
      recordId: json['recordId'] ?? '',
      folderName: json['folderName'] ?? '',
      chunkIndex: json['chunkIndex'] ?? 0,
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'])
          : DateTime.now(),
      filePath: json['filePath'] ?? '',
      syncStatus: json['syncStatus'] ?? 'pending',
      duration: json['duration'] ?? 30,
      fileSize: json['fileSize'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recordId': recordId,
      'folderName': folderName,
      'chunkIndex': chunkIndex,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'filePath': filePath,
      'syncStatus': syncStatus,
      'duration': duration,
      'fileSize': fileSize,
    };
  }

  AudioChunkModel copyWith({
    String? id,
    String? recordId,
    String? folderName,
    int? chunkIndex,
    DateTime? startTime,
    DateTime? endTime,
    String? filePath,
    String? syncStatus,
    int? duration,
    int? fileSize,
  }) {
    return AudioChunkModel(
      id: id ?? this.id,
      recordId: recordId ?? this.recordId,
      folderName: folderName ?? this.folderName,
      chunkIndex: chunkIndex ?? this.chunkIndex,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      filePath: filePath ?? this.filePath,
      syncStatus: syncStatus ?? this.syncStatus,
      duration: duration ?? this.duration,
      fileSize: fileSize ?? this.fileSize,
    );
  }
}
