import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class BreachPage extends StatefulWidget {
  const BreachPage({super.key});
  @override
  State<BreachPage> createState() => _BreachPageState();
}

class _BreachPageState extends State<BreachPage> {
  final what = TextEditingController();
  final people = TextEditingController(text: '0');
  final informed = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.currentBusiness!;
    return ListView(
      children: [
        const DashHeader(
          title: 'Breach plan',
          subtitle: 'Keep the standing checklist ready. If a leak happens, log it and tick each step with a time. Exact legal clocks belong in the lawyer-reviewed template.',
        ),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Standing checklist · ${biz.breachDoneCount} / ${biz.breachChecklist.length}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            for (final item in biz.breachChecklist)
              CheckboxListTile(
                value: item.done,
                onChanged: (_) => store.tickChecklist(item),
                title: Text(item.title),
                subtitle: Text(item.doneAt == null ? item.hint : '${item.hint}\nTicked ${formatWhen(item.doneAt!)}${item.note.isEmpty ? '' : ' · ${item.note}'}'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Log an incident', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(controller: what, decoration: const InputDecoration(labelText: 'What leaked')),
            const SizedBox(height: 8),
            TextField(controller: people, decoration: const InputDecoration(labelText: 'How many people affected'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: informed, decoration: const InputDecoration(labelText: 'Whom you informed')),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () async {
                if (what.text.trim().isEmpty) return;
                await store.openIncident(
                  whatLeaked: what.text.trim(),
                  foundAt: DateTime.now(),
                  peopleAffected: int.tryParse(people.text.trim()) ?? 0,
                  informed: informed.text.trim(),
                );
                what.clear();
                informed.clear();
              },
              child: const Text('Open incident'),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        if (biz.incidents.isEmpty) const EmptyHint(text: 'No incidents logged. The standing checklist still counts.'),
        for (final inc in biz.incidents)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(inc.whatLeaked, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('Found ${formatWhen(inc.foundAt)} · ${inc.peopleAffected} people · ${inc.closed ? 'closed' : 'open'}'),
                if (inc.informed.isNotEmpty) Text('Informed: ${inc.informed}'),
                for (final step in inc.steps)
                  CheckboxListTile(
                    value: step.done,
                    onChanged: (_) => store.tickIncidentStep(inc, step),
                    title: Text(step.title),
                    subtitle: step.doneAt == null ? null : Text('Ticked ${formatWhen(step.doneAt!)}'),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
              ]),
            ),
          ),
      ],
    );
  }
}
