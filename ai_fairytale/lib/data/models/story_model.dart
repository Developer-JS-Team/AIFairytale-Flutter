import 'package:equatable/equatable.dart';

import 'api_response.dart';

class StoryResponse extends Equatable {
  final int storyId;
  final String title;
  final String? description;
  final String? aiPrompt;
  final String? status;
  final int? userId;
  final String? authorNickname;
  final String? thumbnailUrl;
  final int? maxChapters;
  final String? createdAt;
  final String? updatedAt;

  const StoryResponse({
    required this.storyId,
    required this.title,
    this.description,
    this.aiPrompt,
    this.status,
    this.userId,
    this.authorNickname,
    this.thumbnailUrl,
    this.maxChapters,
    this.createdAt,
    this.updatedAt,
  });

  factory StoryResponse.fromJson(JsonMap json) => StoryResponse(
    storyId: (json['storyId'] as num).toInt(),
    title: json['title'] as String? ?? '',
    description: json['description'] as String?,
    aiPrompt: json['aiPrompt'] as String?,
    status: json['status'] as String?,
    userId: (json['userId'] as num?)?.toInt(),
    authorNickname: json['authorNickname'] as String?,
    thumbnailUrl: json['thumbnailUrl'] as String?,
    maxChapters: (json['maxChapters'] as num?)?.toInt(),
    createdAt: json['createdAt'] as String?,
    updatedAt: json['updatedAt'] as String?,
  );

  String get statusText {
    switch (status) {
      case 'DRAFT':
        return '작성중';
      case 'COMPLETED':
        return '완료';
      case 'ARCHIVED':
        return '보관';
      default:
        return status ?? '';
    }
  }

  @override
  List<Object?> get props => [storyId, title, description, status, thumbnailUrl];
}
