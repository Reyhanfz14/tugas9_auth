import 'package:firebase_auth/firebase_auth.dart';

/// Hasil dari proses autentikasi.
class AuthResult {
  final bool success;
  final String message;
  const AuthResult(this.success, this.message);
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<AuthResult> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(nama.trim());

      // Firebase otomatis login setelah register.
      // Kita logout dulu supaya user diarahkan ke halaman login.
      await _auth.signOut();

      return const AuthResult(true, 'Registrasi berhasil! Silakan login.');
    } on FirebaseAuthException catch (e) {
      return AuthResult(false, _pesanError(e.code));
    } catch (_) {
      return const AuthResult(false, 'Terjadi kesalahan. Silakan coba lagi.');
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return const AuthResult(true, 'Login berhasil!');
    } on FirebaseAuthException catch (e) {
      return AuthResult(false, _pesanError(e.code));
    } catch (_) {
      return const AuthResult(false, 'Terjadi kesalahan. Silakan coba lagi.');
    }
  }

  Future<void> logout() => _auth.signOut();

  User? get currentUser => _auth.currentUser;

  /// Terjemahan kode error Firebase ke Bahasa Indonesia.
  String _pesanError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
        return 'Akun dengan email tersebut tidak ditemukan.';
      case 'wrong-password':
        return 'Kata sandi yang Anda masukkan salah.';
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Gunakan email lain atau login.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan kombinasi yang lebih kuat.';
      case 'operation-not-allowed':
        return 'Metode login email/kata sandi belum diaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Silakan coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
      default:
        return 'Terjadi kesalahan ($code). Silakan coba lagi.';
    }
  }
}

/// Kumpulan validasi form (semua pesan dalam Bahasa Indonesia).
class Validators {
  static final RegExp _emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');

  static String? nama(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Nama lengkap tidak boleh kosong';
    if (v.length < 3) return 'Nama minimal 3 karakter';
    if (v.length > 50) return 'Nama maksimal 50 karakter';
    if (!RegExp(r"^[a-zA-Z\s.'\-]+$").hasMatch(v)) {
      return 'Nama hanya boleh berisi huruf';
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email tidak boleh kosong';
    if (v.contains(' ')) return 'Email tidak boleh mengandung spasi';
    if (!_emailRegex.hasMatch(v)) {
      return 'Format email tidak valid (contoh: nama@email.com)';
    }
    return null;
  }

  /// Validasi password untuk halaman REGISTER (aturan lengkap).
  static String? passwordRegister(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Kata sandi tidak boleh kosong';
    if (v.contains(' ')) return 'Kata sandi tidak boleh mengandung spasi';
    if (v.length < 8) return 'Kata sandi minimal 8 karakter';
    if (!RegExp(r'[A-Z]').hasMatch(v)) {
      return 'Kata sandi harus mengandung minimal 1 huruf besar';
    }
    if (!RegExp(r'[a-z]').hasMatch(v)) {
      return 'Kata sandi harus mengandung minimal 1 huruf kecil';
    }
    if (!RegExp(r'[0-9]').hasMatch(v)) {
      return 'Kata sandi harus mengandung minimal 1 angka';
    }
    return null;
  }

  /// Validasi password untuk halaman LOGIN (cukup tidak kosong & panjang).
  static String? passwordLogin(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Kata sandi tidak boleh kosong';
    if (v.length < 6) return 'Kata sandi minimal 6 karakter';
    return null;
  }

  static String? konfirmasiPassword(String? value, String password) {
    final v = value ?? '';
    if (v.isEmpty) return 'Konfirmasi kata sandi tidak boleh kosong';
    if (v != password) return 'Konfirmasi kata sandi tidak cocok';
    return null;
  }
}