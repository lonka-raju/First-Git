import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});
  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  final person = TextEditingController();
  final contact = TextEditingController();
  final details = TextEditingController();
  String type = 'delete';
  String source = 'reception · phone';

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.currentBusiness!;
    final rows = store.requestsFor(biz.id);
    for (final r in rows.where((r) => r.isOpen && r.dueAt.difference(DateTime.now()).inDays <= 7)) {
      store.queueReminder(r);
    }
    return ListView(
      children: [
        const DashHeader(
          title: 'Request inbox',
          subtitle: 'Delete and correct requests. Due dates use a 30-day working window in this demo. Exact legal clocks belong in the lawyer-reviewed template.',
        ),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Log a request that came by phone, email, or WhatsApp', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(controller: person, decoration: const InputDecoration(labelText: 'Person')),
            const SizedBox(height: 8),
            TextField(controller: contact, decoration: const InputDecoration(labelText: 'Phone or email')),
            const SizedBox(height: 8),
            TextField(controller: details, decoration: const InputDecoration(labelText: 'What they asked'), maxLines: 2),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: type,
              items: const [
                DropdownMenuItem(value: 'delete', child: Text('Delete')),
                DropdownMenuItem(value: 'correct', child: Text('Correct')),
              ],
              onChanged: (v) => setState(() => type = v ?? type),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: source,
              items: const [
                DropdownMenuItem(value: 'reception · phone', child: Text('Phone')),
                DropdownMenuItem(value: 'reception · email', child: Text('Email')),
                DropdownMenuItem(value: 'reception · WhatsApp', child: Text('WhatsApp')),
              ],
              onChanged: (v) => setState(() => source = v ?? source),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () async {
                if (person.text.trim().isEmpty) return;
                await store.addRequest(
                  businessId: biz.id,
                  type: type,
                  source: source,
                  person: person.text.trim(),
                  contact: contact.text.trim(),
                  details: details.text.trim(),
                );
                person.clear();
                contact.clear();
                details.clear();
              },
              child: const Text('Add to inbox'),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty) const EmptyHint(text: 'No requests yet. Share the public form or log one from reception.'),
        for (final r in rows)
          Card(
            child: ListTile(
              title: Text('${r.reference} · ${r.type} · ${r.person}'),
              subtitle: Text('${r.status} · due ${formatWhen(r.dueAt)} · ${r.source}'),
              trailing: StatusChip(label: r.isOpen ? (r.dueAt.isBefore(DateTime.now()) ? 'Overdue' : 'Open') : 'Closed', ok: !r.isOpen),
              onTap: () => context.go('/app/requests/${r.id}'),
            ),
          ),
      ],
    );
  }
}

class RequestDetailPage extends StatefulWidget {
  const RequestDetailPage({super.key, required this.id});
  final String id;
  @override
  State<RequestDetailPage> createState() => _RequestDetailPageState();
}

class _RequestDetailPageState extends State<RequestDetailPage> {
  late TextEditingController identity;
  late TextEditingController action;

  @override
  void initState() {
    super.initState();
    final req = context.read<AppStore>().requestById(widget.id);
    identity = TextEditingController(text: req?.identityNote ?? '');
    action = TextEditingController(text: req?.actionTaken ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final req = store.requestById(widget.id);
    if (req == null) return const Text('Request not found.');
    return ListView(
      children: [
        DashHeader(title: req.reference, subtitle: '${req.type} request from ${req.person}'),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Contact: ${req.contact}'),
            Text('Source: ${req.source}'),
            Text('Opened: ${formatWhen(req.createdAt)}'),
            Text('Due: ${formatWhen(req.dueAt)}'),
            const SizedBox(height: 8),
            Text(req.details),
            const Divider(),
            CheckboxListTile(
              value: req.identityChecked,
              onChanged: req.isOpen
                  ? (v) async {
                      req.identityChecked = v ?? false;
                      req.status = req.identityChecked ? 'working' : 'open';
                      await store.updateRequest(req);
                    }
                  : null,
              title: const Text('Identity checked'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            TextField(controller: identity, decoration: const InputDecoration(labelText: 'How identity was checked')),
            const SizedBox(height: 8),
            TextField(controller: action, maxLines: 3, decoration: const InputDecoration(labelText: 'What was done in your own systems')),
            const SizedBox(height: 8),
            if (req.isOpen)
              FilledButton(
                onPressed: () async {
                  req.identityNote = identity.text.trim();
                  await store.closeRequest(req, action.text.trim());
                  if (context.mounted) context.go('/app/requests');
                },
                child: const Text('Record action and close'),
              ),
            if (!req.isOpen) Text('Closed ${req.closedAt == null ? '' : formatWhen(req.closedAt!)} · ${req.actionTaken}'),
            const SizedBox(height: 12),
            const Text('Reminders stored on this device', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final line in req.reminders) Text(line, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ]),
        ),
      ],
    );
  }
}
