part of '../../../app/progress/app_view.dart';

mixin DirectoryActions on FigmaActionHost {
  @override
  Future<bool> directoryAction(DesignNode n, String label) async {
    final action = n.values['action'];
    if (action == 'directory-open-examples' ||
        action == 'directory-reload-live') {
      s.directoryExamplesOnly = action == 'directory-open-examples';
      s.resetDirectory();
      await s.go('DIR-03', replace: true);
      return true;
    }
    if (s.screen == 'DIR-04' && n.name == 'div.between' && label.isNotEmpty) {
      s.field('keyword', n.values['historyKeyword'] ?? label);
      await s.submitSearch();
      return true;
    }

    if (label == 'Ubah kata kunci') {
      await s.go('DIR-04');
      return true;
    }
    if (label == 'Lihat semua alumni' ||
        label == 'Kembali ke daftar' ||
        label == 'Hapus semua filter') {
      final query = label == 'Hapus semua filter' ? s.value('keyword') : '';
      s.resetDirectory();
      final target = s.directoryType == 'mahasiswa' ? 'DIR-01' : 'DIR-03';
      s.field('keyword', query, on: target);
      s.dirty.add('directory');
      await s.go(target, replace: true);
      return true;
    }
    if (n.values['criterion'] != null) {
      final key = n.values['criterion'] as String;
      if (key.startsWith('skill:')) {
        s.chosenSkills.remove(key.substring(6));
      } else {
        s.filters.remove(key);
      }
      await s.go('DIR-09', replace: true);
      return true;
    }
    if (label == 'Coba lagi') {
      await s.go(
        s.directoryType == 'mahasiswa' ? 'DIR-01' : 'DIR-03',
        replace: true,
      );
      return true;
    }
    if (n.name == 'div.input' && s.screen != 'DIR-04') {
      await s.go('DIR-04');
      return true;
    }
    if (n.name == 'div.btn' &&
        (label.isEmpty || n.baseId == '2481:9706') &&
        ![
          'DIR-07',
          'DIR-08',
          'DIR-02',
          'DIR-10',
          'DIR-01',
        ].contains(s.screen)) {
      final keyword = s.value('keyword');
      await s.go('DIR-07');
      if (s.screen == 'DIR-07') {
        s.field('keyword', keyword);
        s.update();
      }
      return true;
    }
    if (n.baseId == '2481:8493') {
      final keyword = s.value('keyword');
      await s.go('DIR-07');
      if (s.screen == 'DIR-07') {
        s.field('keyword', keyword);
        s.update();
      }
      return true;
    }
    if (label == 'Reset') {
      s.filterSkills.clear();
      s.forms[s.screen] = {'keyword': s.value('keyword')};
      s.update();
      return true;
    }
    if (label.startsWith('Tampilkan ')) {
      s.chosenSkills
        ..clear()
        ..addAll(s.filterSkills);
      s.filters
        ..clear()
        ..addAll({...?s.forms[s.screen]}..remove('keyword'));
      s.forms['DIR-09'] = {'keyword': s.value('keyword')};
      s.dirty.add('directory');
      await s.go('DIR-09', replace: true);
      return true;
    }
    if (['DIR-07', 'DIR-08'].contains(s.screen) && n.name == 'span.chip') {
      if (s.filterSkills.contains(label)) {
        s.filterSkills.remove(label);
      } else {
        s.filterSkills.add(label);
      }
      s.update();
      return true;
    }
    if (label == 'Lihat Portofolio' || label == 'Lihat profil') {
      await openCard(n);
      return true;
    }
    if (['‹', '›', '1', '2', '3', '…'].contains(label) &&
        s.screen == 'DIR-01') {
      final maxPage = (s.directoryResults().length / 4).ceil().clamp(1, 999);
      s.page =
          (label == '›'
                  ? s.page + 1
                  : label == '‹'
                  ? s.page - 1
                  : int.tryParse(label) ?? s.page)
              .clamp(1, maxPage);
      s.changed('directory');
      return true;
    }
    if (n.values['action'] == 'view-projects' ||
        label == 'Lihat semua' ||
        label == 'Project Portfolio' ||
        label == 'Project Portofolio') {
      final id = s.selected['person']?['id'];
      if (id == null) return true;
      await run(() async {
        s.selected['portfolio_owner'] = s.selected['person']!;
        s.data.remove('portfolios');
        s.changed('portfolios');
        await s.go('PRT-01');
      });
      return true;
    }
    if (label == 'Curriculum Vitae' || n.values['action'] == 'view-cv') {
      await openCv(userId: s.selected['person']?['id']);
      return true;
    }
    if (label.contains('linkedin.com/') || n.baseId == '2481:8735') {
      await openLink(s.selected['person']?['linkedin_url']);
      return true;
    }
    return false;
  }

  @override
  Future<void> chat() async {
    final person = s.selected['person'];
    final ref = s.selected['referral'];
    final id = s.screen == 'JOB-06' ? (ref?['alumni_id']) : (person?['id']);
    if (id == null) {
      toast('Pilih penerima pesan terlebih dahulu.');
      return;
    }
    try {
      final greeting = s.screen == 'DIR-10'
          ? (person?['_sample_greeting'] as String?)
          : null;
      final chatRepo = greeting == null ? s.repo : s.sampleInteractions;
      final conversation = greeting == null
          ? await chatRepo.conversation(id)
          : 'sample:$id';
      if (greeting != null) {
        chatRepo.local.putIfAbsent('messages', () => []);
        final messages = chatRepo.local['messages']!;
        if (!messages.any((row) => row['conversation_id'] == conversation)) {
          await chatRepo.insert('messages', {
            'conversation_id': conversation,
            'sender_id': id,
            'body': greeting,
          });
        }
      }
      if (!mounted) return;
      final name = str(person?['full_name'], 'Pesan alumni');
      await showModalBottomSheet(
        context: ui,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => ChatPanel(
          repo: chatRepo,
          conversation: conversation,
          title: greeting == null ? name : '$name · Contoh',
        ),
      );
    } catch (e) {
      toast(AppState.readableError(e));
    }
  }
}

class ChatPanel extends StatefulWidget {
  final KoneksiRepository repo;
  final String conversation, title;
  const ChatPanel({
    super.key,
    required this.repo,
    required this.conversation,
    required this.title,
  });
  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final text = TextEditingController();
  late Stream<List<JsonRow>> messages;
  bool sending = false;
  String? error;
  @override
  void initState() {
    super.initState();
    messages = widget.repo.messages(widget.conversation);
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final body = text.text.trim();
    if (body.isEmpty || sending) return;
    if (body.length > 5000) {
      setState(() => error = 'Maksimal 5.000 karakter.');
      return;
    }
    setState(() => sending = true);
    try {
      await widget.repo.insert('messages', {
        'conversation_id': widget.conversation,
        'sender_id': widget.repo.uid,
        'body': body,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
      if (!mounted) return;
      text.clear();
      {
        setState(() => messages = widget.repo.messages(widget.conversation));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => error = AppState.readableError(e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<JsonRow>>(
              stream: messages,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Pesan tidak dapat dimuat.'));
                }
                final rows = snapshot.data ?? [];
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: rows
                      .map(
                        (r) => Align(
                          alignment: r['sender_id'] == widget.repo.uid
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: r['sender_id'] == widget.repo.uid
                                  ? const Color(0xffbee9ff)
                                  : const Color(0xffedeeef),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(str(r['body'])),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.red)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: text,
                    maxLength: 5000,
                    decoration: const InputDecoration(
                      hintText: 'Tulis pesan…',
                      counterText: '',
                    ),
                    onSubmitted: (_) => send(),
                  ),
                ),
                IconButton(
                  onPressed: sending ? null : send,
                  icon: const Icon(
                    Icons.send_outlined,
                    color: Color(0xff006481),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
