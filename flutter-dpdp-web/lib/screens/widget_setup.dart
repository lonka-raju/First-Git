import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../js_bridge.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class WidgetSetupPage extends StatefulWidget {
  const WidgetSetupPage({super.key});
  @override
  State<WidgetSetupPage> createState() => _WidgetSetupPageState();
}

class _WidgetSetupPageState extends State<WidgetSetupPage> {
  bool previewHi = false;
  final chosen = <String>{};

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.currentBusiness!;
    if (chosen.isEmpty) chosen.addAll(biz.purposes);
    final snippet = store.snippetFor(biz);
    return ListView(
      children: [
        const DashHeader(
          title: 'Widget setup',
          subtitle: 'Copy one JavaScript snippet, preview the banner, and check if the snippet has been seen.',
        ),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Snippet', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SelectableText(snippet),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: snippet));
                  await store.markWidgetCopied();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Snippet copied')));
                  }
                },
                child: const Text('Copy snippet'),
              ),
              OutlinedButton(
                onPressed: () => openUrl('${originBase()}/demo-site.html?business=${biz.slug}'),
                child: const Text('Open live demo site'),
              ),
            ]),
            const SizedBox(height: 10),
            StatusChip(
              label: store.widgetDetected(biz)
                  ? 'Snippet detected'
                  : 'Snippet not detected yet. Open the demo site or paste it on a page that loads consent.js.',
              ok: store.widgetDetected(biz),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Banner preview', style: TextStyle(fontWeight: FontWeight.w700))),
              TextButton(
                onPressed: () => setState(() => previewHi = !previewHi),
                child: Text(previewHi ? 'English' : 'हिन्दी'),
              ),
            ]),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  previewHi
                      ? 'हम व्यक्तिगत डेटा केवल आपकी अनुमति से उपयोग करते हैं'
                      : 'We use personal data only with your permission',
                  style: TextStyle(fontWeight: FontWeight.w700, fontFamily: previewHi ? 'NotoSansDevanagari' : 'NotoSans'),
                ),
                const SizedBox(height: 6),
                Text(
                  previewHi ? 'जिन कामों की अनुमति देनी है, उन्हें चुनें।' : 'Choose the purposes you allow. You can withdraw later.',
                  style: TextStyle(color: AppColors.muted, fontFamily: previewHi ? 'NotoSansDevanagari' : 'NotoSans'),
                ),
                for (final p in biz.purposes)
                  CheckboxListTile(
                    dense: true,
                    value: chosen.contains(p),
                    onChanged: (v) => setState(() {
                      if (v == true) {
                        chosen.add(p);
                      } else {
                        chosen.remove(p);
                      }
                    }),
                    title: Text(p),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                Wrap(spacing: 8, children: [
                  FilledButton(
                    onPressed: () async {
                      await store.addConsent(
                        businessId: biz.id,
                        person: 'Preview visitor',
                        contact: '',
                        action: 'accept',
                        purposes: biz.purposes,
                        source: 'preview',
                      );
                    },
                    child: Text(previewHi ? 'सभी स्वीकार करें' : 'Accept all'),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await store.addConsent(
                        businessId: biz.id,
                        person: 'Preview visitor',
                        contact: '',
                        action: chosen.isEmpty ? 'reject' : 'choose',
                        purposes: chosen.toList(),
                        source: 'preview',
                      );
                    },
                    child: Text(previewHi ? 'पसंद सहेजें' : 'Save choices'),
                  ),
                  TextButton(onPressed: () => context.go('/p/${biz.slug}/notice'), child: Text(previewHi ? 'गोपनीयता सूचना' : 'Privacy notice')),
                ]),
              ]),
            ),
            const SizedBox(height: 8),
            Text('Languages on the snippet: ${biz.languages.join(', ')}', style: const TextStyle(color: AppColors.muted)),
            Text('Hosted script: ${originBase()}/consent.js', style: const TextStyle(color: AppColors.muted)),
          ]),
        ),
      ],
    );
  }
}
