part of '../../../core/services/progress_repository.dart';

extension AuthenticationProgressData on KoneksiRepository {
  Future<void> signIn(String email, String password) async {
    if (demo) {
      if (password == 'salah') {
        throw const AuthException('Email atau kata sandi tidak sesuai.');
      }
      demoSignedIn = true;
      return;
    }
    await client!.auth.signInWithPassword(email: email, password: password);
  }

  Future<bool> signUp(String email, String password, JsonRow identity) async {
    if (demo) {
      local['profiles']![0].addAll(identity);
      local['profiles']![0]['email'] = email;
      return false;
    }
    final result = await client!.auth.signUp(
      email: email,
      password: password,
      data: identity,
      emailRedirectTo: AppConfig.redirect,
    );
    return result.session != null;
  }

  Future<void> verify(String email, String token) async {
    if (demo) {
      demoSignedIn = true;
      return;
    }
    await client!.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.signup,
    );
  }

  Future<void> resend(String email) async {
    if (!demo) {
      await client!.auth.resend(
        type: OtpType.signup,
        email: email,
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

  Future<void> oauth(OAuthProvider provider) async {
    if (demo) {
      demoSignedIn = true;
      return;
    }
    await client!.auth.signInWithOAuth(
      provider,
      redirectTo: AppConfig.redirect,
    );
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
    if (demo) {
      demoSignedIn = false;
    } else {
      await client!.auth.signOut();
    }
  }

  Future<List<JsonRow>> authDepartments() async =>
      rows(await client!.from('departments').select().order('name'));
}
