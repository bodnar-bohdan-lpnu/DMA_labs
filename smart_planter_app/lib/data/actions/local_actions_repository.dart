import '../../models/action_item.dart';
import '../storage/key_value_storage.dart';
import 'actions_repository.dart';

class LocalActionsRepository implements ActionsRepository {
  LocalActionsRepository(this.storage);

  final KeyValueStorage storage;

  @override
  Future<List<ActionItem>> fetchActions() async {
    final raw = await storage.read(PreferencesStorage.actionsKey);
    if (raw == null) return [];
    return ActionItem.decodeList(raw);
  }

  @override
  Future<void> saveActions(List<ActionItem> items) async {
    await storage.write(
      PreferencesStorage.actionsKey,
      ActionItem.encodeList(items),
    );
  }
}
