import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import '../../../data/models/story_model.dart';
import '../../../data/services/story_service.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required StoryService storyService})
    : _storyService = storyService,
      super(const HomeState()) {
    on<HomeStoriesRequested>(_onStoriesRequested);
    on<HomeCreateSheetToggled>(
      (e, emit) => emit(state.copyWith(showCreateSheet: e.show)),
    );
    on<HomeNewTitleChanged>(
      (e, emit) => emit(state.copyWith(newTitle: e.value)),
    );
    on<HomeNewDescriptionChanged>(
      (e, emit) => emit(state.copyWith(newDescription: e.value)),
    );
    on<HomeNewMaxChaptersChanged>(
      (e, emit) => emit(state.copyWith(newMaxChapters: e.value)),
    );
    on<HomeCreateSubmitted>(_onCreateSubmitted);

    on<HomeEditStarted>(
      (e, emit) => emit(
        state.copyWith(
          editingStory: e.story,
          editTitle: e.story.title,
          editDescription: e.story.description ?? '',
          showEditSheet: true,
        ),
      ),
    );
    on<HomeEditCancelled>(
      (e, emit) => emit(
        state.copyWith(
          showEditSheet: false,
          clearEditingStory: true,
          editTitle: '',
          editDescription: '',
        ),
      ),
    );
    on<HomeEditTitleChanged>(
      (e, emit) => emit(state.copyWith(editTitle: e.value)),
    );
    on<HomeEditDescriptionChanged>(
      (e, emit) => emit(state.copyWith(editDescription: e.value)),
    );
    on<HomeEditSubmitted>(_onEditSubmitted);

    on<HomeDeleteRequested>(
      (e, emit) => emit(state.copyWith(storyToDelete: e.story)),
    );
    on<HomeDeleteCancelled>(
      (e, emit) => emit(state.copyWith(clearStoryToDelete: true)),
    );
    on<HomeDeleteConfirmed>(_onDeleteConfirmed);
    on<HomeThumbnailChangeRequested>(_onThumbnailChange);
  }

  final StoryService _storyService;

  Future<void> _onStoriesRequested(
    HomeStoriesRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final res = await _storyService.getMyStories();
      emit(
        state.copyWith(
          stories: res.data ?? const <StoryResponse>[],
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: '스토리를 불러올 수 없습니다.',
        ),
      );
    }
  }

  Future<void> _onCreateSubmitted(
    HomeCreateSubmitted event,
    Emitter<HomeState> emit,
  ) async {
    if (state.newTitle.isEmpty) return;
    emit(state.copyWith(isCreating: true));
    try {
      final res = await _storyService.createStory(
        title: state.newTitle,
        description: state.newDescription,
        maxChapters: state.newMaxChapters,
      );
      if (res.success) {
        emit(
          state.copyWith(
            isCreating: false,
            newTitle: '',
            newDescription: '',
            newMaxChapters: 10,
            showCreateSheet: false,
          ),
        );
        add(const HomeStoriesRequested());
        return;
      }
      emit(state.copyWith(isCreating: false));
    } catch (_) {
      emit(state.copyWith(isCreating: false));
    }
  }

  Future<void> _onEditSubmitted(
    HomeEditSubmitted event,
    Emitter<HomeState> emit,
  ) async {
    final editing = state.editingStory;
    if (editing == null || state.editTitle.isEmpty) return;
    emit(state.copyWith(isEditing: true));
    try {
      final res = await _storyService.updateStory(
        storyId: editing.storyId,
        title: state.editTitle,
        description:
            state.editDescription.isEmpty ? null : state.editDescription,
      );
      if (res.success) {
        emit(
          state.copyWith(
            isEditing: false,
            showEditSheet: false,
            clearEditingStory: true,
            editTitle: '',
            editDescription: '',
          ),
        );
        add(const HomeStoriesRequested());
        return;
      }
      emit(state.copyWith(isEditing: false));
    } catch (_) {
      emit(state.copyWith(isEditing: false));
    }
  }

  Future<void> _onThumbnailChange(
    HomeThumbnailChangeRequested event,
    Emitter<HomeState> emit,
  ) async {
    final uploading = {...state.uploadingThumbnailStoryIds, event.storyId};
    emit(
      state.copyWith(uploadingThumbnailStoryIds: uploading, clearError: true),
    );
    try {
      final res = await _storyService.updateThumbnail(
        storyId: event.storyId,
        chapterImageUrl: event.chapterImageUrl,
        filePath: event.filePath,
      );
      final remaining = {...state.uploadingThumbnailStoryIds}
        ..remove(event.storyId);
      if (res.success && res.data != null) {
        final updated = res.data!;
        final changed =
            updated.thumbnailUrl != null &&
            updated.thumbnailUrl != _findStory(event.storyId)?.thumbnailUrl;
        final next = state.stories
            .map((s) => s.storyId == event.storyId ? updated : s)
            .toList(growable: false);
        emit(
          state.copyWith(
            stories: next,
            uploadingThumbnailStoryIds: remaining,
            errorMessage: changed
                ? null
                : '서버가 썸네일을 갱신하지 않았습니다. (응답 thumbnailUrl: ${updated.thumbnailUrl})',
            clearError: changed,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          uploadingThumbnailStoryIds: remaining,
          errorMessage: res.message ?? '썸네일 변경에 실패했습니다.',
        ),
      );
    } on DioException catch (e) {
      final remaining = {...state.uploadingThumbnailStoryIds}
        ..remove(event.storyId);
      emit(
        state.copyWith(
          uploadingThumbnailStoryIds: remaining,
          errorMessage: _describeDioError(e, '썸네일 변경'),
        ),
      );
    } catch (e) {
      final remaining = {...state.uploadingThumbnailStoryIds}
        ..remove(event.storyId);
      emit(
        state.copyWith(
          uploadingThumbnailStoryIds: remaining,
          errorMessage: '썸네일 변경 중 오류: $e',
        ),
      );
    }
  }

  StoryResponse? _findStory(int storyId) {
    for (final s in state.stories) {
      if (s.storyId == storyId) return s;
    }
    return null;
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

  Future<void> _onDeleteConfirmed(
    HomeDeleteConfirmed event,
    Emitter<HomeState> emit,
  ) async {
    final target = state.storyToDelete;
    if (target == null) return;
    try {
      final res = await _storyService.deleteStory(target.storyId);
      if (res.success) {
        emit(
          state.copyWith(
            stories: state.stories
                .where((s) => s.storyId != target.storyId)
                .toList(growable: false),
            clearStoryToDelete: true,
          ),
        );
        return;
      }
      emit(state.copyWith(clearStoryToDelete: true));
    } catch (_) {
      emit(state.copyWith(clearStoryToDelete: true));
    }
  }
}
