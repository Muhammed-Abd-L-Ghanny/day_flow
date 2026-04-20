import 'package:hive_flutter/hive_flutter.dart';
import '../models/idea_model.dart';

class IdeaRepository {
  Box<IdeaModel> get _box => Hive.box<IdeaModel>('ideas');

  List<IdeaModel> getAllIdeas() {
    final ideas = _box.values.toList();
    ideas.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return ideas;
  }

  IdeaModel? getById(String id) => _box.get(id);

  Future<void> save(IdeaModel idea) async {
    await _box.put(idea.id, idea);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> deleteAll() async {
    await _box.clear();
  }
}
