part of '../../../core/services/progress_repository.dart';

extension AuthenticationProgressData on KoneksiRepository {
  Future<void> signIn(String email, String password) async {
    if (demo) {
      if (password == 'salah') {
        throw const AuthException(
          'Invalid login credentials',
          code: 'invalid_credentials',
        );
      }
      demoSignedIn = true;
      return;
    }
    await client!.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<bool> signUp(String email, String password, JsonRow identity) async {
    if (demo) {
      local['profiles']![0].addAll(identity);
      local['profiles']![0]['email'] = email;
      return false;
    }
    final result = await client!.auth.signUp(
      email: email.trim(),
      password: password,
      data: identity,
      emailRedirectTo: AppConfig.redirect,
    );
    return result.session != null;
  }

  Future<void> saveDisplayNameMetadata(String name) async {
    if (demo) {
      local['profiles']?.firstOrNull?['full_name'] = name.trim();
      return;
    }
    await client!.auth.updateUser(
      UserAttributes(
        data: {'full_name': name.trim(), 'display_name': name.trim()},
      ),
    );
  }

  Future<bool> updateDisplayName(String name) async {
    if (name.trim().length < 2 || name.trim().length > 100) {
      throw StateError('Nama lengkap harus berisi 2–100 karakter.');
    }
    if (!signedIn) throw StateError('Masuk terlebih dahulu.');
    await saveDisplayNameMetadata(name);
    if (demo) return true;
    try {
      final profile = await client!
          .from('profiles')
          .update({'full_name': name.trim()})
          .eq('id', uid)
          .select('id')
          .maybeSingle();
      accountSummary = {};
      return profile != null;
    } catch (e) {
      // Nama di Auth tetap tersimpan saat layanan profil belum tersedia.
      return false;
    }
  }

  Future<void> resend(String email) async {
    if (!demo) {
      await client!.auth.resend(
        type: OtpType.signup,
        email: email.trim(),
        emailRedirectTo: AppConfig.redirect,
      );
    }
  }

  Future<void> reset(String email) async {
    if (!demo) {
      await client!.auth.resetPasswordForEmail(
        email,
        redirectTo: AppConfig.redirect,
      );
    }
  }

  Future<void> password(String current, String next) async {
    if (demo) return;
    final email = client!.auth.currentUser!.email!;
    await client!.auth.signInWithPassword(email: email, password: current);
    await client!.auth.updateUser(UserAttributes(password: next));
  }

  Future<void> recoveryPassword(String next) async {
    if (!demo) await client!.auth.updateUser(UserAttributes(password: next));
  }

  Future<void> signOut() async {
    accountSummary = {};
    pendingAccountSummary = null;
    accountSummaryAvailable = true;
    if (demo) {
      demoSignedIn = false;
    } else {
      await client!.auth.signOut();
    }
  }

  Future<List<JsonRow>> authDepartments() async =>
      rows(await client!.from('departments').select().order('name'));
}
