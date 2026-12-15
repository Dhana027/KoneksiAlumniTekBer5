part of '../../../app/progress/app_view.dart';

mixin AuthenticationActions on FigmaActionHost {
  @override
  Future<void> authAction(String label) async {
    if (['Masuk', 'Coba lagi'].contains(label)) {
      await run(() async {
        final fullName = s.value('full_name').trim();
        if (fullName.length < 2 || fullName.length > 100) {
          throw StateError('Isi nama lengkap sepanjang 2–100 karakter.');
        }
        final email = s.value('email'), password = s.value('password');
        validateEmail(email);
        require(password, 'Isi kata sandi.');
        try {
          await s.repo.signIn(email, password);
        } on AuthException catch (error) {
          // Supabase uses a common response for invalid login credentials.
          if (error.code == 'invalid_credentials' ||
              error.code == 'user_not_found' ||
              error.message.contains('Invalid login')) {
            s.forms['AUTH-04'] = {...s.forms[s.screen] ?? {}};
            await s.go('AUTH-04', replace: true);
          }
          rethrow;
        }
        var nameStatus = '';
        try {
          if (!await s.repo.updateDisplayName(fullName)) {
            nameStatus = 'Nama akun tersimpan. Profil belum tersinkron dengan layanan data.';
          }
        } catch (_) {
          nameStatus = 'Masuk berhasil. Nama belum dapat disimpan; coba melalui Edit profil.';
        }
        await s.go('HOME-01', root: true);
        if (nameStatus.isNotEmpty) toast(nameStatus);
      });
      return;
    }
    if (label == 'Lanjutkan') {
      if (s.screen == 'AUTH-07') {
        await s.go(s.role == 'alumni' ? 'AUTH-09' : 'AUTH-08');
        return;
      }
      await run(() async {
        require(s.value('full_name'), 'Isi nama lengkap.');
        require(s.value('nrp'), 'Isi NRP.');
        final key = s.role == 'alumni' ? 'graduation_year' : 'entry_year';
        year(s.value(key));
        s.field(
          'department_code',
          s.value('department_code').isEmpty
              ? 'SI'
              : s.value('department_code'),
        );
        await s.go('AUTH-10');
      });
      return;
    }
    if (label == 'Buat Akun & Kirim Email') {
      await run(() async {
        final email = s.value('email'), password = s.value('password');
        validateEmail(email);
        validatePassword(password);
        if (password != s.value('confirm_password')) {
          throw StateError('Konfirmasi kata sandi tidak sama.');
        }
        if (!s.terms) {
          throw StateError(
            'Setujui syarat dan kebijakan privasi terlebih dahulu.',
          );
        }
        final identity = {
          ...s.forms[s.role == 'alumni' ? 'AUTH-09' : 'AUTH-08'] ?? {},
          'account_type': s.role,
          'accepted_terms': true,
          'terms_version': '2026-11',
        };
        final authed = await s.repo.signUp(email, password, identity);
        s.field('email', email.trim(), on: 'AUTH-11');
        await s.go(authed ? 'HOME-01' : 'AUTH-11', root: authed);
      });
      return;
    }
    if (label == 'Saya sudah verifikasi') {
      await run(() async {
        if (s.repo.demo) {
          throw StateError('Verifikasi melalui email tersedia pada mode live.');
        }
        if (!s.repo.signedIn) {
          final password = s.value('password', on: 'AUTH-10');
          if (password.isEmpty || s.verificationEmail.isEmpty) {
            s.forms['AUTH-03'] = {'email': s.verificationEmail};
            await s.go('AUTH-03', root: true);
            toast('Masuk dengan email dan kata sandi setelah verifikasi.');
            return;
          }
          await s.repo.signIn(s.verificationEmail, password);
        }
        await s.go('HOME-01', root: true);
      });
      return;
    }
    if (label == 'Kirim ulang email verifikasi') {
      if (s.repo.demo) {
        toast('Pengiriman email tersedia pada mode live.');
        return;
      }
      var email = s.verificationEmail;
      if (email.isEmpty) {
        var enteredEmail = '';
        final entered = await showDialog<String>(
          context: ui,
          builder: (context) => AlertDialog(
            title: const Text('Kirim ulang email verifikasi'),
            content: TextField(
              onChanged: (value) => enteredEmail = value,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email pendaftaran'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, enteredEmail),
                child: const Text('Kirim'),
              ),
            ],
          ),
        );
        if (entered == null || !mounted) return;
        email = entered.trim();
      }
      await run(() async {
        validateEmail(email);
        await s.repo.resend(email);
        s.field('email', email, on: 'AUTH-11');
        toast('Email verifikasi dikirim ulang. Gunakan tautan terbaru.');
      });
      return;
    }
    if (label == 'Kirim tautan' || label == 'Kirim ulang tautan') {
      await run(() async {
        final email = s.value('email', on: 'AUTH-05');
        validateEmail(email);
        await s.repo.reset(email);
        await s.go('AUTH-06');
      });
      return;
    }
    if (label == 'Lengkapi profil' || label == 'Jelajahi KonekSI') {
      if (s.repo.demo) s.repo.demoSignedIn = true;
      await s.go(label == 'Lengkapi profil' ? 'ACC-03' : 'HOME-01', root: true);
      return;
    }
  }

  @override
  Future<void> recoverPassword() async {
    final pass = TextEditingController();
    final confirm = TextEditingController();
    final ok = await showDialog<bool>(
      context: ui,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Atur kata sandi baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata sandi baru'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirm,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Ulangi kata sandi'),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await run(() async {
        validatePassword(pass.text);
        if (pass.text != confirm.text) {
          throw StateError('Konfirmasi kata sandi tidak sama.');
        }
        await s.repo.recoveryPassword(pass.text);
        s.recovery = false;
        toast('Kata sandi diperbarui.');
        await s.go('HOME-01', root: true);
      });
    }
    pass.dispose();
    confirm.dispose();
  }
}
