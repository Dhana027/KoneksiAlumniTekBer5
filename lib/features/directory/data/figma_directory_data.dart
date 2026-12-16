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
      : visibleDirectory();

  Future<List<JsonRow>> visibleDirectory() async {
    final members = <JsonRow>[];
    const batch = 500;
    while (true) {
      final page = rows(
        await client!
            .from('member_directory')
            .select()
            .order('full_name')
            .order('id')
            .range(members.length, members.length + batch - 1),
      );
      members.addAll(page);
      if (page.length < batch) return members;
    }
  }

  // Siapkan contoh untuk daftar kosong atau saat pengguna memilih mode contoh.
  Future<List<JsonRow>> withSampleAlumni(List<JsonRow> members) async {
    if (members.any((r) => r['account_type'] == 'alumni')) return members;
    final source = jsonDecode(
      await rootBundle.loadString('assets/design/demo-data.json'),
    );
    final examples = rows(source['directory'])
        .where((r) => r['account_type'] == 'alumni' && r['_sample'] != null);
    return examples.map((r) {
      final id = 'sample-${r['_sample']}';
      return <String, dynamic>{
        ...r,
        'id': id,
        '_project': {...r['_project'] as Map<String, dynamic>, 'user_id': id},
      };
    }).toList();
  }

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

  Future<JsonRow?> connectionState(String recipient) async {
    if (demo) {
      return (local['connection_requests'] ?? [])
          .where(
            (r) =>
                [r['sender_id'], r['recipient_id']].contains(uid) &&
                [r['sender_id'], r['recipient_id']].contains(recipient) &&
                ['pending', 'accepted'].contains(r['status']),
          )
          .lastOrNull;
    }
    final row = await client!
        .from('connection_requests')
        .select()
        .or(
          'and(sender_id.eq.$uid,recipient_id.eq.$recipient),and(sender_id.eq.$recipient,recipient_id.eq.$uid)',
        )
        .inFilter('status', ['pending', 'accepted'])
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : Map<String, dynamic>.from(row);
  }

  Future<JsonRow> connect(String recipient) async {
    if (recipient == uid) throw StateError('Pilih anggota lain.');
    final existing = await connectionState(recipient);
    if (existing != null) return existing;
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
    Future<List<JsonRow>> fetch() async {
      if (demo) {
        return (local['messages'] ?? [])
            .where((r) => r['conversation_id'] == key)
            .toList()
            .reversed
            .toList();
      }
      var id = key;
      if (key.startsWith('new:')) {
        final found = rows(
          await client!
              .from('my_conversations')
              .select()
              .eq('other_user_id', key.substring(4)),
        );
        if (found.isEmpty) return [];
        id = found.first['id'];
      }
      final result = rows(
        await client!
            .from('messages')
            .select()
            .eq('conversation_id', id)
            .order('created_at'),
      );
      if (result.any((r) => r['sender_id'] != uid && r['read_at'] == null)) {
        await client!.rpc(
          'mark_conversation_read',
          params: {'p_conversation_id': id},
        );
      }
      return result;
    }

    yield await fetch();
    if (!demo) {
      yield* Stream.periodic(const Duration(seconds: 4))
          .asyncMap((_) => fetch());
    }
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
