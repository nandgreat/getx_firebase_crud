import '../helpers/firebase_helper.dart';
import '../models/note.dart';

/// Note-specific data access. Goes through [FirebaseHelper], never
/// Firestore directly, so the data layer can be swapped or mocked.
class NoteService {
  NoteService(this._firebase);

  static const _collection = 'notes';

  final FirebaseHelper _firebase;

  /// READ: a live stream of all notes, newest first.
  Stream<List<Note>> watchNotes() {
    return _firebase.watchAll(
      _collection,
      Note.fromDocument,
    );
  }

  /// CREATE
  Future<void> addNote(Note note) async {
    await _firebase.create(_collection, note.toMap());
  }

  /// UPDATE
  Future<void> updateNote(Note note) async {
    if (note.id == null) {
      throw ArgumentError('Cannot update a note without an id');
    }
    await _firebase.update(_collection, note.id!, note.toMap());
  }

  /// DELETE
  Future<void> deleteNote(String id) => _firebase.delete(_collection, id);
}
