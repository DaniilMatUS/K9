import 'package:flutter/material.dart';
import '../utils/app_constants.dart';

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(AppConstants.statuses[status] ?? status),
      visualDensity: VisualDensity.compact,
    );
  }
}
