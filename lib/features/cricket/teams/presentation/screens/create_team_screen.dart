import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/crex_button.dart';
import '../../../../shared/widgets/crex_text_field.dart';

class CreateTeamScreen extends HookWidget {
  const CreateTeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nameCtrl = useTextEditingController();
    final isLoading = useState(false);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Team')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CrexTextField(label: 'Team Name', controller: nameCtrl, prefixIcon: Icons.group_rounded),
          const SizedBox(height: 40),
          CrexButton(
            label: 'Create Team',
            isLoading: isLoading.value,
            onPressed: () async {
              isLoading.value = true;
              await Future.delayed(const Duration(seconds: 1));
              isLoading.value = false;
              if (context.mounted) context.pop();
            },
          ),
        ]),
      ),
    );
  }
}
