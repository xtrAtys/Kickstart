import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import 'app_card.dart';

class ErrorCard extends StatelessWidget {
  const ErrorCard({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        Text(
          AppStrings.loadErrorTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.loadErrorBody,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: onRetry, child: Text(AppStrings.retry)),
      ],
    ),
  );
}
