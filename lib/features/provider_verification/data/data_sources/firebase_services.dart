import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fixit_admin/features/auth/data/admin_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseServices {
  FirebaseServices() {
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    await Firebase.initializeApp();
  }

  Stream<QuerySnapshot> getServiceProviders() {
    final firestore = FirebaseFirestore.instance;
    return firestore.collection('ServiceProviders').snapshots();
  }

  /// Sets `isVerified` on one provider.
  ///
  /// Only an account with the admin claim may do this. The check is repeated
  /// here, not just at the screen, so a session whose claim was removed stops
  /// writing even before it signs out. Errors are raised, never swallowed: the
  /// caller has to know a write was refused.
  Future<void> updateIsVerified(String docId, bool isVerified) async {
    final AdminAuth auth = AdminAuth();
    if (!await auth.isAdmin(forceRefresh: true)) {
      throw StateError(
        'Only an admin account can change verification. '
        'Sign in with an account that carries the admin claim.',
      );
    }
    await FirebaseFirestore.instance
        .collection('ServiceProviders')
        .doc(docId)
        .update({'isVerified': isVerified});
  }

  Stream<QuerySnapshot> getUnverifiedServiceProviders() {
    return FirebaseFirestore.instance
        .collection('ServiceProviders')
        .where('isVerified', isEqualTo: false)
        .snapshots();
  }

  Stream<QuerySnapshot> getVerifiedServiceProviders() {
    return FirebaseFirestore.instance
        .collection('ServiceProviders')
        .where('isVerified', isEqualTo: true)
        .snapshots();
  }

  Future<String> getImageUrl(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) {
      throw Exception('Image path is null or empty');
    }

    try {
      final ref = FirebaseStorage.instance.ref(imagePath);
      return await ref.getDownloadURL();
    } catch (e) {
      rethrow;
    }
  }
}
