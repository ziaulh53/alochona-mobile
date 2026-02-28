import '../models/contact.dart';
import '../models/enums.dart';
import '../models/user.dart';
import 'api_service.dart';

class ContactService {
  final _api = ApiService();

  Future<List<Contact>> getContacts() async {
    final data = await _api.get('/contacts');
    final list = data['contacts'] as List;
    // Backend returns {id, user, createdAt} — we map to Contact
    return list.map((e) {
      final user = User.fromJson(e['user']);
      return Contact(
        id: e['id'] as String,
        requesterId: '',
        addresseeId: user.id,
        addressee: user,
        status: ContactStatus.accepted,
        createdAt: DateTime.parse(e['createdAt'] as String),
        updatedAt: DateTime.parse(e['createdAt'] as String),
      );
    }).toList();
  }

  Future<List<Contact>> getRequests() async {
    final data = await _api.get('/contacts/requests');
    final list = data['requests'] as List;
    return list.map((e) => Contact.fromJson(e)).toList();
  }

  Future<Contact> sendRequest(String addresseeId) async {
    final data = await _api.post('/contacts', body: {
      'addresseeId': addresseeId,
    });
    return Contact.fromJson(data['contact']);
  }

  Future<void> acceptRequest(String contactId) async {
    await _api.patch('/contacts/$contactId', body: {'action': 'accept'});
  }

  Future<void> blockContact(String contactId) async {
    await _api.patch('/contacts/$contactId', body: {'action': 'block'});
  }

  Future<void> removeContact(String contactId) async {
    await _api.delete('/contacts/$contactId');
  }
}
