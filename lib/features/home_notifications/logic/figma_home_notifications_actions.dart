part of '../../../app/progress/app_view.dart';

mixin HomeActions on FigmaActionHost {
  @override
  Future<void> openNotification() async {
    final notice = s.selected['notification'];
    if (notice == null) {
      if (s.repo.demo) await s.go('HOME-03');
      return;
    }
    await s.repo.markRead(id: notice['id']);
    s.dirty.add('notifications');
    final type = notice['resource_type'], id = notice['resource_id'];
    if (!mounted) return;
    if (type == 'conversation') {
      await showModalBottomSheet(
        context: ui,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) =>
            ChatPanel(repo: s.repo, conversation: id, title: 'Pesan'),
      );
      return;
    }
    final mapping = {
      'job': ['jobs', 'job', 'JOB-02'],
      'activity': ['activities', 'activity', 'IKS-02'],
      'referral': ['referral_requests', 'referral', 'JOB-06'],
      'mentoring': ['mentoring_requests', 'mentoring', 'HOME-03'],
    };
    final route = mapping[type];
    if (route != null) {
      await s.refresh(route[0]);
      final row = s.record(route[1], id);
      if (row != null) s.selected[route[1]] = row;
      await s.go(route[2]);
      return;
    }
    await s.go('HOME-03');
  }

  @override
  Future<void> respond(bool accept) async {
    await run(() async {
      final notice = s.selected['notification'];
      final kind = notice?['resource_type'];
      final id = notice?['resource_id'];
      if (id == null) {
        if (s.repo.demo) {
          toast(accept ? 'Permintaan diterima.' : 'Permintaan ditolak.');
          return;
        }
        throw StateError('Pilih permintaan terlebih dahulu.');
      }
      await s.repo.update(
        kind == 'connection' ? 'connection_requests' : 'mentoring_requests',
        id,
        {
          'status': accept ? 'accepted' : 'rejected',
          if (kind != 'connection')
            'responded_at': DateTime.now().toUtc().toIso8601String(),
        },
      );
      toast(accept ? 'Permintaan diterima.' : 'Permintaan ditolak.');
      await s.loadScreen();
    });
  }
}
