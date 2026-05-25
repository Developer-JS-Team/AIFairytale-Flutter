import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_constants.dart';
import '../models/api_response.dart';
import '../models/user_model.dart';

class UserService {
  UserService(this._client);

  final ApiClient _client;
  Dio get _dio => _client.authenticatedDio;

  Future<ApiResponse<UserProfileResponse>> getMyProfile() async {
    final res = await _dio.get<JsonMap>(ApiConstants.myProfile);
    return ApiResponse.fromJson(
      res.data!,
      (d) => UserProfileResponse.fromJson(d as JsonMap),
    );
  }

  Future<ApiResponse<EmptyResponse>> updateProfile({
    required String nickname,
    String? email,
  }) async {
    final body = <String, dynamic>{'nickname': nickname};
    if (email != null && email.isNotEmpty) {
      body['email'] = email;
    }
    final res = await _dio.put<JsonMap>(ApiConstants.myProfile, data: body);
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }

  Future<ApiResponse<EmptyResponse>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final res = await _dio.put<JsonMap>(
      ApiConstants.changePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }

  Future<ApiResponse<EmptyResponse>> uploadProfileImage({
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        filePath,
        filename: 'profile.jpg',
      ),
    });
    final res = await _dio.put<JsonMap>(
      ApiConstants.profileImage,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    return ApiResponse.fromJson(res.data!, (_) => const EmptyResponse());
  }
}
