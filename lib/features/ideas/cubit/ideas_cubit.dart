import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/idea_model.dart';
import '../../../data/repositories/idea_repository.dart';
import 'ideas_state.dart';

class IdeasCubit extends Cubit<IdeasState> {
  final IdeaRepository _repo;

  IdeasCubit(this._repo) : super(IdeasState.initial()) {
    loadIdeas();
  }

  void loadIdeas() {
    final ideas = _repo.getAllIdeas();
    emit(state.copyWith(
      ideas: ideas,
      filteredIdeas: ideas,
      searchQuery: '',
      isLoading: false,
    ));
  }

  void search(String query) {
    final trimmed = query.trim().toLowerCase();
    final filtered = state.ideas.where((idea) {
      if (trimmed.isEmpty) return true;
      return idea.title.toLowerCase().contains(trimmed) ||
          idea.body.toLowerCase().contains(trimmed);
    }).toList();
    emit(state.copyWith(filteredIdeas: filtered, searchQuery: trimmed));
  }

  Future<void> deleteIdea(String id) async {
    await _repo.delete(id);
    loadIdeas();
  }

  Future<void> saveIdea(IdeaModel idea) async {
    await _repo.save(idea);
    loadIdeas();
  }
}
