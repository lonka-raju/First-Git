import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController name;
  late TextEditingController website;
  late TextEditingController contactName;
  late TextEditingController contactEmail;
  late TextEditingController contactPhone;
  late TextEditingController notification;
  final staffEmail = TextEditingController();
  final staffPassword = TextEditingController();
  String? staffError;
  String? saved;

  @override
  void initState() {
    super.initState();
    final biz = context.read<AppStore>().currentBusiness!;
    name = TextEditingController(text: biz.name);
    website = TextEditingController(text: biz.website);
    contactName = TextEditingController(text: biz.contactName);
    contactEmail = TextEditingController(text: biz.contactEmail);
    contactPhone = TextEditingController(text: biz.contactPhone);
    notification = TextEditingController(text: biz.notificationEmail);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.currentBusiness!;
    final staff = store.users.where((u) => u.businessId == biz.id).toList();
    return ListView(
      children: [
        const DashHeader(title: 'Settings', subtitle: 'Business profile, staff logins, and the notification email.'),
        SectionCard(
          child: Column(children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Business name')),
            const SizedBox(height: 8),
            TextField(controller: website, decoration: const InputDecoration(labelText: 'Website')),
            const SizedBox(height: 8),
            TextField(controller: contactName, decoration: const InputDecoration(labelText: 'Contact person')),
            const SizedBox(height: 8),
            TextField(controller: contactEmail, decoration: const InputDecoration(labelText: 'Contact email')),
            const SizedBox(height: 8),
            TextField(controller: contactPhone, decoration: const InputDecoration(labelText: 'Contact phone')),
            const SizedBox(height: 8),
            TextField(controller: notification, decoration: const InputDecoration(labelText: 'Notification email')),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () async {
                  await store.saveSettings(
                    name: name.text.trim(),
                    website: website.text.trim(),
                    contactName: contactName.text.trim(),
                    contactEmail: contactEmail.text.trim(),
                    contactPhone: contactPhone.text.trim(),
                    notificationEmail: notification.text.trim(),
                  );
                  setState(() => saved = 'Saved on this device.');
                },
                child: const Text('Save profile'),
              ),
            ),
            if (saved != null) Align(alignment: Alignment.centerLeft, child: Text(saved!, style: const TextStyle(color: AppColors.good))),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Staff logins', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final u in staff) ListTile(contentPadding: EdgeInsets.zero, title: Text(u.email), subtitle: Text(u.role)),
            if (store.currentUser?.role == 'owner') ...[
              TextField(controller: staffEmail, decoration: const InputDecoration(labelText: 'Staff email')),
              const SizedBox(height: 8),
              TextField(controller: staffPassword, decoration: const InputDecoration(labelText: 'Staff password'), obscureText: true),
              if (staffError != null) Text(staffError!, style: const TextStyle(color: AppColors.bad)),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  final err = await store.addStaff(staffEmail.text, staffPassword.text);
                  setState(() => staffError = err);
                  if (err == null) {
                    staffEmail.clear();
                    staffPassword.clear();
                  }
                },
                child: const Text('Add staff login'),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        if (biz.slug == 'bright-smiles-dental')
          OutlinedButton(
            onPressed: () => store.resetDemo(),
            child: const Text('Reset sample clinic data'),
          ),
        const SizedBox(height: 8),
        const Text('This version keeps data in the browser. There is no database, email sender, or payment provider.',
            style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 8),
        const Text('© 2027 Lonka. Original app code and icons. Fonts and Flutter packages keep their own licenses.',
            style: TextStyle(color: AppColors.muted, fontSize: 13)),
      ],
    );
  }
}
