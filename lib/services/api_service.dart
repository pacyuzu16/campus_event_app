import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event.dart';
import '../models/user_model.dart';

/// ApiService — wraps all REST calls.
/// _useMockData = true uses local sample data (no backend needed).
/// Set _useMockData = false and update _baseUrl when your real API is ready.
class ApiService {
  static const String _baseUrl = 'https://api.campusevent.ur.ac.rw/v1';
  static const bool _useMockData = true;

  // ──────────────────────────────────────────────────────────────
  // MOCK DATA
  // ──────────────────────────────────────────────────────────────
  static final List<Map<String, dynamic>> _mockEvents = [
    {
      'id': '1',
      'title': 'Annual Tech Symposium 2026',
      'description':
          'Join us for a full day of inspiring tech talks, hands-on workshops, and networking with industry professionals. Topics span AI, cloud computing, cybersecurity, and mobile development. All students are welcome — no prior experience needed.',
      'venue': 'Main Auditorium, Science Block',
      'date': '2026-05-15T09:00:00.000Z',
      'organizer_id': '2',
      'organizer_name': 'CS Department',
      'category': 'Tech',
      'status': 'approved',
      'image_url':
          'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800&auto=format&fit=crop',
      'rsvp_count': 124,
    },
    {
      'id': '2',
      'title': 'Inter-Faculty Football Tournament',
      'description':
          'The biggest football tournament of the semester! All faculties are invited to compete. Prizes for the top 3 teams. Registration closes May 10th — form your squad now!',
      'venue': 'University Sports Ground',
      'date': '2026-05-20T14:00:00.000Z',
      'organizer_id': '2',
      'organizer_name': 'Sports Council',
      'category': 'Sports',
      'status': 'approved',
      'image_url':
          'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800&auto=format&fit=crop',
      'rsvp_count': 89,
    },
    {
      'id': '3',
      'title': 'Academic Writing & Research Workshop',
      'description':
          'A practical workshop covering literature review techniques, citation styles (APA 7th & MLA), and research paper structure. Ideal for Year 3 and Year 4 students preparing dissertations or capstone projects.',
      'venue': 'Library Conference Room B',
      'date': '2026-05-12T10:00:00.000Z',
      'organizer_id': '2',
      'organizer_name': 'Academic Affairs Office',
      'category': 'Academic',
      'status': 'approved',
      'image_url':
          'https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8?w=800&auto=format&fit=crop',
      'rsvp_count': 56,
    },
    {
      'id': '4',
      'title': 'End of Semester Social Night',
      'description':
          'Celebrate making it through another semester! Enjoy live music, food, games, and prizes. Dress code: Smart Casual. Free entry for all registered students — bring your student ID.',
      'venue': 'Student Center, Ground Floor',
      'date': '2026-05-30T18:00:00.000Z',
      'organizer_id': '2',
      'organizer_name': 'Student Guild',
      'category': 'Social',
      'status': 'approved',
      'image_url':
          'https://images.unsplash.com/photo-1528605248644-14dd04022da1?w=800&auto=format&fit=crop',
      'rsvp_count': 210,
    },
    {
      'id': '5',
      'title': 'AI & Machine Learning Bootcamp',
      'description':
          'A 3-day intensive bootcamp on machine learning fundamentals using Python and TensorFlow. Topics: supervised learning, neural networks, model evaluation, and deployment. No prior ML experience needed — just bring your laptop.',
      'venue': 'ICT Lab 3, Engineering Block',
      'date': '2026-05-18T08:30:00.000Z',
      'organizer_id': '2',
      'organizer_name': 'CS Department',
      'category': 'Tech',
      'status': 'approved',
      'image_url':
          'https://images.unsplash.com/photo-1677442135703-1787eea5ce01?w=800&auto=format&fit=crop',
      'rsvp_count': 73,
    },
    {
      'id': '6',
      'title': 'Campus Community Clean-Up Drive',
      'description':
          'Help keep our campus beautiful! Join fellow students for a 2-hour clean-up session around the campus grounds. Gloves, bags, and refreshments will be provided. Every hand counts.',
      'venue': 'Assemble at Main Gate',
      'date': '2026-05-10T07:00:00.000Z',
      'organizer_id': '2',
      'organizer_name': 'Environment Club',
      'category': 'Social',
      'status': 'pending',
      'image_url':
          'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800&auto=format&fit=crop',
      'rsvp_count': 0,
    },
    {
      'id': '7',
      'title': 'Mathematics Olympiad — Year 3',
      'description':
          'Test your skills in this annual mathematical competition. Topics include calculus, linear algebra, probability, and discrete mathematics. Top 3 winners receive scholarship assistance and certificates.',
      'venue': 'Examination Hall 1',
      'date': '2026-05-22T09:00:00.000Z',
      'organizer_id': '2',
      'organizer_name': 'Mathematics Department',
      'category': 'Academic',
      'status': 'approved',
      'image_url':
          'https://images.unsplash.com/photo-1635372722656-389f87a941b7?w=800&auto=format&fit=crop',
      'rsvp_count': 41,
    },
    {
      'id': '8',
      'title': 'Basketball 3×3 Street Championship',
      'description':
          '3-on-3 basketball tournament with fast-paced, 10-minute games. Open to all students. Sign up a team of 4 (3 starters + 1 substitute). Semi-finals and finals on the same day.',
      'venue': 'Outdoor Basketball Court',
      'date': '2026-05-25T13:00:00.000Z',
      'organizer_id': '2',
      'organizer_name': 'Sports Council',
      'category': 'Sports',
      'status': 'pending',
      'image_url':
          'https://images.unsplash.com/photo-1546519638-68e109498ffc?w=800&auto=format&fit=crop',
      'rsvp_count': 0,
    },
  ];

  static final List<Map<String, dynamic>> _mockUsers = [
    {
      'id': '1',
      'name': 'Cyuzuzo Jean',
      'email': 'student@ur.ac.rw',
      'role': 'student',
      'status': 'active',
    },
    {
      'id': '2',
      'name': 'Mugisha Robert',
      'email': 'organizer@ur.ac.rw',
      'role': 'organizer',
      'status': 'active',
    },
    {
      'id': '3',
      'name': 'Admin User',
      'email': 'admin@ur.ac.rw',
      'role': 'admin',
      'status': 'active',
    },
    {
      'id': '4',
      'name': 'Uwase Alice',
      'email': 'uwase@stud.ur.ac.rw',
      'role': 'student',
      'status': 'active',
    },
    {
      'id': '5',
      'name': 'Habimana Eric',
      'email': 'habimana@stud.ur.ac.rw',
      'role': 'student',
      'status': 'suspended',
    },
    {
      'id': '6',
      'name': 'Niyonzima Claire',
      'email': 'niyonzima@stud.ur.ac.rw',
      'role': 'organizer',
      'status': 'active',
    },
  ];

  static final Map<String, Map<String, String>> _credentials = {
    'student@ur.ac.rw':   {'password': 'student123', 'userId': '1'},
    'organizer@ur.ac.rw': {'password': 'organizer123', 'userId': '2'},
    'admin@ur.ac.rw':     {'password': 'admin123', 'userId': '3'},
  };

  static Future<void> _delay() =>
      Future.delayed(const Duration(milliseconds: 700));

  // ──────────────────────────────────────────────────────────────
  // AUTH
  // ──────────────────────────────────────────────────────────────
  static Future<UserModel> login(String email, String password) async {
    await _delay();
    if (_useMockData) {
      final cred = _credentials[email.toLowerCase().trim()];
      if (cred == null || cred['password'] != password) {
        throw Exception('Invalid email or password. Try the demo accounts below.');
      }
      final user = _mockUsers.firstWhere((u) => u['id'] == cred['userId']);
      return UserModel.fromJson(Map<String, dynamic>.from(user));
    }
    final res = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(res.body)['user']);
    }
    throw Exception('Login failed: ${res.body}');
  }

  static Future<UserModel> register(
    String name, String email, String password, UserRole role) async {
    await _delay();
    if (_useMockData) {
      final existing = _mockUsers.any(
          (u) => (u['email'] as String).toLowerCase() == email.toLowerCase());
      if (existing) throw Exception('An account with this email already exists.');
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final newUser = {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
        'status': 'active',
      };
      _mockUsers.add(newUser);
      _credentials[email.toLowerCase()] = {'password': password, 'userId': id};
      return UserModel.fromJson(Map<String, dynamic>.from(newUser));
    }
    final res = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'name': name, 'email': email, 'password': password, 'role': role.name}),
    );
    if (res.statusCode == 201) {
      return UserModel.fromJson(jsonDecode(res.body)['user']);
    }
    throw Exception('Registration failed: ${res.body}');
  }

  // ──────────────────────────────────────────────────────────────
  // EVENTS
  // ──────────────────────────────────────────────────────────────
  static Future<List<Event>> getEvents() async {
    await _delay();
    if (_useMockData) {
      return _mockEvents
          .map((e) => Event.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    final res = await http.get(Uri.parse('$_baseUrl/events'));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List)
          .map((e) => Event.fromJson(e))
          .toList();
    }
    throw Exception('Failed to load events');
  }

  static Future<void> rsvpEvent(String id, bool rsvp) async {
    await _delay();
    if (_useMockData) {
      final idx = _mockEvents.indexWhere((e) => e['id'] == id);
      if (idx != -1) {
        _mockEvents[idx]['rsvp_count'] =
            (_mockEvents[idx]['rsvp_count'] as int) + (rsvp ? 1 : -1);
      }
      return;
    }
    await http.post(Uri.parse('$_baseUrl/events/$id/${rsvp ? 'rsvp' : 'unrsvp'}'));
  }

  static Future<Event> createEvent(Map<String, dynamic> data) async {
    await _delay();
    if (_useMockData) {
      final newEvent = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'rsvp_count': 0,
        'status': 'pending',
        ...data,
      };
      _mockEvents.add(newEvent);
      return Event.fromJson(Map<String, dynamic>.from(newEvent));
    }
    final res = await http.post(
      Uri.parse('$_baseUrl/events'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (res.statusCode == 201) return Event.fromJson(jsonDecode(res.body));
    throw Exception('Failed to create event');
  }

  static Future<Event> updateEvent(String id, Map<String, dynamic> data) async {
    await _delay();
    if (_useMockData) {
      final idx = _mockEvents.indexWhere((e) => e['id'] == id);
      if (idx == -1) throw Exception('Event not found');
      _mockEvents[idx] = {..._mockEvents[idx], ...data};
      return Event.fromJson(Map<String, dynamic>.from(_mockEvents[idx]));
    }
    final res = await http.put(
      Uri.parse('$_baseUrl/events/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (res.statusCode == 200) return Event.fromJson(jsonDecode(res.body));
    throw Exception('Failed to update event');
  }

  static Future<void> deleteEvent(String id) async {
    await _delay();
    if (_useMockData) {
      _mockEvents.removeWhere((e) => e['id'] == id);
      return;
    }
    await http.delete(Uri.parse('$_baseUrl/events/$id'));
  }

  static Future<void> approveEvent(String id) async {
    await _delay();
    if (_useMockData) {
      final idx = _mockEvents.indexWhere((e) => e['id'] == id);
      if (idx != -1) _mockEvents[idx]['status'] = 'approved';
      return;
    }
    await http.patch(Uri.parse('$_baseUrl/events/$id/approve'));
  }

  static Future<void> rejectEvent(String id) async {
    await _delay();
    if (_useMockData) {
      final idx = _mockEvents.indexWhere((e) => e['id'] == id);
      if (idx != -1) _mockEvents[idx]['status'] = 'rejected';
      return;
    }
    await http.patch(Uri.parse('$_baseUrl/events/$id/reject'));
  }

  // ──────────────────────────────────────────────────────────────
  // USERS
  // ──────────────────────────────────────────────────────────────
  static Future<List<UserModel>> getUsers() async {
    await _delay();
    if (_useMockData) {
      return _mockUsers
          .map((u) => UserModel.fromJson(Map<String, dynamic>.from(u)))
          .toList();
    }
    final res = await http.get(Uri.parse('$_baseUrl/users'));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List)
          .map((u) => UserModel.fromJson(u))
          .toList();
    }
    throw Exception('Failed to load users');
  }

  static Future<void> suspendUser(String id) async {
    await _delay();
    if (_useMockData) {
      final idx = _mockUsers.indexWhere((u) => u['id'] == id);
      if (idx != -1) _mockUsers[idx]['status'] = 'suspended';
      return;
    }
    await http.patch(Uri.parse('$_baseUrl/users/$id/suspend'));
  }

  static Future<void> reinstateUser(String id) async {
    await _delay();
    if (_useMockData) {
      final idx = _mockUsers.indexWhere((u) => u['id'] == id);
      if (idx != -1) _mockUsers[idx]['status'] = 'active';
      return;
    }
    await http.patch(Uri.parse('$_baseUrl/users/$id/reinstate'));
  }

  static Future<void> removeUser(String id) async {
    await _delay();
    if (_useMockData) {
      _mockUsers.removeWhere((u) => u['id'] == id);
      return;
    }
    await http.delete(Uri.parse('$_baseUrl/users/$id'));
  }
}
