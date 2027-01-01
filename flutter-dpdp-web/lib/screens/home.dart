import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../js_bridge.dart';
import '../pdf_report.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    store.importWidgetEvents();
    final biz = store.currentBusiness!;
    final consents = store.consentsFor(biz.id);
    final open = store.requestsFor(biz.id).where((r) => r.isOpen).toList();
    final nearest = open.isEmpty ? null : open.first;
    return ListView(
      children: [
        DashHeader(
          title: 'Are we okay?',
          subtitle: '${biz.name} · one glance at setup, consents, requests, and the leak plan.',
          actions: [
            FilledButton(
              onPressed: () async {
                final bytes = await buildScorecardPdf(store, biz);
                await store.saveReport(
                  score: store.scoreFor(biz),
                  summary: 'Notice ${biz.noticePublished ? 'live' : 'draft'}. ${consents.length} vault records.',
                );
                downloadBytes('${biz.slug}-scorecard.pdf', bytes, 'application/pdf');
              },
              child: const Text('Download report'),
            ),
          ],
        ),
        Wrap(spacing: 10, runSpacing: 10, children: [
          StatusChip(label: biz.noticePublished ? 'Notice live' : 'Notice not published', ok: biz.noticePublished),
          StatusChip(label: store.widgetDetected(biz) ? 'Widget detected' : 'Widget not detected yet', ok: store.widgetDetected(biz)),
          StatusChip(label: consents.isEmpty ? 'Vault empty' : 'Vault ready · ${consents.length}', ok: consents.isNotEmpty),
          StatusChip(
            label: biz.breachPlanPresent ? 'Breach plan complete' : 'Breach plan waiting',
            ok: biz.breachPlanPresent,
          ),
        ]),
        const SizedBox(height: 16),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Setup checklist', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            _check('Publish the privacy notice', biz.noticePublished, () => context.go('/app/notice')),
            _check('Copy the widget snippet', biz.widgetCopied, () => context.go('/app/widget')),
            _check('Collect at least one consent', consents.isNotEmpty, () => context.go('/app/vault')),
            _check('Share the request-form link', true, () => context.go('/p/${biz.slug}/request')),
            _check('Finish the breach checklist', biz.breachPlanPresent, () => context.go('/app/breach')),
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 12, runSpacing: 12, children: [
          SizedBox(
            width: 340,
            child: SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Recent consents', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (consents.isEmpty) const EmptyHint(text: 'No consent records yet.'),
                for (final c in consents.take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${c.person} · ${actionLabel(c.action)} · ${formatWhen(c.at)}'),
                  ),
                TextButton(onPressed: () => context.go('/app/vault'), child: const Text('Open vault')),
              ]),
            ),
          ),
          SizedBox(
            width: 340,
            child: SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Open requests', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('${open.length} open'),
                if (nearest != null)
                  Text('Nearest deadline: ${nearest.reference} · ${formatWhen(nearest.dueAt)}'),
                TextButton(onPressed: () => context.go('/app/requests'), child: const Text('Open inbox')),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Public links', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            SelectableText('Notice: ${originBase()}/#/p/${biz.slug}/notice'),
            SelectableText('Request form: ${originBase()}/#/p/${biz.slug}/request'),
            SelectableText('Withdraw: ${originBase()}/#/p/${biz.slug}/withdraw'),
          ]),
        ),
      ],
    );
  }

  Widget _check(String label, bool ok, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(ok ? Icons.check_circle : Icons.radio_button_unchecked, color: ok ? AppColors.good : AppColors.muted),
      title: Text(label),
      onTap: onTap,
    );
  }
}
