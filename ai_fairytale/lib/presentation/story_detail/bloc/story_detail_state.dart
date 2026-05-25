part of 'story_detail_bloc.dart';

class StoryDetailState extends Equatable {
  const StoryDetailState({
    this.chapters = const [],
    this.storyStatus,
    this.isLoading = false,
    this.errorMessage,
    this.currentPage = 0,
    this.userPrompt = '',
    this.finishPrompt = '',
    this.isGenerating = false,
    this.showFinishInput = false,
  });

  final List<ChapterResponse> chapters;
  final String? storyStatus;
  final bool isLoading;
  final String? errorMessage;

  final int currentPage;
  final String userPrompt;
  final String finishPrompt;
  final bool isGenerating;
  final bool showFinishInput;

  bool get isCompleted => storyStatus == 'COMPLETED';
  bool get isLastPage =>
      chapters.isNotEmpty && currentPage == chapters.length - 1;
  ChapterResponse? get currentChapter =>
      (chapters.isEmpty || currentPage >= chapters.length)
          ? null
          : chapters[currentPage];

  StoryDetailState copyWith({
    List<ChapterResponse>? chapters,
    String? storyStatus,
    bool clearStoryStatus = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    int? currentPage,
    String? userPrompt,
    String? finishPrompt,
    bool? isGenerating,
    bool? showFinishInput,
  }) {
    return StoryDetailState(
      chapters: chapters ?? this.chapters,
      storyStatus:
          clearStoryStatus ? null : (storyStatus ?? this.storyStatus),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      currentPage: currentPage ?? this.currentPage,
      userPrompt: userPrompt ?? this.userPrompt,
      finishPrompt: finishPrompt ?? this.finishPrompt,
      isGenerating: isGenerating ?? this.isGenerating,
      showFinishInput: showFinishInput ?? this.showFinishInput,
    );
  }

  @override
  List<Object?> get props => [
    chapters,
    storyStatus,
    isLoading,
    errorMessage,
    currentPage,
    userPrompt,
    finishPrompt,
    isGenerating,
    showFinishInput,
  ];
}
