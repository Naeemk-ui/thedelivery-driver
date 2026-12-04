import 'package:flutter/material.dart';

class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.16)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          )),
    );
  }
}

class TripStop extends StatelessWidget {
  const TripStop(
      {super.key,
      required this.icon,
      required this.label,
      required this.title,
      this.address});
  final IconData icon;
  final String label;
  final String title;
  final String? address;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 20, color: theme.primaryColor)),
      const SizedBox(width: 12),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        if (address?.isNotEmpty == true && address != title)
          Text(address!,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ])),
    ]);
  }
}

class TripStatus extends StatelessWidget {
  const TripStatus(
      {super.key, required this.label, required this.icon, this.color});
  final String label;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = color ?? theme.primaryColor;
    return DecoratedBox(
        decoration: BoxDecoration(
            color: ink.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8)),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Wrap(
                spacing: 5,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(icon, size: 15, color: ink),
                  Text(label,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: ink, fontWeight: FontWeight.w700)),
                ])));
  }
}

class TripEmptyState extends StatelessWidget {
  const TripEmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.message});
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
        padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
        child: Column(children: [
          DecoratedBox(
              decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18)),
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Icon(icon, size: 34, color: theme.primaryColor))),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          Text(message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ]));
  }
}
