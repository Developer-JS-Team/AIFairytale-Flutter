part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => const [];
}

class HomeStoriesRequested extends HomeEvent {
  const HomeStoriesRequested();
}

class HomeCreateSheetToggled extends HomeEvent {
  const HomeCreateSheetToggled(this.show);
  final bool show;
  @override
  List<Object?> get props => [show];
}

class HomeNewTitleChanged extends HomeEvent {
  const HomeNewTitleChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class HomeNewDescriptionChanged extends HomeEvent {
  const HomeNewDescriptionChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class HomeNewMaxChaptersChanged extends HomeEvent {
  const HomeNewMaxChaptersChanged(this.value);
  final int value;
  @override
  List<Object?> get props => [value];
}

class HomeCreateSubmitted extends HomeEvent {
  const HomeCreateSubmitted();
}

class HomeEditStarted extends HomeEvent {
  const HomeEditStarted(this.story);
  final StoryResponse story;
  @override
  List<Object?> get props => [story];
}

class HomeEditCancelled extends HomeEvent {
  const HomeEditCancelled();
}

class HomeEditTitleChanged extends HomeEvent {
  const HomeEditTitleChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class HomeEditDescriptionChanged extends HomeEvent {
  const HomeEditDescriptionChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class HomeEditSubmitted extends HomeEvent {
  const HomeEditSubmitted();
}

class HomeDeleteRequested extends HomeEvent {
  const HomeDeleteRequested(this.story);
  final StoryResponse story;
  @override
  List<Object?> get props => [story];
}

class HomeDeleteConfirmed extends HomeEvent {
  const HomeDeleteConfirmed();
}

class HomeDeleteCancelled extends HomeEvent {
  const HomeDeleteCancelled();
}

class HomeThumbnailChangeRequested extends HomeEvent {
  const HomeThumbnailChangeRequested({
    required this.storyId,
    this.chapterImageUrl,
    this.filePath,
  }) : assert(
         chapterImageUrl != null || filePath != null,
         'chapterImageUrl 또는 filePath 중 하나는 필수입니다.',
       );
  final int storyId;
  final String? chapterImageUrl;
  final String? filePath;
  @override
  List<Object?> get props => [storyId, chapterImageUrl, filePath];
}
