part of 'story_detail_bloc.dart';

sealed class StoryDetailEvent extends Equatable {
  const StoryDetailEvent();
  @override
  List<Object?> get props => const [];
}

class StoryDetailRequested extends StoryDetailEvent {
  const StoryDetailRequested();
}

class StoryDetailUserPromptChanged extends StoryDetailEvent {
  const StoryDetailUserPromptChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class StoryDetailFinishPromptChanged extends StoryDetailEvent {
  const StoryDetailFinishPromptChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class StoryDetailFinishInputToggled extends StoryDetailEvent {
  const StoryDetailFinishInputToggled();
}

class StoryDetailGenerateRequested extends StoryDetailEvent {
  const StoryDetailGenerateRequested();
}

class StoryDetailChoiceSelected extends StoryDetailEvent {
  const StoryDetailChoiceSelected(this.choice);
  final String choice;
  @override
  List<Object?> get props => [choice];
}

class StoryDetailFinishRequested extends StoryDetailEvent {
  const StoryDetailFinishRequested();
}

class StoryDetailPagePrevious extends StoryDetailEvent {
  const StoryDetailPagePrevious();
}

class StoryDetailPageNext extends StoryDetailEvent {
  const StoryDetailPageNext();
}
