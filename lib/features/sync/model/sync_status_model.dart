class SyncStatusModel {
  final int pendingRecords;
  final int syncingRecords;
  final int syncedRecords;
  final int failedRecords;
  final int totalChunks;
  final int syncedChunks;

  SyncStatusModel({
    required this.pendingRecords,
    required this.syncingRecords,
    required this.syncedRecords,
    required this.failedRecords,
    required this.totalChunks,
    required this.syncedChunks,
  });

  factory SyncStatusModel.empty() {
    return SyncStatusModel(
      pendingRecords: 0,
      syncingRecords: 0,
      syncedRecords: 0,
      failedRecords: 0,
      totalChunks: 0,
      syncedChunks: 0,
    );
  }

  SyncStatusModel copyWith({
    int? pendingRecords,
    int? syncingRecords,
    int? syncedRecords,
    int? failedRecords,
    int? totalChunks,
    int? syncedChunks,
  }) {
    return SyncStatusModel(
      pendingRecords: pendingRecords ?? this.pendingRecords,
      syncingRecords: syncingRecords ?? this.syncingRecords,
      syncedRecords: syncedRecords ?? this.syncedRecords,
      failedRecords: failedRecords ?? this.failedRecords,
      totalChunks: totalChunks ?? this.totalChunks,
      syncedChunks: syncedChunks ?? this.syncedChunks,
    );
  }
}
