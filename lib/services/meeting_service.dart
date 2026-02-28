import '../models/meeting.dart';
import 'api_service.dart';

class MeetingService {
  final _api = ApiService();

  Future<Meeting> createMeeting({String? title}) async {
    final data = await _api.post('/meetings', body: {
      if (title != null) 'title': title,
    });
    return Meeting.fromJson(data['meeting']);
  }

  Future<List<Meeting>> getMeetings() async {
    final data = await _api.get('/meetings');
    final list = data['meetings'] as List;
    return list.map((e) => Meeting.fromJson(e)).toList();
  }

  Future<Meeting> getMeeting(String code) async {
    final data = await _api.get('/meetings/$code');
    return Meeting.fromJson(data['meeting']);
  }

  Future<Meeting> endMeeting(String code) async {
    final data = await _api.patch('/meetings/$code', body: {
      'status': 'ENDED',
    });
    return Meeting.fromJson(data['meeting']);
  }
}
