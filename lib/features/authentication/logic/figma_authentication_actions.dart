part of '../../../app/progress/app_view.dart';

mixin AuthenticationActions on FigmaActionHost {
  @override
  Future<void> authAction(String label) async {
    if (['Masuk', 'Coba lagi'].contains(label)) {
      await run(() async {
        final email = s.value('email'), password = s.value('password');
        validateEmail(email);
        require(password, 'Isi kata sandi.');
        try {
          await s.repo.signIn(email, password);
          await s.refresh('profiles');
          await s.refresh('profile_settings');
          await s.go('HOME-01', root: true);
        } catch (e) {
          s.forms['AUTH-04'] = {...s.forms[s.screen] ?? {}};
          await s.go('AUTH-04', replace: true);
          rethrow;
        }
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
    if (label == 'Buat Akun & Kirim Kode') {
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
        if (authed) {
          await s.repo.save('profile_settings', {
            'user_id': s.repo.uid,
            'terms_version': '2026-11',
          });
        }
        await s.go(authed ? 'AUTH-12' : 'AUTH-11');
      });
      return;
    }
    if (label == 'Verifikasi email') {
      await run(() async {
        final code = List.generate(6, (i) => s.value('otp$i')).join();
        if (code.length != 6) throw StateError('Masukkan kode 6 digit.');
        await s.repo.verify(s.value('email', on: 'AUTH-10'), code);
        await s.refresh('profiles');
        await s.repo.save('profile_settings', {
          'user_id': s.repo.uid,
          'terms_accepted_at': DateTime.now().toUtc().toIso8601String(),
          'terms_version': '2026-11',
        }, conflict: 'user_id');
        await s.go('AUTH-12');
      });
      return;
    }
    if (label == 'Kirim ulang kode') {
      await run(() async {
        await s.repo.resend(s.value('email', on: 'AUTH-10'));
        toast('Kode verifikasi dikirim ulang.');
      });
      return;
    }
    if (label == 'Ubah alamat email') {
      await s.go('AUTH-10', replace: true);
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
