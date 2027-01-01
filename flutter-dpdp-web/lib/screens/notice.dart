import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class NoticeEditorPage extends StatefulWidget {
  const NoticeEditorPage({super.key});
  @override
  State<NoticeEditorPage> createState() => _NoticeEditorPageState();
}

class _NoticeEditorPageState extends State<NoticeEditorPage> {
  late TextEditingController english;
  late TextEditingController hindi;
  bool hi = false;

  @override
  void initState() {
    super.initState();
    final biz = context.read<AppStore>().currentBusiness!;
    if (biz.notices.isEmpty) {
      context.read<AppStore>().saveOnboarding(
            type: biz.type,
            website: biz.website,
            contactName: biz.contactName,
            contactEmail: biz.contactEmail,
            contactPhone: biz.contactPhone,
            languages: biz.languages,
            purposes: biz.purposes,
            dataCollected: biz.dataCollected,
          );
    }
    final current = context.read<AppStore>().currentBusiness!.currentNotice;
    english = TextEditingController(text: current?.english ?? fillNotice(business: biz, version: 1, language: 'en'));
    hindi = TextEditingController(text: current?.hindi ?? fillNotice(business: biz, version: 1, language: 'hi'));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.currentBusiness!;
    return ListView(
      children: [
        DashHeader(
          title: 'Privacy notice',
          subtitle: 'Lawyer-reviewed template family, filled with this business. English and Hindi. Old versions stay.',
          actions: [
            OutlinedButton(onPressed: () => context.go('/p/${biz.slug}/notice'), child: const Text('Open public page')),
          ],
        ),
        Wrap(spacing: 8, children: [
          ChoiceChip(label: const Text('English'), selected: !hi, onSelected: (_) => setState(() => hi = false)),
          ChoiceChip(label: const Text('हिन्दी'), selected: hi, onSelected: (_) => setState(() => hi = true)),
        ]),
        const SizedBox(height: 10),
        TextField(
          controller: hi ? hindi : english,
          maxLines: 18,
          style: TextStyle(height: 1.4, fontFamily: hi ? 'NotoSansDevanagari' : 'NotoSans'),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          OutlinedButton(
            onPressed: () async {
              await store.saveNoticeDraft(english: english.text, hindi: hindi.text);
              final current = store.currentBusiness!.currentNotice!;
              english.text = current.english;
              hindi.text = current.hindi;
            },
            child: const Text('Save draft'),
          ),
          FilledButton(
            onPressed: () async {
              await store.saveNoticeDraft(english: english.text, hindi: hindi.text);
              await store.publishNotice();
            },
            child: const Text('Publish notice'),
          ),
        ]),
        const SizedBox(height: 16),
        const Text('Past versions', style: TextStyle(fontWeight: FontWeight.w700)),
        for (final n in biz.notices.reversed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Version ${n.version}${n.published ? ' · published' : ' · draft'}'),
            subtitle: Text(n.publishedAt == null ? formatWhen(n.createdAt) : 'Published ${formatWhen(n.publishedAt!)}'),
            onTap: () {
              english.text = n.english;
              hindi.text = n.hindi;
              setState(() {});
            },
          ),
      ],
    );
  }
}
