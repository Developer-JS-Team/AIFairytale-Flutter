import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/models/chapter_model.dart';
import '../../../data/services/chapter_service.dart';
import '../../../data/services/story_service.dart';

part 'story_detail_event.dart';
part 'story_detail_state.dart';

class StoryDetailBloc extends Bloc<StoryDetailEvent, StoryDetailState> {
  StoryDetailBloc({
    required int storyId,
    required ChapterService chapterService,
    required StoryService storyService,
  }) : _storyId = storyId,
       _chapterService = chapterService,
       _storyService = storyService,
       super(const StoryDetailState()) {
    on<StoryDetailRequested>(_onRequested);
    on<StoryDetailUserPromptChanged>(
      (e, emit) => emit(state.copyWith(userPrompt: e.value)),
    );
    on<StoryDetailFinishPromptChanged>(
      (e, emit) => emit(state.copyWith(finishPrompt: e.value)),
    );
    on<StoryDetailFinishInputToggled>(
      (e, emit) => emit(
        state.copyWith(showFinishInput: !state.showFinishInput),
      ),
    );
    on<StoryDetailGenerateRequested>(_onGenerate);
    on<StoryDetailChoiceSelected>(_onChoice);
    on<StoryDetailFinishRequested>(_onFinish);
    on<StoryDetailPagePrevious>(
      (e, emit) {
        if (state.currentPage > 0) {
          emit(state.copyWith(currentPage: state.currentPage - 1));
        }
      },
    );
    on<StoryDetailPageNext>(
      (e, emit) {
        if (state.currentPage < state.chapters.length - 1) {
          emit(state.copyWith(currentPage: state.currentPage + 1));
        }
      },
    );
    on<StoryDetailChapterUpdateRequested>(_onChapterUpdate);
    on<StoryDetailChapterDeleteRequested>(_onChapterDelete);
  }

  final int _storyId;
  final ChapterService _chapterService;
  final StoryService _storyService;

  Future<void> _onRequested(
    StoryDetailRequested event,
    Emitter<StoryDetailState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final res = await _chapterService.getChapters(_storyId);
      final data = List<ChapterResponse>.from(res.data ?? const []);
      data.sort(
        (a, b) => (a.sequence ?? 0).compareTo(b.sequence ?? 0),
      );
      emit(
        state.copyWith(
          chapters: data,
          currentPage: data.isEmpty ? 0 : data.length - 1,
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: '챕터를 불러올 수 없습니다.'));
    }

    try {
      final story = await _storyService.getStory(_storyId);
      emit(state.copyWith(storyStatus: story.data?.status));
    } catch (_) {
      // ignore
    }

    emit(state.copyWith(isLoading: false));
  }

  Future<void> _onGenerate(
    StoryDetailGenerateRequested event,
    Emitter<StoryDetailState> emit,
  ) async {
    if (state.userPrompt.isEmpty) return;
    emit(state.copyWith(isGenerating: true, clearError: true));
    try {
      final res = await _chapterService.generateChapter(
        storyId: _storyId,
        userPrompt: state.userPrompt,
      );
      if (res.success) {
        emit(state.copyWith(userPrompt: '', isGenerating: false));
        add(const StoryDetailRequested());
        return;
      }
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: res.message ?? '챕터 생성에 실패했습니다.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: '챕터 생성 중 오류가 발생했습니다.',
        ),
      );
    }
  }

  Future<void> _onChoice(
    StoryDetailChoiceSelected event,
    Emitter<StoryDetailState> emit,
  ) async {
    emit(state.copyWith(isGenerating: true, clearError: true));
    try {
      final res = await _chapterService.generateChapter(
        storyId: _storyId,
        userPrompt: event.choice,
      );
      if (res.success) {
        emit(state.copyWith(isGenerating: false));
        add(const StoryDetailRequested());
        return;
      }
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: res.message ?? '챕터 생성에 실패했습니다.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: '챕터 생성 중 오류가 발생했습니다.',
        ),
      );
    }
  }

  Future<void> _onChapterUpdate(
    StoryDetailChapterUpdateRequested event,
    Emitter<StoryDetailState> emit,
  ) async {
    if (event.userPrompt.trim().isEmpty) return;
    emit(state.copyWith(isGenerating: true, clearError: true));
    try {
      final res = await _chapterService.updateChapter(
        storyId: _storyId,
        chapterId: event.chapterId,
        userPrompt: event.userPrompt,
        title: event.title,
      );
      if (res.success) {
        emit(state.copyWith(isGenerating: false));
        add(const StoryDetailRequested());
        return;
      }
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: res.message ?? '챕터 수정에 실패했습니다.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: '챕터 수정 중 오류가 발생했습니다.',
        ),
      );
    }
  }

  Future<void> _onChapterDelete(
    StoryDetailChapterDeleteRequested event,
    Emitter<StoryDetailState> emit,
  ) async {
    emit(state.copyWith(isGenerating: true, clearError: true));
    try {
      final res = await _chapterService.deleteChapter(
        storyId: _storyId,
        chapterId: event.chapterId,
      );
      if (res.success) {
        final remaining = state.chapters
            .where((c) => c.chapterId != event.chapterId)
            .toList(growable: false);
        final nextPage = remaining.isEmpty
            ? 0
            : (state.currentPage >= remaining.length
                  ? remaining.length - 1
                  : state.currentPage);
        emit(
          state.copyWith(
            isGenerating: false,
            chapters: remaining,
            currentPage: nextPage,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: res.message ?? '챕터 삭제에 실패했습니다.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: '챕터 삭제 중 오류가 발생했습니다.',
        ),
      );
    }
  }

  Future<void> _onFinish(
    StoryDetailFinishRequested event,
    Emitter<StoryDetailState> emit,
  ) async {
    emit(state.copyWith(isGenerating: true, clearError: true));
    try {
      final res = await _chapterService.finishStory(
        storyId: _storyId,
        userPrompt:
            state.finishPrompt.isEmpty ? '이야기를 마무리해줘' : state.finishPrompt,
      );
      if (res.success) {
        emit(
          state.copyWith(
            isGenerating: false,
            finishPrompt: '',
            showFinishInput: false,
          ),
        );
        add(const StoryDetailRequested());
        return;
      }
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: res.message ?? '마무리에 실패했습니다.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isGenerating: false,
          errorMessage: '마무리 중 오류가 발생했습니다.',
        ),
      );
    }
  }
}
