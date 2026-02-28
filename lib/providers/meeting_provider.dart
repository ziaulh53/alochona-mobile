import 'package:flutter/foundation.dart';
import '../models/meeting.dart';
import '../services/meeting_service.dart';
import '../services/api_service.dart';

class MeetingProvider extends ChangeNotifier {
  final _meetingService = MeetingService();

  List<Meeting> _meetings = [];
  bool _isLoading = false;
  String? _error;

  List<Meeting> get meetings => _meetings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMeetings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _meetings = await _meetingService.getMeetings();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load meetings';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Meeting?> createMeeting({String? title}) async {
    try {
      final meeting = await _meetingService.createMeeting(title: title);
      _meetings.insert(0, meeting);
      notifyListeners();
      return meeting;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Failed to create meeting';
      notifyListeners();
      return null;
    }
  }

  Future<Meeting?> getMeeting(String code) async {
    try {
      return await _meetingService.getMeeting(code);
    } catch (_) {
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
