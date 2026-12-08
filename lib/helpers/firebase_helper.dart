import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Turns a Firestore document into a model.
typedef FromDocument<T> = T Function(DocumentSnapshot<Map<String, dynamic>> doc);

/// Lets a caller add `where`, `orderBy`, `limit`, … to a collection query.
typedef QueryBuilder = Query<Map<String, dynamic>> Function(
    Query<Map<String, dynamic>> query);

/// Generic Firestore CRUD for any collection.
class FirebaseHelper {
  FirebaseHelper({FirebaseFirestore? firestore})
      : _firestore = firestore ??
            FirebaseFirestore.instanceFor(
              app: Firebase.app(),
              databaseId: databaseId,
            );

  /// The Firestore database the app reads and writes.
  static const databaseId = 'kodex3';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String path) =>
      _firestore.collection(path);

  // ---------------------------------------------------------------- CREATE

  /// Adds a document with a generated id and returns that id.
  Future<String> create(String collectionPath, Map<String, dynamic> data) async {
    final ref = await _collection(collectionPath).add(data);
    return ref.id;
  }

  // ------------------------------------------------------------------ READ

  /// Reads one document, or `null` if it does not exist.
  Future<T?> getById<T>(
    String collectionPath,
    String id,
    FromDocument<T> fromDocument,
  ) async {
    final snap = await _collection(collectionPath).doc(id).get();
    return snap.exists ? fromDocument(snap) : null;
  }

  /// Reads a collection once.
  Future<List<T>> getAll<T>(
    String collectionPath,
    FromDocument<T> fromDocument, {
    QueryBuilder? query,
  }) async {
    final snap = await _query(collectionPath, query).get();
    return snap.docs.map(fromDocument).toList();
  }

  /// A live stream of a collection that updates on every change.
  Stream<List<T>> watchAll<T>(
    String collectionPath,
    FromDocument<T> fromDocument) {
    return _collection(collectionPath)
        .snapshots()
        .map((snap) => snap.docs.map(fromDocument).toList());
  }

  // ---------------------------------------------------------------- UPDATE

  Future<void> update(
    String collectionPath,
    String id,
    Map<String, dynamic> data,
  ) {
    return _collection(collectionPath).doc(id).update(data);
  }

  // ---------------------------------------------------------------- DELETE

  Future<void> delete(String collectionPath, String id) {
    return _collection(collectionPath).doc(id).delete();
  }

  Query<Map<String, dynamic>> _query(String path, QueryBuilder? query) {
    final base = _collection(path);
    return query == null ? base : query(base);
  }
}
