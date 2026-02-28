import '../models/user.dart';
import 'api_service.dart';

class UserService {
  final _api = ApiService();

  Future<List<User>> searchUsers(String query) async {
    final data = await _api.get('/users/search?q=${Uri.encodeComponent(query)}');
    final list = data['users'] as List;
    return list.map((e) => User.fromJson(e)).toList();
  }
}
