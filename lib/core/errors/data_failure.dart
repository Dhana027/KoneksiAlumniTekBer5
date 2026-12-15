enum DataFailureKind { network, schema, permission, session, server }

class DirectoryFailureMessage {
  final DataFailureKind kind;
  final String title;
  final String body;
  const DirectoryFailureMessage(this.kind, this.title, this.body);

  factory DirectoryFailureMessage.from(Object? error) {
    final text = error.toString().toLowerCase();
    if ([
      'pgrst202',
      'pgrst205',
      'pgrst200',
      'schema cache',
    ].any(text.contains)) {
      return const DirectoryFailureMessage(
        DataFailureKind.schema,
        'Direktori belum tersinkron',
        'Layanan data direktori belum tersedia. Hubungi pengelola aplikasi agar data dapat dimuat.',
      );
    }
    if ([
      '42501',
      'permission denied',
      'row-level security',
      '403',
    ].any(text.contains)) {
      return const DirectoryFailureMessage(
        DataFailureKind.permission,
        'Akses direktori belum tersedia',
        'Akun ini belum memiliki izin untuk membuka direktori. Hubungi pengelola aplikasi.',
      );
    }
    if ([
      '401',
      'jwt expired',
      'invalid jwt',
      'pgrst301',
      'pgrst303',
    ].any(text.contains)) {
      return const DirectoryFailureMessage(
        DataFailureKind.session,
        'Sesi akun sudah berakhir',
        'Masuk kembali ke akunmu untuk melanjutkan akses direktori.',
      );
    }
    if ([
      'socketexception',
      'clientexception',
      'timeoutexception',
      'failed to fetch',
      'network is unreachable',
      'connection refused',
    ].any(text.contains)) {
      return const DirectoryFailureMessage(
        DataFailureKind.network,
        'Koneksi terputus',
        'Periksa koneksi internetmu, lalu coba muat kembali daftar alumni.',
      );
    }
    return const DirectoryFailureMessage(
      DataFailureKind.server,
      'Direktori belum dapat dimuat',
      'Layanan direktori sedang mengalami gangguan. Silakan coba lagi beberapa saat lagi.',
    );
  }
}
