import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../store.dart';
import '../theme.dart';

class DashboardShell extends StatelessWidget {
  const DashboardShell({super.key, required this.child});
  final Widget child;

  static const items = [
    ('/app', 'Home', Icons.home_outlined),
    ('/app/vault', 'Consent vault', Icons.inventory_2_outlined),
    ('/app/widget', 'Widget setup', Icons.widgets_outlined),
    ('/app/notice', 'Privacy notice', Icons.article_outlined),
    ('/app/requests', 'Request inbox', Icons.inbox_outlined),
    ('/app/breach', 'Breach plan', Icons.health_and_safety_outlined),
    ('/app/report', 'Compliance report', Icons.picture_as_pdf_outlined),
    ('/app/settings', 'Settings', Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final biz = store.currentBusiness;
    final loc = GoRouterState.of(context).uri.path;
    final wide = MediaQuery.sizeOf(context).width >= 980;

    final nav = ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('DPDP Compliance', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(biz?.name ?? '', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ]),
        ),
        for (final item in items)
          ListTile(
            leading: Icon(item.$3, color: loc == item.$1 ? AppColors.teal : AppColors.muted),
            title: Text(item.$2),
            selected: loc == item.$1 || (item.$1 != '/app' && loc.startsWith(item.$1)),
            onTap: () => context.go(item.$1),
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.public),
          title: const Text('Public notice'),
          onTap: biz == null ? null : () => context.go('/p/${biz.slug}/notice'),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Log out'),
          onTap: () async {
            await store.logOut();
            if (context.mounted) context.go('/');
          },
        ),
      ],
    );

    return Scaffold(
      appBar: wide
          ? null
          : AppBar(
              title: Text(biz?.name ?? 'Dashboard'),
              actions: [
                IconButton(
                  onPressed: () async {
                    await store.logOut();
                    if (context.mounted) context.go('/');
                  },
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
      drawer: wide ? null : Drawer(child: nav),
      body: Row(
        children: [
          if (wide)
            Container(
              width: 250,
              color: Colors.white,
              child: nav,
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
