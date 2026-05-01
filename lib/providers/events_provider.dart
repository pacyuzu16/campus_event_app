import 'package:flutter/material.dart';
import '../models/event.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import 'auth_provider.dart';

class EventsProvider extends ChangeNotifier {
  List<Event> _events = [];
  List<Event> _savedEvents = [];
  List<UserModel> _users = [];

  bool _isLoading = false;
  bool _isUsersLoading = false;
  String? _error;

  String _selectedCategory = 'All';
  String _searchQuery = '';
  String? _currentUserId;

  // ── Getters ───────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  bool get isUsersLoading => _isUsersLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<Event> get allEvents => _events;
  List<Event> get savedEvents => _savedEvents;
  List<UserModel> get users => _users;

  List<Event> get approvedEvents =>
      _events.where((e) => e.status == 'approved').toList();

  List<Event> get pendingEvents =>
      _events.where((e) => e.status == 'pending').toList();

  List<Event> get featuredEvents => approvedEvents.take(5).toList();

  List<Event> get filteredEvents {
    var list = approvedEvents;
    if (_selectedCategory != 'All') {
      list = list.where((e) => e.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where((e) =>
              e.title.toLowerCase().contains(q) ||
              e.description.toLowerCase().contains(q) ||
              e.venue.toLowerCase().contains(q) ||
              e.organizerName.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  List<Event> get myOrganizerEvents =>
      _events.where((e) => e.organizerId == _currentUserId).toList();

  // ── Called by ProxyProvider when auth changes ─────────────────
  void updateAuth(AuthProvider auth) {
    _currentUserId = auth.currentUser?.id;
  }

  // ── Load events from API ──────────────────────────────────────
  Future<void> loadEvents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _events = await ApiService.getEvents();
      // Mark locally saved events
      final savedIds = await DatabaseService.getSavedEventIds();
      for (final event in _events) {
        event.isSaved = savedIds.contains(event.id);
      }
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshEvents() => loadEvents();

  // ── Load saved events from SQLite ─────────────────────────────
  Future<void> loadSavedEvents() async {
    _savedEvents = await DatabaseService.getSavedEvents();
    // Sync RSVP state from live events list
    for (final saved in _savedEvents) {
      final live = _events.where((e) => e.id == saved.id).firstOrNull;
      if (live != null) saved.isRsvped = live.isRsvped;
    }
    notifyListeners();
  }

  // ── Filters ───────────────────────────────────────────────────
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ── RSVP toggle ───────────────────────────────────────────────
  Future<void> toggleRsvp(Event event) async {
    final newVal = !event.isRsvped;
    event.isRsvped = newVal;
    event.rsvpCount += newVal ? 1 : -1;
    notifyListeners();
    try {
      await ApiService.rsvpEvent(event.id, newVal);
      if (event.isSaved) await DatabaseService.updateRsvp(event.id, newVal);
    } catch (_) {
      // Revert on failure
      event.isRsvped = !newVal;
      event.rsvpCount += newVal ? -1 : 1;
      notifyListeners();
    }
  }

  // ── Save / unsave ─────────────────────────────────────────────
  Future<void> toggleSave(Event event) async {
    final newVal = !event.isSaved;
    event.isSaved = newVal;
    notifyListeners();
    if (newVal) {
      await DatabaseService.saveEvent(event);
    } else {
      await DatabaseService.removeEvent(event.id);
    }
    await loadSavedEvents();
  }

  // ── Organizer actions ─────────────────────────────────────────
  Future<void> createEvent(Map<String, dynamic> data) async {
    final event = await ApiService.createEvent(data);
    _events.add(event);
    notifyListeners();
  }

  Future<void> updateEvent(String id, Map<String, dynamic> data) async {
    final updated = await ApiService.updateEvent(id, data);
    final idx = _events.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _events[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteEvent(String id) async {
    await ApiService.deleteEvent(id);
    _events.removeWhere((e) => e.id == id);
    await DatabaseService.removeEvent(id);
    notifyListeners();
  }

  // ── Admin actions ─────────────────────────────────────────────
  Future<void> approveEvent(String id) async {
    await ApiService.approveEvent(id);
    final idx = _events.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _events[idx] = _events[idx].copyWith(status: 'approved');
      notifyListeners();
    }
  }

  Future<void> rejectEvent(String id) async {
    await ApiService.rejectEvent(id);
    final idx = _events.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _events[idx] = _events[idx].copyWith(status: 'rejected');
      notifyListeners();
    }
  }

  Future<void> loadUsers() async {
    _isUsersLoading = true;
    notifyListeners();
    try {
      _users = await ApiService.getUsers();
    } finally {
      _isUsersLoading = false;
      notifyListeners();
    }
  }

  Future<void> suspendUser(String id) async {
    await ApiService.suspendUser(id);
    final user = _users.firstWhere((u) => u.id == id);
    user.status = UserStatus.suspended;
    notifyListeners();
  }

  Future<void> reinstateUser(String id) async {
    await ApiService.reinstateUser(id);
    final user = _users.firstWhere((u) => u.id == id);
    user.status = UserStatus.active;
    notifyListeners();
  }

  Future<void> removeUser(String id) async {
    await ApiService.removeUser(id);
    _users.removeWhere((u) => u.id == id);
    notifyListeners();
  }

  // ── Analytics ─────────────────────────────────────────────────
  Map<String, int> get categoryStats => {
        'Academic': approvedEvents.where((e) => e.category == 'Academic').length,
        'Sports':   approvedEvents.where((e) => e.category == 'Sports').length,
        'Social':   approvedEvents.where((e) => e.category == 'Social').length,
        'Tech':     approvedEvents.where((e) => e.category == 'Tech').length,
      };

  int get totalRsvps => _events.fold(0, (sum, e) => sum + e.rsvpCount);

  int get totalActiveUsers =>
      _users.where((u) => u.status == UserStatus.active).length;

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
