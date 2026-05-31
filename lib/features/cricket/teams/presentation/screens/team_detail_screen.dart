import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';

class TeamDetailScreen extends StatelessWidget {
  final String teamId;
  const TeamDetailScreen({super.key, required this.teamId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Team')),
      body: Center(
        child: Text(
          'Team details coming soon',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
