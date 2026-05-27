import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../models/api_response.dart';
import '../models/chapter_model.dart';

class ChapterService {
  ChapterService(this._client);

  final ApiClient _client;
  Dio get _dio => _client.authenticatedDio;

  Future<ApiResponse<List<ChapterResponse>>> getChapters(int storyId) async {
    final res = await _dio.get<JsonMap>(ApiConstants.chapters(storyId));
    return ApiResponse.fromJson(res.data!, (raw) {
      if (raw is! List) return <ChapterResponse>[];
      return raw
          .map((e) => ChapterResponse.fromJson(e as JsonMap))
          .toList(growable: false);
    });
  }

  Future<ApiResponse<ChapterResponse>> getChapter({
    required int storyId,
    required int chapterId,
  }) async {
    final res = await _dio.get<JsonMap>(
      ApiConstants.chapter(storyId, chapterId),
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => ChapterResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<ChapterResponse>> generateChapter({
    required int storyId,
    required String userPrompt,
  }) async {
    final res = await _dio.post<JsonMap>(
      ApiConstants.generateChapter(storyId),
      data: {'userPrompt': userPrompt},
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => ChapterResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<ChapterResponse>> finishStory({
    required int storyId,
    required String userPrompt,
  }) async {
    final res = await _dio.post<JsonMap>(
      ApiConstants.finishStory(storyId),
      data: {'userPrompt': userPrompt},
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => ChapterResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<ChapterResponse>> updateChapter({
    required int storyId,
    required int chapterId,
    required String userPrompt,
    String? title,
  }) async {
    final body = <String, dynamic>{'userPrompt': userPrompt};
    if (title != null && title.isNotEmpty) {
      body['title'] = title;
    }
    final res = await _dio.put<JsonMap>(
      ApiConstants.chapter(storyId, chapterId),
      data: body,
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => ChapterResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<EmptyResponse>> deleteChapter({
    required int storyId,
    required int chapterId,
  }) async {
    final res = await _dio.delete<JsonMap>(
      ApiConstants.chapter(storyId, chapterId),
    );
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }
}
