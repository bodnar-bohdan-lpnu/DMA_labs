import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/action_item.dart';
import '../../state/auth_controller.dart';
import '../../state/planter_controller.dart';
import '../../state/flash_controller.dart';
import 'action_dialog.dart';
import 'home_view.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const String route = '/home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planter = ref.watch(planterProvider);
    final planterCtrl = ref.read(planterProvider.notifier);
    final auth = ref.watch(authControllerProvider);
    final flashCtrl = ref.read(flashControllerProvider.notifier);

    if (planter.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return HomeView(
      user: auth.user,
      online: planter.online,
      reading: planter.reading,
      actions: planter.history,
      onWater: () => planterCtrl.water(),
      onAddNote: () => _handleNote(context, planterCtrl),
      onEdit: (item) => _handleNote(context, planterCtrl, existing: item),
      onDelete: (item) => planterCtrl.deleteNote(item.id),
      onFlashToggle: () async {
        final ok = await flashCtrl.toggle();
        if (!context.mounted) return;
        if (!ok) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Ліхтар недоступний')));
        }
      },
    );
  }
}

Future<void> _handleNote(
  BuildContext context,
  PlanterController controller, {
  ActionItem? existing,
}) async {
  final result = await showActionDialog(context, existing: existing);
  if (result == null) return;
  if (existing != null) {
    await controller.editNote(result);
  } else {
    await controller.addNote(result.title, result.note);
  }
}
