import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int step = 0;
  String type = 'Dental clinic';
  final website = TextEditingController();
  final contactName = TextEditingController();
  final contactEmail = TextEditingController();
  final contactPhone = TextEditingController();
  final data = TextEditingController(text: 'Name, phone number, and email.');
  bool en = true;
  bool hi = true;
  final purposeCtrls = [
    TextEditingController(text: 'Keep customer records'),
    TextEditingController(text: 'Send service updates'),
    TextEditingController(text: 'Send bills and receipts'),
  ];

  @override
  void initState() {
    super.initState();
    final biz = context.read<AppStore>().currentBusiness;
    if (biz != null) {
      website.text = biz.website;
      contactName.text = biz.contactName;
      contactEmail.text = biz.contactEmail;
      contactPhone.text = biz.contactPhone;
      if (biz.type.isNotEmpty) type = biz.type;
    }
  }

  List<String> get purposes =>
      purposeCtrls.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();

  Future<void> _saveAnswers() async {
    await context.read<AppStore>().saveOnboarding(
          type: type,
          website: website.text.trim(),
          contactName: contactName.text.trim(),
          contactEmail: contactEmail.text.trim(),
          contactPhone: contactPhone.text.trim(),
          languages: [if (en) 'en', if (hi) 'hi'],
          purposes: purposes,
          dataCollected: data.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.currentBusiness;
    return Scaffold(
      appBar: AppBar(title: const Text('Set up in a day')),
      bottomNavigationBar: Material(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(children: [
              if (step > 0)
                OutlinedButton(onPressed: () => setState(() => step--), child: const Text('Back')),
              const Spacer(),
              FilledButton(
                onPressed: () async {
                  if (step == 0 || step == 1) {
                    await _saveAnswers();
                    setState(() => step++);
                  } else if (step == 2) {
                    await store.publishNotice();
                    setState(() => step++);
                  } else {
                    await store.finishOnboarding();
                    if (context.mounted) context.go('/app');
                  }
                },
                child: Text(step == 3 ? 'Go to home' : 'Continue'),
              ),
            ]),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PageWidth(
            max: 720,
            child: SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Step ${step + 1} of 4', style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 8),
                if (step == 0) ...[
                  const Text('Tell us about the business', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    items: const [
                      'Dental clinic',
                      'Clinic',
                      'Shop',
                      'Coaching institute',
                      'D2C brand',
                      'Agency',
                      'Other small business',
                    ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (v) => setState(() => type = v ?? type),
                    decoration: const InputDecoration(labelText: 'Business type'),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: website, decoration: const InputDecoration(labelText: 'Website')),
                  const SizedBox(height: 10),
                  TextField(controller: contactName, decoration: const InputDecoration(labelText: 'Contact person')),
                  const SizedBox(height: 10),
                  TextField(controller: contactEmail, decoration: const InputDecoration(labelText: 'Contact email')),
                  const SizedBox(height: 10),
                  TextField(controller: contactPhone, decoration: const InputDecoration(labelText: 'Contact phone')),
                ],
                if (step == 1) ...[
                  const Text('What data you use, and why', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  TextField(controller: data, maxLines: 3, decoration: const InputDecoration(labelText: 'Customer data you collect')),
                  const SizedBox(height: 10),
                  for (var i = 0; i < purposeCtrls.length; i++) ...[
                    TextField(controller: purposeCtrls[i], decoration: InputDecoration(labelText: 'Purpose ${i + 1}')),
                    const SizedBox(height: 8),
                  ],
                  CheckboxListTile(
                    value: en,
                    onChanged: (v) => setState(() => en = v ?? true),
                    title: const Text('English notice'),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  CheckboxListTile(
                    value: hi,
                    onChanged: (v) => setState(() => hi = v ?? true),
                    title: const Text('Hindi notice'),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
                if (step == 2) ...[
                  const Text('Review and publish the notice', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Text('The template is filled with your details. Read it, then publish. You can edit later.',
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 12),
                  Text(biz?.currentNotice?.english ?? 'Save the previous steps to fill the notice.',
                      style: const TextStyle(height: 1.4)),
                  const Divider(height: 28),
                  Text(biz?.currentNotice?.hindi ?? '', style: const TextStyle(height: 1.45, fontFamily: 'NotoSansDevanagari')),
                ],
                if (step == 3) ...[
                  const Text('Copy the consent snippet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Text('Paste this on your website, like a chat widget. Then open the demo site to see the banner.',
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 12),
                  SelectableText(biz == null ? '' : store.snippetFor(biz)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    FilledButton(
                      onPressed: biz == null
                          ? null
                          : () async {
                              await store.markWidgetCopied();
                            },
                      child: const Text('Mark snippet copied'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/demo'),
                      child: const Text('Preview demo site'),
                    ),
                  ]),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
