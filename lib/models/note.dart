import 'package:cloud_firestore/cloud_firestore.dart';

/// A single note stored in the `notes` Firestore collection.
class Note {
  /// Firestore document id. `null` for a note that hasn't been saved yet.
  final String? id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Converts the note to a map Firestore can store.
  /// The id is not stored in the document; it is the document's key.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Builds a note from a Firestore map. Accepts `Timestamp`, `DateTime`
  /// or milliseconds for the dates, and falls back to "now" when missing
  /// (e.g. while a server timestamp is still pending locally).
  factory Note.fromMap(Map<String, dynamic> map, {String? id}) {
    return Note(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      createdAt: _toDateTime(map['createdAt']),
      updatedAt: _toDateTime(map['updatedAt']),
    );
  }

  factory Note.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    return Note.fromMap(doc.data() ?? const {}, id: doc.id);
  }

  Note copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return DateTime.now();
  }
}
