import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../models/api_response.dart';
import '../models/story_model.dart';

class StoryService {
  StoryService(this._client);

  final ApiClient _client;
  Dio get _dio => _client.authenticatedDio;

  Future<ApiResponse<List<StoryResponse>>> getMyStories() async {
    final res = await _dio.get<JsonMap>(ApiConstants.myStories);
    return ApiResponse.fromJson(res.data!, (raw) {
      if (raw is! List) return <StoryResponse>[];
      return raw
          .map((e) => StoryResponse.fromJson(e as JsonMap))
          .toList(growable: false);
    });
  }

  Future<ApiResponse<StoryResponse>> createStory({
    required String title,
    String? description,
    int? maxChapters,
  }) async {
    final body = <String, dynamic>{'title': title};
    if (description != null && description.isNotEmpty) {
      body['description'] = description;
    }
    if (maxChapters != null) {
      body['maxChapters'] = maxChapters;
    }
    final res = await _dio.post<JsonMap>(ApiConstants.stories, data: body);
    return ApiResponse.fromJson(
      res.data!,
      (d) => StoryResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<StoryResponse>> getStory(int storyId) async {
    final res = await _dio.get<JsonMap>(ApiConstants.story(storyId));
    return ApiResponse.fromJson(
      res.data!,
      (d) => StoryResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<StoryResponse>> updateStory({
    required int storyId,
    required String title,
    String? description,
  }) async {
    final body = <String, dynamic>{'title': title};
    if (description != null) {
      body['description'] = description;
    }
    final res = await _dio.put<JsonMap>(
      ApiConstants.story(storyId),
      data: body,
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => StoryResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<EmptyResponse>> deleteStory(int storyId) async {
    final res = await _dio.delete<JsonMap>(ApiConstants.story(storyId));
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }

  Future<ApiResponse<StoryResponse>> uploadCharacter({
    required int storyId,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        filePath,
        filename: 'character.jpg',
      ),
    });
    final res = await _dio.post<JsonMap>(
      ApiConstants.storyCharacter(storyId),
      data: formData,
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => StoryResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<StoryResponse>> deleteCharacter(int storyId) async {
    final res = await _dio.delete<JsonMap>(
      ApiConstants.storyCharacter(storyId),
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => StoryResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<StoryResponse>> updateThumbnail({
    required int storyId,
    String? chapterImageUrl,
    String? filePath,
  }) async {
    assert(
      chapterImageUrl != null || filePath != null,
      'chapterImageUrl 또는 filePath 중 하나는 필수입니다.',
    );
    final FormData formData;
    if (filePath != null) {
      formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          filePath,
          filename: 'thumbnail.jpg',
        ),
      });
    } else {
      formData = FormData();
    }
    final res = await _dio.put<JsonMap>(
      ApiConstants.storyThumbnail(storyId),
      data: formData,
      queryParameters: chapterImageUrl == null
          ? null
          : {'chapterImageUrl': chapterImageUrl},
    );
    return ApiResponse.fromJson(
      res.data!,
      (d) => StoryResponse.fromJson(d as JsonMap),
    );
  }
}
