import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:getx_firebase_crud/models/note.dart';

void main() {
  final created = DateTime.utc(2026, 1, 2, 3, 4, 5);
  final updated = DateTime.utc(2026, 1, 3, 4, 5, 6);

  group('Note', () {
    test('toMap stores fields and Timestamps, without the id', () {
      final note = Note(
        id: 'abc',
        title: 'Hello',
        description: 'World',
        createdAt: created,
        updatedAt: updated,
      );

      final map = note.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map['title'], 'Hello');
      expect(map['description'], 'World');
      expect(map['createdAt'], Timestamp.fromDate(created));
      expect(map['updatedAt'], Timestamp.fromDate(updated));
    });

    test('fromMap round-trips toMap', () {
      final original = Note(
        title: 'Title',
        description: 'Desc',
        createdAt: created,
        updatedAt: updated,
      );

      final restored = Note.fromMap(original.toMap(), id: 'doc-1');

      expect(restored.id, 'doc-1');
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.createdAt.isAtSameMomentAs(created), isTrue);
      expect(restored.updatedAt.isAtSameMomentAs(updated), isTrue);
    });

    test('fromMap tolerates missing fields', () {
      final note = Note.fromMap({});

      expect(note.id, isNull);
      expect(note.title, '');
      expect(note.description, '');
      expect(note.createdAt, isA<DateTime>());
    });

    test('copyWith changes only the given fields', () {
      final note = Note(
        id: 'x',
        title: 'Old',
        description: 'Same',
        createdAt: created,
        updatedAt: created,
      );

      final edited = note.copyWith(title: 'New', updatedAt: updated);

      expect(edited.id, 'x');
      expect(edited.title, 'New');
      expect(edited.description, 'Same');
      expect(edited.createdAt, created);
      expect(edited.updatedAt, updated);
    });
  });
}
