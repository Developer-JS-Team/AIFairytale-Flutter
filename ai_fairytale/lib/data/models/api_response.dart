typedef JsonMap = Map<String, dynamic>;

class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;

  const ApiResponse({required this.success, this.message, this.data});

  factory ApiResponse.fromJson(
    JsonMap json,
    T Function(Object? data)? fromData,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: fromData == null ? null : fromData(json['data']),
    );
  }
}

class EmptyResponse {
  const EmptyResponse();
}
