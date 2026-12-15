part of '../../../core/services/progress_repository.dart';

extension DirectoryProgressData on KoneksiRepository {
  Future<List<JsonRow>> directoryLoad(String key) async =>
      key == 'search_history'
      ? rows(
          await client!
              .from(key)
              .select()
              .eq('user_id', uid)
              .order('last_used_at', ascending: false),
        )
      : rows(
          await client!.from('member_directory').select().order('full_name'),
        );
  Future<List<JsonRow>> searchDirectory({
    String? query,
    String? accountType,
    int? year,
    String? company,
    String? jobTitle,
    List<String>? skillIds,
    int limit = 100,
    int offset = 0,
  }) async {
    if (demo) return load('directory');
    final result = await DirectoryRepository(client!).searchMembers(
      query: query,
      accountType: accountType,
      entryYear: year,
      company: company,
      jobTitle: jobTitle,
      skillIds: skillIds,
      limit: limit,
      offset: offset,
    );
    return rows(result);
  }

  Future<JsonRow> rememberSearch(String keyword) async {
    final found = rows(
      await client!
          .from('search_history')
          .select()
          .eq('user_id', uid)
          .eq('keyword', keyword),
    );
    final row = {
      'keyword': keyword,
      'last_used_at': DateTime.now().toUtc().toIso8601String(),
    };
    return Map<String, dynamic>.from(
      found.isEmpty
          ? await client!
                .from('search_history')
                .insert({'user_id': uid, ...row})
                .select()
                .single()
          : await client!
                .from('search_history')
                .update(row)
                .eq('id', found.first['id'])
                .select()
                .single(),
    );
  }

  Future<JsonRow> connect(String recipient) async {
    if (recipient == uid) throw StateError('Pilih anggota lain.');
    if (demo) {
      return save('connection_requests', {
        'sender_id': uid,
        'recipient_id': recipient,
        'status': 'pending',
      });
    }
    final id = await DirectoryRepository(client!).requestConnection(recipient);
    return {'id': id, 'status': 'pending'};
  }

  Future<void> respondConnectionRow(String id, dynamic status) async =>
      DirectoryRepository(client!).respondConnection(
        requestId: id,
        action:
            {
              'accepted': 'accept',
              'rejected': 'reject',
              'cancelled': 'cancel',
            }[status] ??
            status,
      );

  /// Status koneksi antara user aktif dan anggota yang sedang dilihat.
  Future<JsonRow?> connectionState(String recipient) async {
    if (demo) {
      final found = (local['connection_requests'] ?? <JsonRow>[]).where(
        (r) =>
            (r['sender_id'] == uid && r['recipient_id'] == recipient) ||
            (r['sender_id'] == recipient && r['recipient_id'] == uid),
      );
      return found.isEmpty ? null : Map<String, dynamic>.from(found.last);
    }
    final result = await client!
        .from('connection_requests')
        .select()
        .or(
          'and(sender_id.eq.$uid,recipient_id.eq.$recipient),and(sender_id.eq.$recipient,recipient_id.eq.$uid)',
        )
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return result == null ? null : Map<String, dynamic>.from(result);
  }

  Future<String> conversation(String recipient) async {
    if (demo) {
      final record = await save('conversations', {
        'member_one': uid,
        'member_two': recipient,
      });
      conversationRecipients[record['id']] = recipient;
      return record['id'];
    }
    final found = rows(
      await client!
          .from('my_conversations')
          .select()
          .eq('other_user_id', recipient),
    );
    final key = found.isEmpty ? 'new:$recipient' : found.first['id'] as String;
    conversationRecipients[key] = recipient;
    if (found.isNotEmpty) {
      await client!.rpc(
        'mark_conversation_read',
        params: {'p_conversation_id': key},
      );
    }
    return key;
  }

  Stream<List<JsonRow>> messages(String key) async* {
    if (demo) {
      yield (local['messages'] ?? [])
          .where((r) => r['conversation_id'] == key)
          .toList();
      return;
    }
    var id = key;
    if (key.startsWith('new:')) {
      final found = rows(
        await client!
            .from('my_conversations')
            .select()
            .eq('other_user_id', key.substring(4)),
      );
      if (found.isEmpty) {
        yield [];
        return;
      }
      id = found.first['id'];
    }
    yield rows(
      await client!
          .from('messages')
          .select()
          .eq('conversation_id', id)
          .order('created_at'),
    );
  }

  Future<JsonRow> sendMessageRow(JsonRow row) async {
    final key = row['conversation_id'] as String;
    var recipient = conversationRecipients[key];
    if (recipient == null) {
      final found = await client!
          .from('my_conversations')
          .select('other_user_id')
          .eq('id', key)
          .single();
      recipient = found['other_user_id'];
    }
    final id = await client!.rpc(
      'send_message',
      params: {'p_recipient_id': recipient, 'p_body': row['body']},
    );
    return {'id': id, ...row};
  }
}
