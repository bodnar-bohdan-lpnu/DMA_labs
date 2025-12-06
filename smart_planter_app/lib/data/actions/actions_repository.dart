import '../../models/action_item.dart';

abstract class ActionsRepository {
  Future<List<ActionItem>> fetchActions();
  Future<void> saveActions(List<ActionItem> items);
}
