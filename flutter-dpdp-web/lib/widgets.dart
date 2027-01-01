import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'theme.dart';

class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child, this.max = 1080});
  final Widget child;
  final double max;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: max),
        child: child,
      ),
    );
  }
}

class MarketingBar extends StatelessWidget implements PreferredSizeWidget {
  const MarketingBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      titleSpacing: 20,
      title: InkWell(
        onTap: () => context.go('/'),
        child: const Row(
          children: [
            Icon(Icons.verified_user_outlined, color: AppColors.teal),
            SizedBox(width: 8),
            Text('DPDP Compliance', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => context.go('/pricing'), child: const Text('Pricing')),
        TextButton(onPressed: () => context.go('/login'), child: const Text('Log in')),
        Padding(
          padding: const EdgeInsets.only(right: 16, left: 4),
          child: FilledButton(
            onPressed: () => context.go('/signup'),
            child: const Text('Sign up'),
          ),
        ),
      ],
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding ?? const EdgeInsets.all(18),
        child: child,
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.ok});
  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final color = ok ? AppColors.good : AppColors.warn;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

class EmptyHint extends StatelessWidget {
  const EmptyHint({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(text, style: const TextStyle(color: AppColors.muted)),
    );
  }
}

class DashHeader extends StatelessWidget {
  const DashHeader({super.key, required this.title, this.subtitle, this.actions});
  final String title;
  final String? subtitle;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: const TextStyle(color: AppColors.muted)),
                ],
              ],
            ),
          ),
          ...?actions,
        ],
      ),
    );
  }
}
