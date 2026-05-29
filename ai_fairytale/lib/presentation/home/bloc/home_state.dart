part of 'home_bloc.dart';

class HomeState extends Equatable {
  const HomeState({
    this.stories = const [],
    this.isLoading = false,
    this.errorMessage,
    this.showCreateSheet = false,
    this.newTitle = '',
    this.newDescription = '',
    this.newMaxChapters = 10,
    this.isCreating = false,
    this.showEditSheet = false,
    this.editingStory,
    this.editTitle = '',
    this.editDescription = '',
    this.isEditing = false,
    this.storyToDelete,
    this.uploadingThumbnailStoryIds = const <int>{},
  });

  final List<StoryResponse> stories;
  final bool isLoading;
  final String? errorMessage;

  final bool showCreateSheet;
  final String newTitle;
  final String newDescription;
  final int newMaxChapters;
  final bool isCreating;

  final bool showEditSheet;
  final StoryResponse? editingStory;
  final String editTitle;
  final String editDescription;
  final bool isEditing;

  final StoryResponse? storyToDelete;

  final Set<int> uploadingThumbnailStoryIds;

  bool isUploadingThumbnail(int storyId) =>
      uploadingThumbnailStoryIds.contains(storyId);

  bool get isCreateDisabled =>
      newTitle.isEmpty || newDescription.isEmpty || isCreating;

  bool get isEditDisabled => editTitle.isEmpty || isEditing;

  HomeState copyWith({
    List<StoryResponse>? stories,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? showCreateSheet,
    String? newTitle,
    String? newDescription,
    int? newMaxChapters,
    bool? isCreating,
    bool? showEditSheet,
    StoryResponse? editingStory,
    bool clearEditingStory = false,
    String? editTitle,
    String? editDescription,
    bool? isEditing,
    StoryResponse? storyToDelete,
    bool clearStoryToDelete = false,
    Set<int>? uploadingThumbnailStoryIds,
  }) {
    return HomeState(
      stories: stories ?? this.stories,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      showCreateSheet: showCreateSheet ?? this.showCreateSheet,
      newTitle: newTitle ?? this.newTitle,
      newDescription: newDescription ?? this.newDescription,
      newMaxChapters: newMaxChapters ?? this.newMaxChapters,
      isCreating: isCreating ?? this.isCreating,
      showEditSheet: showEditSheet ?? this.showEditSheet,
      editingStory: clearEditingStory
          ? null
          : (editingStory ?? this.editingStory),
      editTitle: editTitle ?? this.editTitle,
      editDescription: editDescription ?? this.editDescription,
      isEditing: isEditing ?? this.isEditing,
      storyToDelete: clearStoryToDelete
          ? null
          : (storyToDelete ?? this.storyToDelete),
      uploadingThumbnailStoryIds:
          uploadingThumbnailStoryIds ?? this.uploadingThumbnailStoryIds,
    );
  }

  @override
  List<Object?> get props => [
    stories,
    isLoading,
    errorMessage,
    showCreateSheet,
    newTitle,
    newDescription,
    newMaxChapters,
    isCreating,
    showEditSheet,
    editingStory,
    editTitle,
    editDescription,
    isEditing,
    storyToDelete,
    uploadingThumbnailStoryIds,
  ];
}
