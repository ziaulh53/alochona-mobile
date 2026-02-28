import '../models/call.dart';
import 'api_service.dart';

class CallService {
  final _api = ApiService();

  Future<List<Call>> getCalls() async {
    final data = await _api.get('/calls');
    final list = data['calls'] as List;
    return list.map((e) => Call.fromJson(e)).toList();
  }

  Future<Call> getCall(String id) async {
    final data = await _api.get('/calls/$id');
    return Call.fromJson(data['call']);
  }
}
