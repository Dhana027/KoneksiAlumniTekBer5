part of '../../../app/progress/app_view.dart';

mixin HomeActions on FigmaActionHost {
  @override
  Future<void> openNotification() async {
    final notice = s.selected['notification'];
    if (notice == null) return;
    await run(() async {
      await s.repo.markRead(id: notice['id']);
      notice['read_at'] = DateTime.now().toUtc().toIso8601String();
      final type = notice['resource_type'], id = notice['resource_id'];
      s.selected.remove('notification_request');
      if (type == 'conversation' && id != null) {
        if (!mounted) return;
        await showModalBottomSheet(
          context: ui,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => ChatPanel(
            repo: s.repo,
            conversation: id,
            title: str(notice['title'], 'Pesan'),
          ),
        );
        await s.refresh('notifications');
        return;
      }
      final route = {
        'job': ['jobs', 'job', 'JOB-02'],
        'activity': ['activities', 'activity', 'IKS-02'],
        'referral': ['referral_requests', 'referral', 'JOB-06'],
      }[type];
      if (route != null && id != null) {
        await s.refresh(route[0]);
        final row = s.record(route[1], id);
        if (row == null) {
          throw StateError('Data ini sudah dihapus atau tidak dapat diakses.');
        }
        s.selected[route[1]] = row;
        await s.go(route[2]);
        return;
      }
      if (['mentoring', 'connection'].contains(type) && id != null) {
        final row = await s.repo.resource(
          type == 'connection' ? 'connection_requests' : 'mentoring_requests',
          id,
        );
        if (row == null) {
          throw StateError('Permintaan ini sudah tidak tersedia.');
        }
        s.selected['notification_request'] = row;
        if (type == 'mentoring') s.selected['mentoring'] = row;
      }
      if (notice['actor_id'] != null) {
        final actor = await s.repo.resource('profiles', notice['actor_id']);
        if (actor != null) s.selected['notification_actor'] = actor;
      } else {
        s.selected.remove('notification_actor');
      }
      await s.go('HOME-03');
    });
  }

  @override
  Future<void> respond(bool accept) async {
    await run(() async {
      final notice = s.selected['notification'];
      final kind = notice?['resource_type'], id = notice?['resource_id'];
      if (id == null || !['connection', 'mentoring'].contains(kind)) {
        throw StateError('Notifikasi ini tidak memerlukan persetujuan.');
      }
      final table = kind == 'connection'
          ? 'connection_requests'
          : 'mentoring_requests';
      final request = await s.repo.resource(table, id);
      if (request == null) throw StateError('Permintaan sudah tidak tersedia.');
      final recipient =
          request[kind == 'connection' ? 'recipient_id' : 'mentor_id'];
      if (recipient != s.repo.uid) {
        throw StateError('Hanya penerima yang dapat merespons permintaan.');
      }
      if (request['status'] != 'pending') {
        throw StateError('Permintaan ini sudah ditanggapi.');
      }
      await s.repo.update(table, id, {
        'status': accept ? 'accepted' : 'rejected',
        if (kind == 'mentoring' && accept)
          'confirmed_start': request['proposed_start'],
        if (kind == 'mentoring' && accept)
          'confirmed_end': request['proposed_end'],
      });
      final updated =
          await s.repo.resource(table, id) ??
          {...request, 'status': accept ? 'accepted' : 'rejected'};
      s.selected['notification_request'] = updated;
      if (kind == 'mentoring') s.selected['mentoring'] = updated;
      await s.repo.markRead(id: notice!['id']);
      notice['_requestStatus'] = updated['status'];
      for (final row in s.repo.local['notifications'] ?? <JsonRow>[]) {
        if (row['id'] == notice['id']) {
          row['_requestStatus'] = updated['status'];
        }
      }
      await s.refresh('notifications');
      final fresh = s.data['notifications']
          ?.where((n) => n['id'] == notice['id'])
          .firstOrNull;
      if (fresh != null) fresh['_requestStatus'] = updated['status'];
      s.changed('notifications');
      toast(accept ? 'Permintaan diterima.' : 'Permintaan ditolak.');
    });
  }
}
