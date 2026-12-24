import '../data/app_database.dart';

/// One guardian account, as far as the app cares about it.
class GuardianAccount {
  const GuardianAccount({required this.email, required this.activated, this.createdAt});

  final String email;
  final bool activated;
  final DateTime? createdAt;
}

/// Something went wrong signing in, as a code the UI turns into a sentence.
class AuthFailure implements Exception {
  const AuthFailure(this.code);

  final String code;
}

/// The single seam between the app and whoever proves who the guardian is.
///
/// Every screen talks to this interface and nothing else. Today it is backed by
/// [StubGuardianAuth]: accounts live on this device and no email is sent.
/// When the real accounts layer is ready, a Supabase implementation of these
/// same methods is passed to AppController in main.dart, and no screen changes.
abstract class GuardianAuth {
  /// The guardian signed in on this device, if any.
  Future<GuardianAccount?> current();

  /// Guardians known on this device, signed in or not.
  Future<List<GuardianAccount>> knownAccounts();

  Future<GuardianAccount> signUp({required String email, required String password});

  Future<GuardianAccount> signIn({required String email, required String password});

  Future<void> signOut();

  /// False while activation email is not wired, so the UI can say so plainly.
  bool get deliversEmail;
}

/// Local stand-in for the accounts service: no network, no email, no real secret.
///
/// It exists so the guardian screens and navigation are real and testable now.
/// A password is never stored: only a one-way fingerprint, enough to reject a
/// wrong password on this device and nothing more. Replace this class, not the
/// screens, when the accounts service is connected.
class StubGuardianAuth implements GuardianAuth {
  StubGuardianAuth({required this.db});

  final AppDatabase db;

  @override
  bool get deliversEmail => false;

  static String _normalize(String email) => email.trim().toLowerCase();

  static String _fingerprint(String email, String password) {
    var h = 0x811c9dc5;
    for (final unit in '${_normalize(email)}|$password'.codeUnits) {
      h = ((h ^ unit) * 0x01000193) & 0xFFFFFFFF;
    }
    return h.toRadixString(16);
  }

  static void _validate(String email, String password) {
    final e = _normalize(email);
    final at = e.indexOf('@');
    if (at <= 0 || !e.substring(at).contains('.') || e.endsWith('.') || e.contains(' ')) {
      throw const AuthFailure('invalidEmail');
    }
    if (password.length < 6) throw const AuthFailure('passwordShort');
  }

  GuardianAccount _account(Map<String, Object?> row) => GuardianAccount(
        email: (row['email'] as String?) ?? '',
        activated: (row['activated'] as bool?) ?? false,
        createdAt: DateTime.tryParse((row['createdAt'] as String?) ?? ''),
      );

  @override
  Future<List<GuardianAccount>> knownAccounts() async {
    final rows = await db.loadGuardians();
    return [for (final r in rows) _account(r)];
  }

  @override
  Future<GuardianAccount?> current() async {
    final email = await db.loadGuardianSession();
    if (email == null) return null;
    for (final row in await db.loadGuardians()) {
      if (row['email'] == email) return _account(row);
    }
    return null;
  }

  @override
  Future<GuardianAccount> signUp({required String email, required String password}) async {
    _validate(email, password);
    final e = _normalize(email);
    final rows = await db.loadGuardians();
    if (rows.any((r) => r['email'] == e)) throw const AuthFailure('emailTaken');
    final now = DateTime.now();
    final row = <String, Object?>{
      'email': e,
      'fingerprint': _fingerprint(e, password),
      'activated': false,
      'createdAt': now.toIso8601String(),
    };
    await db.saveGuardian(row);
    await db.saveGuardianSession(e);
    return _account(row);
  }

  @override
  Future<GuardianAccount> signIn({required String email, required String password}) async {
    _validate(email, password);
    final e = _normalize(email);
    for (final row in await db.loadGuardians()) {
      if (row['email'] == e && row['fingerprint'] == _fingerprint(e, password)) {
        await db.saveGuardianSession(e);
        return _account(row);
      }
    }
    throw const AuthFailure('wrongCredentials');
  }

  @override
  Future<void> signOut() => db.saveGuardianSession(null);
}
