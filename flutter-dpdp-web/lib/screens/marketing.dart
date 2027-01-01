import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});
  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final email = TextEditingController();
  String? saved;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MarketingBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 48),
        children: [
          PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Follow India’s DPDP rules without a sales call',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, height: 1.15)),
                const SizedBox(height: 12),
                const Text(
                  'A consent box on your website is not enough. You also need a clear notice, stored proof, easy withdrawal, delete requests handled on time, and a plan if data leaks. This app is that machinery. Setup takes a day. Plans sit at ₹2,000–₹5,000 a month.',
                  style: TextStyle(fontSize: 17, color: AppColors.muted, height: 1.45),
                ),
                const SizedBox(height: 20),
                Wrap(spacing: 10, runSpacing: 10, children: [
                  FilledButton(onPressed: () => context.go('/signup'), child: const Text('Start free setup')),
                  OutlinedButton(onPressed: () => context.go('/login'), child: const Text('Open the sample clinic')),
                ]),
                const SizedBox(height: 28),
                Wrap(spacing: 12, runSpacing: 12, children: const [
                  _JobCard('1', 'Collect consent and keep proof', 'Accept, reject, choose purposes, or withdraw. The vault keeps time and notice version.'),
                  _JobCard('2', 'Publish a privacy notice', 'English and Hindi, filled from your business details. Old versions stay on file.'),
                  _JobCard('3', 'Handle delete and correct requests', 'Public form plus reception entry. Each request gets a due date.'),
                  _JobCard('4', 'Prepare for a data leak', 'A standing checklist, then an incident log if something happens.'),
                  _JobCard('5', 'Print a compliance report', 'A PDF scorecard you can share with a large client or an auditor.'),
                ]),
                const SizedBox(height: 28),
                const Text('Who it is for', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('Clinics, shops, coaching institutes, D2C brands, and small agencies. One business per account. Staff can log in. Your own software still holds the customer records. This app tracks the legal job around that work.',
                    style: TextStyle(color: AppColors.muted, height: 1.45)),
                const SizedBox(height: 24),
                SectionCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Get the setup note', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                    const SizedBox(height: 8),
                    const Text('Leave an email. This demo stores it in the browser. No mailing list is contacted.',
                        style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: TextField(controller: email, decoration: const InputDecoration(hintText: 'you@clinic.in'))),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () async {
                          await context.read<AppStore>().captureMarketingEmail(email.text);
                          setState(() => saved = 'Saved on this device.');
                        },
                        child: const Text('Save email'),
                      ),
                    ]),
                    if (saved != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(saved!, style: const TextStyle(color: AppColors.good))),
                  ]),
                ),
                const SizedBox(height: 16),
                const Text('Not legal advice. Exact legal clocks belong in a lawyer-reviewed template. Daily use of this app does not need a lawyer.',
                    style: TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(height: 8),
                const Text('© 2027 Lonka. Original app code and icons.',
                    style: TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard(this.n, this.title, this.body);
  final String n, title, body;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child: SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(n, style: const TextStyle(color: AppColors.saffron, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: AppColors.muted, height: 1.4)),
        ]),
      ),
    );
  }
}

class PricingPage extends StatelessWidget {
  const PricingPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MarketingBar(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PageWidth(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Pricing', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Working prices for a self-serve monthly plan. This demo does not take payment.',
                  style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 20),
              Wrap(spacing: 16, runSpacing: 16, children: [
                SizedBox(
                  width: 340,
                  child: SectionCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Direct plan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
                      const SizedBox(height: 6),
                      const Text('₹2,999 / month', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.teal)),
                      const SizedBox(height: 6),
                      const Text('Inside the ₹2,000–₹5,000 band. One business. Staff login. Notice, widget, vault, inbox, breach plan, and PDF report.',
                          style: TextStyle(color: AppColors.muted, height: 1.4)),
                      const SizedBox(height: 14),
                      FilledButton(onPressed: () => context.go('/signup'), child: const Text('Sign up')),
                    ]),
                  ),
                ),
                SizedBox(
                  width: 340,
                  child: SectionCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Partner plan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
                      const SizedBox(height: 6),
                      const Text('₹20,000 / month', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      const Text('For a CA, CS, or law firm. White-label dashboard comes after the core app. Named here so the price is visible.',
                          style: TextStyle(color: AppColors.muted, height: 1.4)),
                      const SizedBox(height: 14),
                      OutlinedButton(onPressed: () => context.go('/signup'), child: const Text('Start with the direct plan')),
                    ]),
                  ),
                ),
              ]),
              const SizedBox(height: 20),
              const Text('© 2027 Lonka. Original app code and icons.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13)),
            ]),
          ),
        ],
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.signup});
  final bool signup;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final business = TextEditingController();
  String? error;
  bool busy = false;

  Future<void> _submit() async {
    setState(() {
      busy = true;
      error = null;
    });
    final store = context.read<AppStore>();
    final err = widget.signup
        ? await store.signUp(email: email.text, password: password.text, businessName: business.text)
        : await store.logIn(email.text, password.text);
    if (!mounted) return;
    setState(() => busy = false);
    if (err != null) {
      setState(() => error = err);
      return;
    }
    final biz = store.currentBusiness;
    context.go(biz != null && biz.onboarded ? '/app' : '/app/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MarketingBar(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          PageWidth(
            max: 460,
            child: SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.signup ? 'Create your account' : 'Log in',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  widget.signup
                      ? 'Email, password, and business name. No sales call.'
                      : 'Owner or staff. Use the sample clinic if you want to look around first.',
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                if (widget.signup)
                  TextField(controller: business, decoration: const InputDecoration(labelText: 'Business name')),
                if (widget.signup) const SizedBox(height: 10),
                TextField(controller: email, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 10),
                TextField(controller: password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
                if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: AppColors.bad))),
                const SizedBox(height: 14),
                FilledButton(onPressed: busy ? null : _submit, child: Text(widget.signup ? 'Sign up' : 'Log in')),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => context.go(widget.signup ? '/login' : '/signup'),
                  child: Text(widget.signup ? 'Already have an account? Log in' : 'Need an account? Sign up'),
                ),
                if (!widget.signup) ...[
                  const Divider(),
                  const Text('Sample clinic', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const Text('Owner: nisha@brightsmiles.clinic\nStaff: reception@brightsmiles.clinic\nPassword: demo1234',
                      style: TextStyle(color: AppColors.muted, height: 1.4)),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () async {
                      email.text = AppStore.demoOwnerEmail;
                      password.text = AppStore.demoPassword;
                      await _submit();
                    },
                    child: const Text('Log in as Bright Smiles Dental'),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
