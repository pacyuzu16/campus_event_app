class Event {
  final String id;
  final String title;
  final String description;
  final String venue;
  final DateTime date;
  final String organizerId;
  final String organizerName;
  final String category;
  final String status; // pending | approved | rejected
  final String? imageUrl;
  int rsvpCount;
  bool isRsvped;
  bool isSaved;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.venue,
    required this.date,
    required this.organizerId,
    required this.organizerName,
    required this.category,
    required this.status,
    this.imageUrl,
    this.rsvpCount = 0,
    this.isRsvped = false,
    this.isSaved = false,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'].toString(),
      title: json['title'] as String,
      description: json['description'] as String,
      venue: json['venue'] as String,
      date: DateTime.parse(json['date'] as String),
      organizerId: json['organizer_id'].toString(),
      organizerName: json['organizer_name'] as String,
      category: json['category'] as String,
      status: json['status'] as String,
      imageUrl: json['image_url'] as String?,
      rsvpCount: (json['rsvp_count'] as int?) ?? 0,
      isRsvped: (json['is_rsvped'] as int?) == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'venue': venue,
        'date': date.toIso8601String(),
        'organizer_id': organizerId,
        'organizer_name': organizerName,
        'category': category,
        'status': status,
        'image_url': imageUrl,
        'rsvp_count': rsvpCount,
        'is_rsvped': isRsvped ? 1 : 0,
      };

  Event copyWith({
    String? id,
    String? title,
    String? description,
    String? venue,
    DateTime? date,
    String? organizerId,
    String? organizerName,
    String? category,
    String? status,
    String? imageUrl,
    int? rsvpCount,
    bool? isRsvped,
    bool? isSaved,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      venue: venue ?? this.venue,
      date: date ?? this.date,
      organizerId: organizerId ?? this.organizerId,
      organizerName: organizerName ?? this.organizerName,
      category: category ?? this.category,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      rsvpCount: rsvpCount ?? this.rsvpCount,
      isRsvped: isRsvped ?? this.isRsvped,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  @override
  String toString() => 'Event($id, $title, $status)';
}
