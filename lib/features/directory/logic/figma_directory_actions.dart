part of '../../../app/progress/app_view.dart';

mixin DirectoryActions on FigmaActionHost {
  @override
  Future<bool> directoryAction(DesignNode n, String label) async {
    if (s.screen == 'DIR-04' && n.name == 'div.between' && label.isNotEmpty) {
      s.field('keyword', n.values['historyKeyword'] ?? label);
      await s.submitSearch();
      return true;
    }

    if (label == 'Ubah kata kunci') {
      await s.go('DIR-04');
      return true;
    }
    if (label == 'Lihat semua alumni') {
      s.filters.clear();
      s.chosenSkills.clear();
      s.forms['DIR-03'] = {};
      s.dirty.add('directory');
      await s.go('DIR-03');
      return true;
    }
    if (label == 'Coba lagi') {
      await s.go('DIR-03', replace: true);
      return true;
    }
    if (n.name == 'div.input' && s.screen != 'DIR-04') {
      await s.go('DIR-04');
      return true;
    }
    if (n.name == 'div.btn' &&
        (label.isEmpty || label == '2') &&
        ![
          'DIR-07',
          'DIR-08',
          'DIR-02',
          'DIR-10',
          'DIR-01',
        ].contains(s.screen)) {
      await s.go('DIR-07');
      return true;
    }
    if (n.baseId == '2481:8493') {
      await s.go('DIR-07');
      return true;
    }
    if (label == 'Reset' && ['DIR-07', 'DIR-08'].contains(s.screen)) {
      s.resetDirectoryFilters();
      s.update();
      return true;
    }
    if (label.startsWith('Tampilkan ')) {
      s.filters
        ..clear()
        ..addAll(s.forms[s.screen] ?? {});
      s.chosenSkills
        ..clear()
        ..addAll(s.filterSkills);
      s.dirty.add('directory');
      await s.go('DIR-09');
      return true;
    }
    if (s.screen == 'DIR-09' && label == 'Hapus semua filter') {
      s.resetDirectoryFilters();
      await s.refreshDirectory();
      s.update();
      return true;
    }
    if (s.screen == 'DIR-09' && n.name == 'span.chip') {
      final field = n.values['filterField']?.toString();
      final value = n.values['filterValue']?.toString();
      if (field == null || value == null || value.isEmpty) return true;
      if (field == 'skill') {
        s.chosenSkills.remove(value);
        s.filterSkills.remove(value);
      } else {
        s.filters.remove(field);
        s.forms['DIR-07']?.remove(field);
        s.forms['DIR-08']?.remove(field);
      }
      s.dirty.add('directory');
      await s.refreshDirectory();
      s.update();
      return true;
    }
    if (['DIR-07', 'DIR-08'].contains(s.screen) && n.name == 'span.chip') {
      final skill = label.replaceFirst(RegExp(r'^✓\s*'), '').trim();
      if (s.filterSkills.contains(skill)) {
        s.filterSkills.remove(skill);
      } else {
        s.filterSkills.add(skill);
      }
      s.update();
      return true;
    }
    if (label == 'Lihat Portofolio' || label == 'Lihat profil') {
      selectCard(n, 'person');
      await s.go(s.screen == 'DIR-01' ? 'DIR-02' : 'DIR-10');
      return true;
    }
    if (['‹', '›', '1', '2', '3', '…'].contains(label) &&
        s.screen == 'DIR-01') {
      final maxPage = ((s.data['directory'] ?? []).length / 4).ceil().clamp(
        1,
        999,
      );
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
    if (label == 'Lihat semua' || label == 'Project Portfolio') {
      final id = s.selected['person']?['id'];
      if (id == null) return true;
      await run(() async {
        s.selected['portfolio_owner'] = s.selected['person']!;
        s.data['portfolios'] = await s.repo.profileDetails(id, 'portfolios');
        s.changed('portfolios');
        await s.go('PRT-01');
      });
      return true;
    }
    if (label == 'Curriculum Vitae') {
      await openCv(userId: s.selected['person']?['id']);
      return true;
    }
    if (label.contains('linkedin.com/')) {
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
      final conversation = await s.repo.conversation(id);
      if (!mounted) return;
      if (!mounted) return;
      await showModalBottomSheet(
        context: ui,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => ChatPanel(
          repo: s.repo,
          conversation: conversation,
          title: str(person?['full_name'], 'Pesan alumni'),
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
      text.clear();
      {
        setState(() => messages = widget.repo.messages(widget.conversation));
      }
    } catch (e) {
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
