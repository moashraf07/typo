import 'package:flutter/material.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';

class NoProjectsWidget extends StatelessWidget {
  const NoProjectsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(context.tr('no_projects')),
    );
  }
}

class ViewAllButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ViewAllButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        context.tr('view_all'),
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String titleKey;

  const SectionTitle({super.key, required this.titleKey});

  @override
  Widget build(BuildContext context) {
    return Text(
      context.tr(titleKey),
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}