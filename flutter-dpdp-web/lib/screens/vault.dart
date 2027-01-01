import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../js_bridge.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class VaultPage extends StatefulWidget {
  const VaultPage({super.key});
  @override
  State<VaultPage> createState() => _VaultPageState();
}

class _VaultPageState extends State<VaultPage> {
  String query = '';
  final person = TextEditingController();
  final contact = TextEditingController();
  String action = 'accept';

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    store.importWidgetEvents();
    final biz = store.currentBusiness!;
    final rows = store.consentsFor(biz.id).where((c) {
      final q = query.toLowerCase();
      return q.isEmpty ||
          c.person.toLowerCase().contains(q) ||
          c.contact.toLowerCase().contains(q) ||
          c.action.contains(q);
    }).toList();

    return ListView(
      children: [
        DashHeader(
          title: 'Consent vault',
          subtitle: 'Proof of who said yes or no, when, for which purpose, against which notice version.',
          actions: [
            OutlinedButton(
              onPressed: () {
                downloadText('${biz.slug}-vault.csv', store.vaultCsv(biz), 'text/csv');
              },
              child: const Text('Export for auditor'),
            ),
          ],
        ),
        TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search person, contact, or action'),
          onChanged: (v) => setState(() => query = v),
        ),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Add a reception record', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(controller: person, decoration: const InputDecoration(labelText: 'Person')),
            const SizedBox(height: 8),
            TextField(controller: contact, decoration: const InputDecoration(labelText: 'Phone or email')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: action,
              items: const [
                DropdownMenuItem(value: 'accept', child: Text('Accepted')),
                DropdownMenuItem(value: 'reject', child: Text('Rejected')),
                DropdownMenuItem(value: 'withdraw', child: Text('Withdrew')),
              ],
              onChanged: (v) => setState(() => action = v ?? 'accept'),
              decoration: const InputDecoration(labelText: 'Choice'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () async {
                if (person.text.trim().isEmpty) return;
                await store.addConsent(
                  businessId: biz.id,
                  person: person.text.trim(),
                  contact: contact.text.trim(),
                  action: action,
                  purposes: action == 'reject' ? [] : biz.purposes,
                  source: 'reception',
                );
                person.clear();
                contact.clear();
              },
              child: const Text('Save consent record'),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty) const EmptyHint(text: 'No matching records.'),
        for (final c in rows)
          Card(
            child: ListTile(
              title: Text('${c.person} · ${actionLabel(c.action)}'),
              subtitle: Text(
                '${c.contact.isEmpty ? 'No contact stored' : c.contact}\n${formatWhen(c.at)} · notice v${c.noticeVersion} · ${c.source}\n${c.purposes.isEmpty ? 'No purposes' : c.purposes.join(', ')}',
              ),
              isThreeLine: true,
            ),
          ),
      ],
    );
  }
}
