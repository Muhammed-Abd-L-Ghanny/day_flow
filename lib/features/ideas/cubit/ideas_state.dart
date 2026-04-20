import 'package:equatable/equatable.dart';
import '../../../data/models/idea_model.dart';

class IdeasState extends Equatable {
  final List<IdeaModel> ideas;
  final List<IdeaModel> filteredIdeas;
  final String searchQuery;
  final bool isLoading;

  const IdeasState({
    required this.ideas,
    required this.filteredIdeas,
    required this.searchQuery,
    required this.isLoading,
  });

  factory IdeasState.initial() => const IdeasState(
        ideas: [],
        filteredIdeas: [],
        searchQuery: '',
        isLoading: true,
      );

  IdeasState copyWith({
    List<IdeaModel>? ideas,
    List<IdeaModel>? filteredIdeas,
    String? searchQuery,
    bool? isLoading,
  }) {
    return IdeasState(
      ideas: ideas ?? this.ideas,
      filteredIdeas: filteredIdeas ?? this.filteredIdeas,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [ideas, filteredIdeas, searchQuery, isLoading];
}
