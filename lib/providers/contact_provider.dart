import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../models/user.dart';
import '../services/contact_service.dart';
import '../services/user_service.dart';
import '../services/api_service.dart';

class ContactProvider extends ChangeNotifier {
  final _contactService = ContactService();
  final _userService = UserService();

  List<Contact> _contacts = [];
  List<Contact> _requests = [];
  List<User> _searchResults = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;

  List<Contact> get contacts => _contacts;
  List<Contact> get requests => _requests;
  List<User> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;

  Future<void> loadContacts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _contacts = await _contactService.getContacts();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load contacts';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadRequests() async {
    try {
      _requests = await _contactService.getRequests();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load requests: $e');
    }
  }

  Future<void> searchUsers(String query) async {
    if (query.length < 2) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _userService.searchUsers(query);
    } catch (e) {
      _searchResults = [];
    }

    _isSearching = false;
    notifyListeners();
  }

  Future<bool> sendRequest(String addresseeId) async {
    try {
      await _contactService.sendRequest(addresseeId);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> acceptRequest(String contactId) async {
    try {
      await _contactService.acceptRequest(contactId);
      _requests.removeWhere((r) => r.id == contactId);
      await loadContacts();
    } catch (e) {
      debugPrint('Failed to accept: $e');
    }
  }

  Future<void> blockContact(String contactId) async {
    try {
      await _contactService.blockContact(contactId);
      _requests.removeWhere((r) => r.id == contactId);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to block: $e');
    }
  }

  Future<void> removeContact(String contactId) async {
    try {
      await _contactService.removeContact(contactId);
      _contacts.removeWhere((c) => c.id == contactId);
      _requests.removeWhere((r) => r.id == contactId);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to remove: $e');
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
