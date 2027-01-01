import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../js_bridge.dart';
import '../pdf_report.dart';
import '../store.dart';
import '../widgets.dart';
import '../theme.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.currentBusiness!;
    final score = store.scoreFor(biz);
    final reqs = store.requestsFor(biz.id);
    return ListView(
      children: [
        DashHeader(
          title: 'Compliance report',
          subtitle: 'Generate a PDF scorecard. Past reports stay here with their dates.',
          actions: [
            FilledButton(
              onPressed: () async {
                final bytes = await buildScorecardPdf(store, biz);
                await store.saveReport(
                  score: score,
                  summary:
                      'Notice ${biz.noticePublished ? 'published' : 'draft'}. Vault ${store.consentsFor(biz.id).length}. Open requests ${reqs.where((r) => r.isOpen).length}.',
                );
                downloadBytes('${biz.slug}-scorecard.pdf', bytes, 'application/pdf');
              },
              child: const Text('Generate PDF'),
            ),
          ],
        ),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Score $score / 100', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.teal)),
            const SizedBox(height: 8),
            Text('Notice published: ${biz.noticePublished ? 'yes' : 'no'}'),
            Text('Widget live: ${store.widgetDetected(biz) || biz.widgetCopied ? 'yes' : 'not yet'}'),
            Text('Vault records: ${store.consentsFor(biz.id).length}'),
            Text('Open requests: ${reqs.where((r) => r.isOpen).length} · closed: ${reqs.where((r) => !r.isOpen).length}'),
            Text('Breach plan: ${biz.breachDoneCount} / ${biz.breachChecklist.length}'),
          ]),
        ),
        const SizedBox(height: 12),
        const Text('Past reports', style: TextStyle(fontWeight: FontWeight.w700)),
        if (biz.reports.isEmpty) const EmptyHint(text: 'No reports yet.'),
        for (final r in biz.reports)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Score ${r.score} · ${formatWhen(r.createdAt)}'),
            subtitle: Text(r.summary),
          ),
      ],
    );
  }
}
