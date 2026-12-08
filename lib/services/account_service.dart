import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Account types. Customers sign up here; business owners get a login from
/// the AFLAH admin panel. Both shop and order the same way.
enum AccountType { customer, business, admin }

/// The signed-in person's `users/{uid}` profile.
class Account {
  const Account({
    required this.uid,
    required this.type,
    required this.name,
    required this.email,
    this.phone = '',
    this.businessName = '',
  });

  final String uid;
  final AccountType type;
  final String name;
  final String email;
  final String phone;
  final String businessName;

  bool get isBusiness => type == AccountType.business;
}

/// Thrown with a message fit to show on screen.
class AccountFailure implements Exception {
  const AccountFailure(this.message);
  final String message;
}

abstract class AccountService {
  /// The current account, null when signed out. Emits again when the
  /// profile changes, and null if the account is disabled.
  Stream<Account?> accountChanges();

  /// Set when the last sign-out was forced (e.g. the account was disabled).
  String? get signedOutReason;

  Future<void> signIn(String email, String password);
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });
  Future<void> signOut();
  Future<void> updateProfile({required String name, required String phone});
}

const _disabled =
    'This account has been disabled. Please contact AFLAH support.';

class FirebaseAccountService implements AccountService {
  FirebaseAccountService([FirebaseAuth? auth, FirebaseFirestore? db])
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  String? _signedOutReason;

  @override
  String? get signedOutReason => _signedOutReason;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Stream<Account?> accountChanges() {
    late StreamController<Account?> out;
    StreamSubscription<User?>? authSub;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? docSub;

    out = StreamController<Account?>(
      onListen: () {
        authSub = _auth.authStateChanges().listen((user) {
          docSub?.cancel();
          docSub = null;
          if (user == null) {
            out.add(null);
            return;
          }
          // Live, so a disable from the admin panel takes effect at once.
          docSub = _doc(user.uid).snapshots().listen(
            (snap) {
              final d = snap.data();
              if (d != null && d['active'] == false) {
                _signedOutReason = _disabled;
                _auth.signOut();
                return;
              }
              out.add(_toAccount(user, d));
            },
            onError: (_) {
              // A read refused mid sign-out must not resurrect the account.
              if (_auth.currentUser?.uid == user.uid) {
                out.add(_toAccount(user, null));
              }
            },
          );
        }, onError: out.addError);
      },
      onCancel: () async {
        await docSub?.cancel();
        await authSub?.cancel();
      },
    );
    return out.stream;
  }

  /// Before sign-up finishes writing the profile there is no document yet;
  /// fall back to what Firebase Auth knows.
  static Account _toAccount(User u, Map<String, dynamic>? d) => Account(
    uid: u.uid,
    type: AccountType.values.firstWhere(
      (t) => t.name == d?['role'],
      orElse: () => AccountType.customer,
    ),
    name: (d?['name'] as String?) ?? u.displayName ?? '',
    email: (d?['email'] as String?) ?? u.email ?? '',
    phone: (d?['phone'] as String?) ?? '',
    businessName: (d?['businessName'] as String?) ?? '',
  );

  @override
  Future<void> signIn(String email, String password) async {
    _signedOutReason = null;
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final d = (await _doc(cred.user!.uid).get()).data();
      if (d != null && d['active'] == false) {
        await _auth.signOut();
        throw const AccountFailure(_disabled);
      }
    } on FirebaseAuthException catch (e) {
      throw AccountFailure(_message(e.code));
    }
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _signedOutReason = null;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(name);
      await _doc(user.uid).set({
        'role': AccountType.customer.name,
        'name': name,
        'email': user.email ?? email,
        'phone': phone,
        'active': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw AccountFailure(_message(e.code));
    } on FirebaseException catch (e) {
      throw AccountFailure(
        'Your account was created but saving your details failed '
        '(${e.code}). Please update them in My Profile.',
      );
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    final u = _auth.currentUser;
    if (u == null) return;
    try {
      final ref = _doc(u.uid);
      if ((await ref.get()).exists) {
        await ref.update({'name': name, 'phone': phone});
      } else {
        // Profile write failed at sign-up: create it now.
        await ref.set({
          'role': AccountType.customer.name,
          'name': name,
          'email': u.email ?? '',
          'phone': phone,
          'active': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await u.updateDisplayName(name);
    } on FirebaseException catch (e) {
      throw AccountFailure('Could not save your details (${e.code}).');
    }
  }

  static String _message(String code) => switch (code) {
    'invalid-email' => 'That email address is not valid.',
    'user-disabled' => _disabled,
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' ||
    'INVALID_LOGIN_CREDENTIALS' => 'Incorrect email or password.',
    'email-already-in-use' =>
      'An account with this email already exists. Try logging in.',
    'weak-password' => 'Choose a password with at least 6 characters.',
    'too-many-requests' =>
      'Too many attempts. Please wait a moment and try again.',
    'network-request-failed' => 'No connection. Check your internet.',
    _ => 'Something went wrong ($code). Please try again.',
  };
}

/// In-memory accounts, for tests. Starts with the demo customer.
class MemoryAccountService implements AccountService {
  MemoryAccountService({List<(Account, String)>? accounts})
    : _accounts = [
        ...?accounts,
        (
          const Account(
            uid: 'demo',
            type: AccountType.customer,
            name: 'Demo User',
            email: demoEmail,
            phone: '+974 3312 4567',
          ),
          demoPassword,
        ),
      ];

  final List<(Account, String)> _accounts;
  final _changes = StreamController<Account?>.broadcast();
  Account? _current;

  @override
  String? get signedOutReason => null;

  @override
  Stream<Account?> accountChanges() => _changes.stream;

  @override
  Future<void> signIn(String email, String password) async {
    for (final (a, p) in _accounts) {
      if (a.email == email && p == password) {
        _changes.add(_current = a);
        return;
      }
    }
    throw const AccountFailure('Incorrect email or password.');
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (_accounts.any((e) => e.$1.email == email)) {
      throw const AccountFailure(
        'An account with this email already exists. Try logging in.',
      );
    }
    final a = Account(
      uid: 'u${_accounts.length}',
      type: AccountType.customer,
      name: name,
      email: email,
      phone: phone,
    );
    _accounts.add((a, password));
    _changes.add(_current = a);
  }

  @override
  Future<void> signOut() async => _changes.add(_current = null);

  @override
  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    final c = _current;
    if (c == null) return;
    _changes.add(
      _current = Account(
        uid: c.uid,
        type: c.type,
        name: name,
        email: c.email,
        phone: phone,
        businessName: c.businessName,
      ),
    );
  }
}

/// Real demo customer in Firebase, used by "Continue as Demo User".
const demoEmail = 'demo@user.com';
const demoPassword = 'Test@123';
