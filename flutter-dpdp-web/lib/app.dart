import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'screens/breach.dart';
import 'screens/home.dart';
import 'screens/inbox.dart';
import 'screens/marketing.dart';
import 'screens/notice.dart';
import 'screens/onboarding.dart';
import 'screens/public.dart';
import 'screens/report.dart';
import 'screens/settings.dart';
import 'screens/shell.dart';
import 'screens/vault.dart';
import 'screens/widget_setup.dart';
import 'store.dart';
import 'theme.dart';

GoRouter createRouter(AppStore store) {
  return GoRouter(
    refreshListenable: store,
    initialLocation: '/',
    redirect: (context, state) {
      final path = state.uri.path;
      final loggedIn = store.currentUser != null;
      final biz = store.currentBusiness;
      final goingApp = path.startsWith('/app');
      if (goingApp && !loggedIn) return '/login';
      if (goingApp && loggedIn && biz != null && !biz.onboarded && path != '/app/onboarding') {
        return '/app/onboarding';
      }
      if ((path == '/login' || path == '/signup') && loggedIn) {
        return (biz != null && biz.onboarded) ? '/app' : '/app/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const LandingPage()),
      GoRoute(path: '/pricing', builder: (_, __) => const PricingPage()),
      GoRoute(path: '/signup', builder: (_, __) => const AuthPage(signup: true)),
      GoRoute(path: '/login', builder: (_, __) => const AuthPage(signup: false)),
      GoRoute(path: '/demo', builder: (_, __) => const DemoRedirectPage()),
      GoRoute(path: '/p/:slug/notice', builder: (_, state) => PublicNoticePage(slug: state.pathParameters['slug']!)),
      GoRoute(path: '/p/:slug/request', builder: (_, state) => PublicRequestPage(slug: state.pathParameters['slug']!)),
      GoRoute(path: '/p/:slug/withdraw', builder: (_, state) => PublicWithdrawPage(slug: state.pathParameters['slug']!)),
      GoRoute(path: '/app/onboarding', builder: (_, __) => const OnboardingPage()),
      ShellRoute(
        builder: (_, __, child) => DashboardShell(child: child),
        routes: [
          GoRoute(path: '/app', builder: (_, __) => const HomePage()),
          GoRoute(path: '/app/vault', builder: (_, __) => const VaultPage()),
          GoRoute(path: '/app/widget', builder: (_, __) => const WidgetSetupPage()),
          GoRoute(path: '/app/notice', builder: (_, __) => const NoticeEditorPage()),
          GoRoute(path: '/app/requests', builder: (_, __) => const InboxPage()),
          GoRoute(
            path: '/app/requests/:id',
            builder: (_, state) => RequestDetailPage(id: state.pathParameters['id']!),
          ),
          GoRoute(path: '/app/breach', builder: (_, __) => const BreachPage()),
          GoRoute(path: '/app/report', builder: (_, __) => const ReportPage()),
          GoRoute(path: '/app/settings', builder: (_, __) => const SettingsPage()),
        ],
      ),
    ],
  );
}

class DpdpApp extends StatefulWidget {
  const DpdpApp({super.key, required this.store});
  final AppStore store;

  @override
  State<DpdpApp> createState() => _DpdpAppState();
}

class _DpdpAppState extends State<DpdpApp> {
  late final GoRouter router = createRouter(widget.store);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.store,
      child: MaterialApp.router(
        title: 'DPDP Compliance',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        routerConfig: router,
      ),
    );
  }
}
