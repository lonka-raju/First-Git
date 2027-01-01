import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../js_bridge.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class PublicNoticePage extends StatefulWidget {
  const PublicNoticePage({super.key, required this.slug});
  final String slug;
  @override
  State<PublicNoticePage> createState() => _PublicNoticePageState();
}

class _PublicNoticePageState extends State<PublicNoticePage> {
  bool hindi = false;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.businessBySlug(widget.slug);
    if (biz == null) {
      return const Scaffold(body: Center(child: Text('This notice is not available.')));
    }
    final notice = biz.publishedNotice;
    return Scaffold(
      appBar: AppBar(
        title: Text(biz.name),
        actions: [
          TextButton(onPressed: () => setState(() => hindi = !hindi), child: Text(hindi ? 'English' : 'हिन्दी')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PageWidth(
            max: 760,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(hindi ? 'गोपनीयता सूचना' : 'Privacy notice',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, fontFamily: hindi ? 'NotoSansDevanagari' : 'NotoSans')),
              const SizedBox(height: 8),
              if (notice == null)
                const Text('This business has not published a notice yet.')
              else
                Text(
                  hindi ? notice.hindi : notice.english,
                  style: TextStyle(height: 1.5, fontFamily: hindi ? 'NotoSansDevanagari' : 'NotoSans'),
                ),
              const SizedBox(height: 16),
              Wrap(spacing: 8, children: [
                FilledButton(onPressed: () => context.go('/p/${biz.slug}/request'), child: Text(hindi ? 'डेटा मिटाने या सुधारने के लिए कहें' : 'Ask to delete or correct data')),
                OutlinedButton(onPressed: () => context.go('/p/${biz.slug}/withdraw'), child: Text(hindi ? 'सहमति वापस लें' : 'Withdraw consent')),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

class PublicRequestPage extends StatefulWidget {
  const PublicRequestPage({super.key, required this.slug});
  final String slug;
  @override
  State<PublicRequestPage> createState() => _PublicRequestPageState();
}

class _PublicRequestPageState extends State<PublicRequestPage> {
  final person = TextEditingController();
  final contact = TextEditingController();
  final details = TextEditingController();
  String type = 'delete';
  String? reference;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.businessBySlug(widget.slug);
    if (biz == null) return const Scaffold(body: Center(child: Text('This form is not available.')));
    return Scaffold(
      appBar: AppBar(title: Text('${biz.name} · data request')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PageWidth(
            max: 560,
            child: SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Ask to delete or correct your data', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('You get a reference number. The business sees the request in its inbox.', style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 12),
                if (reference != null)
                  Text('Your reference number is $reference. Keep it if you follow up.', style: const TextStyle(color: AppColors.good, fontWeight: FontWeight.w700))
                else ...[
                  TextField(controller: person, decoration: const InputDecoration(labelText: 'Your name')),
                  const SizedBox(height: 8),
                  TextField(controller: contact, decoration: const InputDecoration(labelText: 'Phone or email')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    items: const [
                      DropdownMenuItem(value: 'delete', child: Text('Delete my data')),
                      DropdownMenuItem(value: 'correct', child: Text('Correct my data')),
                    ],
                    onChanged: (v) => setState(() => type = v ?? type),
                  ),
                  const SizedBox(height: 8),
                  TextField(controller: details, maxLines: 3, decoration: const InputDecoration(labelText: 'What should change')),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      if (person.text.trim().isEmpty || contact.text.trim().isEmpty) return;
                      final req = await store.addRequest(
                        businessId: biz.id,
                        type: type,
                        source: 'public form',
                        person: person.text.trim(),
                        contact: contact.text.trim(),
                        details: details.text.trim(),
                      );
                      setState(() => reference = req.reference);
                    },
                    child: const Text('Send request'),
                  ),
                ],
                TextButton(onPressed: () => context.go('/p/${biz.slug}/notice'), child: const Text('Back to the privacy notice')),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class PublicWithdrawPage extends StatefulWidget {
  const PublicWithdrawPage({super.key, required this.slug});
  final String slug;
  @override
  State<PublicWithdrawPage> createState() => _PublicWithdrawPageState();
}

class _PublicWithdrawPageState extends State<PublicWithdrawPage> {
  final person = TextEditingController();
  final contact = TextEditingController();
  bool done = false;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.businessBySlug(widget.slug);
    if (biz == null) return const Scaffold(body: Center(child: Text('This page is not available.')));
    return Scaffold(
      appBar: AppBar(title: Text('${biz.name} · withdraw consent')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PageWidth(
            max: 520,
            child: SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Withdraw consent', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('Taking back permission is as easy as giving it. The vault records the withdrawal.',
                    style: TextStyle(color: AppColors.muted)),
                const SizedBox(height: 12),
                if (done)
                  const Text('Withdrawal saved.', style: TextStyle(color: AppColors.good, fontWeight: FontWeight.w700))
                else ...[
                  TextField(controller: person, decoration: const InputDecoration(labelText: 'Your name')),
                  const SizedBox(height: 8),
                  TextField(controller: contact, decoration: const InputDecoration(labelText: 'Phone or email')),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      if (person.text.trim().isEmpty) return;
                      await store.addConsent(
                        businessId: biz.id,
                        person: person.text.trim(),
                        contact: contact.text.trim(),
                        action: 'withdraw',
                        purposes: biz.purposes,
                        source: 'notice',
                      );
                      setState(() => done = true);
                    },
                    child: const Text('Withdraw'),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class DemoRedirectPage extends StatelessWidget {
  const DemoRedirectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final slug = GoRouterState.of(context).uri.queryParameters['business'] ??
        context.read<AppStore>().currentBusiness?.slug ??
        'bright-smiles-dental';
    final url = '${originBase()}/demo-site.html?business=$slug';
    return Scaffold(
      appBar: AppBar(title: const Text('Demo website')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: PageWidth(
          max: 640,
          child: SectionCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('The live banner is a JavaScript snippet on a plain HTML page.',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Open the demo site, accept or withdraw, then return to the vault. Refresh the vault if the new record is not there yet.'),
              const SizedBox(height: 12),
              SelectableText(url),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => openUrl(url),
                child: const Text('Open demo site'),
              ),
              TextButton(onPressed: () => context.go('/app/widget'), child: const Text('Back to widget setup')),
            ]),
          ),
        ),
      ),
    );
  }
}
