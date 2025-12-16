import 'package:uuid/uuid.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/connectivity_helper.dart';
import '../../../../core/utils/logger.dart';
import '../../../../network/api_client.dart';
import '../../model/tour_session_model.dart';

class TourRepository {
  Future<TourSessionModel?> startTour({String? name}) async {
    try {
      // First, check if there's already an active tour locally
      final activeTour = await _getTourFromStorage();
      if (activeTour != null && activeTour.status == 'active') {
        AppLogger.info('Active tour already exists: ${activeTour.sessionId}');
        return activeTour;
      }

      final sessionId = const Uuid().v4();
      final tourName = name ?? 'Untitled Tour';

      AppLogger.info('Starting tour: $sessionId');

      // Create tour locally first (offline-first approach)
      final localTour = TourSessionModel(
        id: const Uuid().v4(),
        sessionId: sessionId,
        name: tourName,
        startTime: DateTime.now(),
        status: 'active',
        totalRecords: 0,
      );
      await _saveTourToStorage(localTour);

      // Try to sync with server if online
      final isOnline = await ConnectivityHelper.hasConnection();
      if (isOnline) {
        try {
          var response = await ApiClient.post(
            ApiConstants.tourStart,
            data: {'sessionId': sessionId, 'name': tourName},
          );

          if (response.statusCode == 201 && response.data['success'] == true) {
            final data = response.data['data'];
            final serverTour = TourSessionModel(
              id: localTour.id,
              sessionId: data['sessionId'],
              name: data['name'] ?? tourName,
              startTime: DateTime.parse(data['startTime']),
              status: data['status'] ?? 'active',
              totalRecords: 0,
            );
            await _saveTourToStorage(serverTour);
            await _removePendingAction(sessionId, 'start');
            AppLogger.info('Tour synced with server: ${serverTour.sessionId}');
            return serverTour;
          }
        } on DioException catch (e) {
          if (e.response?.statusCode == 400) {
            final responseData = e.response?.data;
            if (responseData != null &&
                responseData['message']?.toString().contains(
                      'already have an active tour',
                    ) ==
                    true) {
              AppLogger.info('Active tour exists on server, using local');
            }
          }
        }
      } else {
        // Queue for later sync
        await _queuePendingAction(sessionId, 'start', {'name': tourName});
        AppLogger.info('Tour created offline, queued for sync: $sessionId');
      }

      return localTour;
    } catch (e) {
      AppLogger.error('Error starting tour', e);
      return null;
    }
  }

  Future<bool> endTour(String sessionId) async {
    try {
      AppLogger.info('Ending tour: $sessionId');

      // Update local tour first (offline-first)
      final tour = await _getTourFromStorage();
      if (tour != null && tour.sessionId == sessionId) {
        final updatedTour = tour.copyWith(
          endTime: DateTime.now(),
          status: 'ended',
        );
        await _saveTourToStorage(updatedTour);
      }

      // Try to sync with server if online
      final isOnline = await ConnectivityHelper.hasConnection();
      if (isOnline) {
        try {
          var response = await ApiClient.post(
            ApiConstants.tourEnd,
            data: {'sessionId': sessionId},
          );

          if (response.statusCode == 200 && response.data['success'] == true) {
            await _removePendingAction(sessionId, 'end');
            AppLogger.info('Tour ended and synced: $sessionId');
            return true;
          }
        } catch (e) {
          AppLogger.warn('Failed to sync tour end, queued for later');
          await _queuePendingAction(sessionId, 'end', {});
        }
      } else {
        // Queue for later sync
        await _queuePendingAction(sessionId, 'end', {});
        AppLogger.info('Tour ended offline, queued for sync: $sessionId');
      }

      return true; // Local operation succeeded
    } catch (e) {
      AppLogger.error('Error ending tour', e);
      return false;
    }
  }

  Future<TourSessionModel?> getActiveTour() async {
    // First check local storage
    final localTour = await _getTourFromStorage();

    // If online, try to get from server and sync
    final isOnline = await ConnectivityHelper.hasConnection();
    if (isOnline) {
      try {
        var response = await ApiClient.get(ApiConstants.tourActive);

        if (response.statusCode == 200 && response.data['success'] == true) {
          final data = response.data['data']['tour'];
          if (data == null) {
            // Server says no active tour
            // If we have a local active tour, it might need syncing
            if (localTour != null && localTour.status == 'active') {
              // Check if there's a pending start action
              final hasPendingStart = await _hasPendingAction(
                localTour.sessionId,
                'start',
              );
              if (hasPendingStart) {
                return localTour; // Return local tour, will be synced later
              }
            }
            return null;
          }

          final serverTour = TourSessionModel(
            id: localTour?.id ?? const Uuid().v4(),
            sessionId: data['sessionId'],
            name: data['name'] ?? 'Untitled Tour',
            startTime: DateTime.parse(data['startTime']),
            status: data['status'] ?? 'active',
            totalRecords: data['totalChunks'] ?? 0,
          );

          await _saveTourToStorage(serverTour);
          return serverTour;
        }
      } catch (e) {
        AppLogger.error('Error getting active tour from server', e);
      }
    }

    // Return local tour if exists and is active
    if (localTour != null && localTour.status == 'active') {
      return localTour;
    }
    return null;
  }

  Future<void> _saveTourToStorage(TourSessionModel tour) async {
    await StorageService.save(
      AppConstants.activeTourBox,
      'current',
      tour.toJson(),
    );
    // Also save to all tours storage
    await _saveTourToAllTours(tour);
  }

  Future<TourSessionModel?> _getTourFromStorage() async {
    try {
      final data = StorageService.get(AppConstants.activeTourBox, 'current');
      if (data == null) return null;
      return TourSessionModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      AppLogger.error('Error getting tour from storage', e);
      return null;
    }
  }

  Future<void> clearActiveTour() async {
    await StorageService.delete(AppConstants.activeTourBox, 'current');
  }

  // Get all tours from storage
  Future<List<TourSessionModel>> getAllTours() async {
    try {
      final allData = StorageService.getAll(AppConstants.tourSessionsBox);
      final tours = <TourSessionModel>[];

      for (var data in allData) {
        if (data is Map) {
          try {
            final tour = TourSessionModel.fromJson(
              Map<String, dynamic>.from(data),
            );
            tours.add(tour);
          } catch (e) {
            AppLogger.error('Error parsing tour', e);
          }
        }
      }

      // Also check active tour
      final activeTour = await _getTourFromStorage();
      if (activeTour != null) {
        // Check if not already in list
        final exists = tours.any((t) => t.sessionId == activeTour.sessionId);
        if (!exists) {
          tours.add(activeTour);
        }
      }

      // Sort by start time, newest first
      tours.sort((a, b) => b.startTime.compareTo(a.startTime));

      return tours;
    } catch (e) {
      AppLogger.error('Error getting all tours', e);
      return [];
    }
  }

  // Get tour by session ID
  Future<TourSessionModel?> getTourBySessionId(String sessionId) async {
    try {
      // First check active tour
      final activeTour = await _getTourFromStorage();
      if (activeTour != null && activeTour.sessionId == sessionId) {
        return activeTour;
      }

      // Then check all tours
      final data = StorageService.get(AppConstants.tourSessionsBox, sessionId);
      if (data == null) return null;
      return TourSessionModel.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      AppLogger.error('Error getting tour by sessionId', e);
      return null;
    }
  }

  // Save tour to all tours storage
  Future<void> _saveTourToAllTours(TourSessionModel tour) async {
    await StorageService.save(
      AppConstants.tourSessionsBox,
      tour.sessionId,
      tour.toJson(),
    );
  }

  // Pending actions queue management
  Future<void> _queuePendingAction(
    String sessionId,
    String action,
    Map<String, dynamic> data,
  ) async {
    final pendingActions = await _getPendingActions();
    final key = '${sessionId}_$action';
    pendingActions[key] = {
      'sessionId': sessionId,
      'action': action,
      'data': data,
      'createdAt': DateTime.now().toIso8601String(),
    };
    await StorageService.save(
      AppConstants.pendingTourActionsBox,
      'actions',
      pendingActions,
    );
  }

  Future<void> _removePendingAction(String sessionId, String action) async {
    final pendingActions = await _getPendingActions();
    final key = '${sessionId}_$action';
    pendingActions.remove(key);
    await StorageService.save(
      AppConstants.pendingTourActionsBox,
      'actions',
      pendingActions,
    );
  }

  Future<bool> _hasPendingAction(String sessionId, String action) async {
    final pendingActions = await _getPendingActions();
    final key = '${sessionId}_$action';
    return pendingActions.containsKey(key);
  }

  Future<Map<String, dynamic>> _getPendingActions() async {
    try {
      final data = StorageService.get(
        AppConstants.pendingTourActionsBox,
        'actions',
      );
      if (data == null) return {};
      return Map<String, dynamic>.from(data);
    } catch (e) {
      return {};
    }
  }

  // Sync all pending tour actions with the server
  Future<void> syncPendingTourActions() async {
    final isOnline = await ConnectivityHelper.hasConnection();
    if (!isOnline) {
      AppLogger.info('Cannot sync pending tour actions - offline');
      return;
    }

    final pendingActions = await _getPendingActions();
    if (pendingActions.isEmpty) {
      AppLogger.info('No pending tour actions to sync');
      return;
    }

    AppLogger.info('Syncing ${pendingActions.length} pending tour actions');

    // Sort by createdAt to process in order
    final sortedEntries = pendingActions.entries.toList()
      ..sort((a, b) {
        final aValue = Map<String, dynamic>.from(a.value as Map);
        final bValue = Map<String, dynamic>.from(b.value as Map);
        final aTime =
            DateTime.tryParse(aValue['createdAt']?.toString() ?? '') ??
            DateTime.now();
        final bTime =
            DateTime.tryParse(bValue['createdAt']?.toString() ?? '') ??
            DateTime.now();
        return aTime.compareTo(bTime);
      });

    for (var entry in sortedEntries) {
      final action = Map<String, dynamic>.from(entry.value as Map);
      final sessionId = action['sessionId']?.toString() ?? '';
      final actionType = action['action']?.toString() ?? '';
      final rawData = action['data'];
      final data = rawData != null
          ? Map<String, dynamic>.from(rawData as Map)
          : <String, dynamic>{};

      try {
        if (actionType == 'start') {
          final response = await ApiClient.post(
            ApiConstants.tourStart,
            data: {
              'sessionId': sessionId,
              'name': data['name'] ?? 'Untitled Tour',
            },
          );
          if (response.statusCode == 201 || response.statusCode == 200) {
            await _removePendingAction(sessionId, actionType);
            AppLogger.info('Synced pending tour start: $sessionId');
          }
        } else if (actionType == 'end') {
          final response = await ApiClient.post(
            ApiConstants.tourEnd,
            data: {'sessionId': sessionId},
          );
          if (response.statusCode == 200) {
            await _removePendingAction(sessionId, actionType);
            AppLogger.info('Synced pending tour end: $sessionId');
          }
        }
      } on DioException catch (e) {
        // If server says tour already exists for start action, consider it synced
        if (actionType == 'start' && e.response?.statusCode == 400) {
          await _removePendingAction(sessionId, actionType);
          AppLogger.info('Tour already exists on server: $sessionId');
        } else {
          AppLogger.error(
            'Failed to sync pending action: $actionType for $sessionId',
            e,
          );
        }
      } catch (e) {
        AppLogger.error('Error syncing pending action', e);
      }
    }
  }

  // Check if there are pending actions
  Future<bool> hasPendingActions() async {
    final actions = await _getPendingActions();
    return actions.isNotEmpty;
  }
}
