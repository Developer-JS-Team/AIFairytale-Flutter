import 'package:equatable/equatable.dart';

import 'api_response.dart';

class ChapterResponse extends Equatable {
  final int chapterId;
  final int storyId;
  final int? sequence;
  final String? title;
  final String? userPrompt;
  final String? aiText;
  final List<String>? aiChoices;
  final String? imageUrl;
  final String? createdAt;
  final String? updatedAt;

  const ChapterResponse({
    required this.chapterId,
    required this.storyId,
    this.sequence,
    this.title,
    this.userPrompt,
    this.aiText,
    this.aiChoices,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory ChapterResponse.fromJson(JsonMap json) {
    final choices = json['aiChoices'];
    return ChapterResponse(
      chapterId: (json['chapterId'] as num).toInt(),
      storyId: (json['storyId'] as num).toInt(),
      sequence: (json['sequence'] as num?)?.toInt(),
      title: json['title'] as String?,
      userPrompt: json['userPrompt'] as String?,
      aiText: json['aiText'] as String?,
      aiChoices: choices is List
          ? choices.map((e) => e.toString()).toList()
          : null,
      imageUrl: json['imageUrl'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  @override
  List<Object?> get props =>
      [chapterId, storyId, sequence, title, aiText, imageUrl];
}
