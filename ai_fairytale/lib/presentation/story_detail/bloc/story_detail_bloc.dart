import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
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
    on<StoryDetailCharacterUploadRequested>(_onCharacterUpload);
    on<StoryDetailCharacterDeleteRequested>(_onCharacterDelete);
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
      final s = story.data;
      emit(
        state.copyWith(
          storyStatus: s?.status,
          characterImageUrl: s?.characterImageUrl,
          characterDescription: s?.characterDescription,
        ),
      );
    } catch (_) {
      // ignore
    }

    emit(state.copyWith(isLoading: false));
  }

  Future<void> _onCharacterUpload(
    StoryDetailCharacterUploadRequested event,
    Emitter<StoryDetailState> emit,
  ) async {
    emit(state.copyWith(isCharacterBusy: true, clearError: true));
    try {
      final res = await _storyService.uploadCharacter(
        storyId: _storyId,
        filePath: event.filePath,
      );
      if (res.success && res.data != null) {
        emit(
          state.copyWith(
            isCharacterBusy: false,
            characterImageUrl: res.data!.characterImageUrl,
            characterDescription: res.data!.characterDescription,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          isCharacterBusy: false,
          errorMessage: res.message ?? '주인공 등록에 실패했습니다.',
        ),
      );
    } on DioException catch (e) {
      emit(
        state.copyWith(
          isCharacterBusy: false,
          errorMessage: _describeDioError(e, '주인공 등록'),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isCharacterBusy: false,
          errorMessage: '주인공 등록 중 오류가 발생했습니다: $e',
        ),
      );
    }
  }

  Future<void> _onCharacterDelete(
    StoryDetailCharacterDeleteRequested event,
    Emitter<StoryDetailState> emit,
  ) async {
    emit(state.copyWith(isCharacterBusy: true, clearError: true));
    try {
      final res = await _storyService.deleteCharacter(_storyId);
      if (res.success) {
        emit(
          state.copyWith(
            isCharacterBusy: false,
            clearCharacter: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          isCharacterBusy: false,
          errorMessage: res.message ?? '주인공 삭제에 실패했습니다.',
        ),
      );
    } on DioException catch (e) {
      emit(
        state.copyWith(
          isCharacterBusy: false,
          errorMessage: _describeDioError(e, '주인공 삭제'),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isCharacterBusy: false,
          errorMessage: '주인공 삭제 중 오류가 발생했습니다: $e',
        ),
      );
    }
  }

  String _describeDioError(DioException e, String action) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    String? serverMsg;
    if (data is Map && data['message'] is String) {
      serverMsg = data['message'] as String;
    }
    if (status != null) {
      return '$action 실패 ($status) ${serverMsg ?? e.message ?? ''}'.trim();
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return '네트워크 연결을 확인해주세요.';
    }
    return '$action 중 오류: ${e.message ?? e.type.name}';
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
