import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/di/injection.dart';
import '../../../data/models/chapter_model.dart';
import '../../../data/models/story_model.dart';
import '../../../data/services/chapter_service.dart';
import '../../../data/services/story_service.dart';
import '../../story_detail/bloc/story_detail_bloc.dart';
import '../../story_detail/view/story_detail_page.dart';
import '../bloc/home_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HomeBloc(storyService: getIt<StoryService>())
            ..add(const HomeStoriesRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
            BlocListener<HomeBloc, HomeState>(
              listenWhen: (p, c) =>
                  p.errorMessage != c.errorMessage && c.errorMessage != null,
              listener: (context, state) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    duration: const Duration(seconds: 4),
                  ),
                );
              },
            ),
            BlocListener<HomeBloc, HomeState>(
              listenWhen: (p, c) => p.storyToDelete != c.storyToDelete,
              listener: _onStoryDeleteRequested,
            ),
          ],
          child: BlocConsumer<HomeBloc, HomeState>(
            listenWhen: (p, c) =>
                p.showCreateSheet != c.showCreateSheet ||
                p.showEditSheet != c.showEditSheet,
            listener: (context, state) {
              if (state.showCreateSheet) {
                _showCreateSheet(context);
              }
              if (state.showEditSheet) {
                _showEditSheet(context);
              }
            },
            builder: (context, state) {
              return Stack(
                children: [
                  Column(
                    children: [
                      _Header(),
                      Expanded(child: _StoryList()),
                    ],
                  ),
                  Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    child: Center(child: _FloatingButton()),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _onStoryDeleteRequested(
    BuildContext context,
    HomeState state,
  ) async {
    final target = state.storyToDelete;
    if (target == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('스토리 삭제'),
        content: Text(
          "'${target.title}'을(를) 삭제하시겠습니까?\n삭제된 스토리는 복구할 수 없습니다.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              '삭제',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (ok == true) {
      context.read<HomeBloc>().add(const HomeDeleteConfirmed());
    } else {
      context.read<HomeBloc>().add(const HomeDeleteCancelled());
    }
  }

  void _showCreateSheet(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const _CreateStorySheet()),
    ).whenComplete(() {
      if (bloc.state.showCreateSheet) {
        bloc.add(const HomeCreateSheetToggled(false));
      }
    });
  }

  void _showEditSheet(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const _EditStorySheet()),
    ).whenComplete(() {
      if (bloc.state.showEditSheet) {
        bloc.add(const HomeEditCancelled());
      }
    });
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: const Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '내 스토리 목록',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}

class _StoryList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (p, c) => p.isLoading != c.isLoading || p.stories != c.stories,
      builder: (context, state) {
        if (state.isLoading) {
          return const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.stories.isEmpty) {
          return const _EmptyView();
        }
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.66,
          ),
          itemCount: state.stories.length,
          itemBuilder: (context, index) {
            final story = state.stories[index];
            return _StoryCard(story: story);
          },
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 80),
      child: Column(
        children: [
          Icon(Icons.book_outlined, size: 50, color: Color(0xFFC7C7CC)),
          SizedBox(height: 12),
          Text(
            '아직 스토리가 없습니다',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
          SizedBox(height: 4),
          Text(
            '새 스토리를 만들어보세요!',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story});
  final StoryResponse story;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider(
              create: (_) => StoryDetailBloc(
                storyId: story.storyId,
                chapterService: getIt<ChapterService>(),
                storyService: getIt<StoryService>(),
              )..add(const StoryDetailRequested()),
              child: StoryDetailPage(storyTitle: story.title),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    height: 140,
                    width: double.infinity,
                    child: (story.thumbnailUrl ?? '').isEmpty
                        ? _thumbnailPlaceholder()
                        : CachedNetworkImage(
                            imageUrl: story.thumbnailUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => _thumbnailPlaceholder(),
                            errorWidget: (_, _, _) => _thumbnailPlaceholder(),
                          ),
                  ),
                ),
                BlocBuilder<HomeBloc, HomeState>(
                  buildWhen: (p, c) =>
                      p.isUploadingThumbnail(story.storyId) !=
                      c.isUploadingThumbnail(story.storyId),
                  builder: (_, state) {
                    if (!state.isUploadingThumbnail(story.storyId)) {
                      return const SizedBox.shrink();
                    }
                    return Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          color: Colors.black.withValues(alpha: 0.35),
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: ClipOval(
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.4),
                      child: PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_horiz,
                          color: Colors.white,
                          size: 18,
                        ),
                        padding: EdgeInsets.zero,
                        onSelected: (value) async {
                          if (value == 'edit') {
                            bloc.add(HomeEditStarted(story));
                          } else if (value == 'delete') {
                            bloc.add(HomeDeleteRequested(story));
                          } else if (value == 'thumbnail') {
                            await _pickChapterThumbnail(context, story);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'thumbnail',
                            child: Text('썸네일 변경'),
                          ),
                          PopupMenuItem(value: 'edit', child: Text('수정')),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              '삭제',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              story.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            if ((story.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  story.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: story.status == 'DRAFT'
                    ? Colors.purple.withValues(alpha: 0.1)
                    : Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                story.statusText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: story.status == 'DRAFT' ? Colors.purple : Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumbnailPlaceholder() {
    return Container(
      color: const Color(0xFFE5E5EA),
      child: const Center(
        child: Icon(Icons.photo, color: Color(0xFFC7C7CC), size: 32),
      ),
    );
  }

  Future<void> _pickChapterThumbnail(
    BuildContext context,
    StoryResponse story,
  ) async {
    final bloc = context.read<HomeBloc>();
    final messenger = ScaffoldMessenger.of(context);
    List<ChapterResponse> chaptersWithImages;
    try {
      final res = await getIt<ChapterService>().getChapters(story.storyId);
      chaptersWithImages = (res.data ?? const <ChapterResponse>[])
          .where((c) => (c.imageUrl ?? '').isNotEmpty)
          .toList()
        ..sort((a, b) => (a.sequence ?? 0).compareTo(b.sequence ?? 0));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('챕터 이미지를 불러오지 못했습니다: $e')),
      );
      return;
    }

    if (!context.mounted) return;

    final result = await showModalBottomSheet<_ThumbnailResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _ThumbnailPickerSheet(
        chapters: chaptersWithImages,
        currentThumbnailUrl: story.thumbnailUrl,
      ),
    );

    if (result == null) return;
    bloc.add(
      HomeThumbnailChangeRequested(
        storyId: story.storyId,
        chapterImageUrl: result.chapterImageUrl,
        filePath: result.filePath,
      ),
    );
  }
}

class _ThumbnailResult {
  const _ThumbnailResult.chapter(this.chapterImageUrl) : filePath = null;
  const _ThumbnailResult.file(this.filePath) : chapterImageUrl = null;

  final String? chapterImageUrl;
  final String? filePath;
}

class _ThumbnailPickerSheet extends StatefulWidget {
  const _ThumbnailPickerSheet({
    required this.chapters,
    required this.currentThumbnailUrl,
  });

  final List<ChapterResponse> chapters;
  final String? currentThumbnailUrl;

  @override
  State<_ThumbnailPickerSheet> createState() => _ThumbnailPickerSheetState();
}

class _ThumbnailPickerSheetState extends State<_ThumbnailPickerSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  String? _pickedFilePath;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (picked == null) return;
    setState(() => _pickedFilePath = picked.path);
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
              child: Row(
                children: [
                  const Text(
                    '썸네일 수정',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tab,
              labelColor: Colors.purple,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.purple,
              tabs: const [
                Tab(text: '챕터 이미지 선택'),
                Tab(text: '직접 업로드'),
              ],
            ),
            const Divider(height: 1),
            Flexible(
              child: TabBarView(
                controller: _tab,
                children: [
                  _buildChapterTab(),
                  _buildUploadTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChapterTab() {
    if (widget.chapters.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            '선택할 수 있는 챕터 이미지가 아직 없습니다.\n챕터를 먼저 생성해주세요.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: widget.chapters.length,
      itemBuilder: (_, index) {
        final c = widget.chapters[index];
        final url = c.imageUrl!;
        final isCurrent = url == widget.currentThumbnailUrl;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () =>
              Navigator.of(context).pop(_ThumbnailResult.chapter(url)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: url,
                          fit: BoxFit.cover,
                          placeholder: (_, _) =>
                              Container(color: const Color(0xFFE5E5EA)),
                          errorWidget: (_, _, _) =>
                              Container(color: const Color(0xFFE5E5EA)),
                        ),
                      ),
                    ),
                    if (isCurrent)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.purple,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '현재',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '챕터 ${c.sequence ?? index + 1}'
                '${(c.title ?? '').isEmpty ? '' : ' · ${c.title}'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUploadTab() {
    final hasFile = _pickedFilePath != null;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _pickFromGallery,
              child: DottedBorderBox(
                child: hasFile
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(_pickedFilePath!),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.image_outlined,
                            size: 48,
                            color: Color(0xFFC7C7CC),
                          ),
                          SizedBox(height: 12),
                          Text(
                            '탭하여 갤러리에서 이미지 선택',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'JPEG, PNG, GIF, WebP / 최대 5MB',
                            style: TextStyle(
                              color: Color(0xFFC7C7CC),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  hasFile ? '이미지가 선택되었습니다.' : '업로드할 이미지를 선택해주세요.',
                  style: TextStyle(
                    color: hasFile ? Colors.grey : Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  '취소',
                  style: TextStyle(color: Colors.black),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: hasFile
                    ? () => Navigator.of(context).pop(
                        _ThumbnailResult.file(_pickedFilePath!),
                      )
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  disabledBackgroundColor: Colors.purple.withValues(
                    alpha: 0.4,
                  ),
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: const Text('적용하기'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DottedBorderBox extends StatelessWidget {
  const DottedBorderBox({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(),
      child: SizedBox.expand(child: child),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  static const _radius = 16.0;
  static const _dashWidth = 6.0;
  static const _dashGap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD1D1D6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(_radius),
    );
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + _dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + _dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FloatingButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () =>
          context.read<HomeBloc>().add(const HomeCreateSheetToggled(true)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.purple,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.add, color: Colors.white),
      label: const Text(
        '스토리 만들기',
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _CreateStorySheet extends StatelessWidget {
  const _CreateStorySheet();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final bloc = context.read<HomeBloc>();
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '새 스토리 만들기',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 16),
                  const _SheetLabel(text: '스토리 제목', required: true),
                  const SizedBox(height: 8),
                  _SheetTextField(
                    hint: "예) '용감한 꼬마 마법사'",
                    value: state.newTitle,
                    onChanged: (v) => bloc.add(HomeNewTitleChanged(v)),
                  ),
                  const SizedBox(height: 16),
                  const _SheetLabel(text: '설명'),
                  const SizedBox(height: 8),
                  _SheetTextField(
                    hint: '스토리에 대한 간단한 설명을 입력하세요',
                    value: state.newDescription,
                    onChanged: (v) => bloc.add(HomeNewDescriptionChanged(v)),
                    minLines: 3,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 16),
                  const _SheetLabel(text: '이야기 분량'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    initialValue: state.newMaxChapters,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 5, child: Text('짧게 (5챕터)')),
                      DropdownMenuItem(value: 10, child: Text('보통 (10챕터)')),
                    ],
                    onChanged: (v) {
                      if (v != null) bloc.add(HomeNewMaxChaptersChanged(v));
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(
                          '취소',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: state.isCreateDisabled
                            ? null
                            : () {
                                bloc.add(const HomeCreateSubmitted());
                                Navigator.of(context).pop();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          shape: const StadiumBorder(),
                        ),
                        child: state.isCreating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                '만들기',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EditStorySheet extends StatelessWidget {
  const _EditStorySheet();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final bloc = context.read<HomeBloc>();
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '스토리 수정',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 16),
                  const _SheetLabel(text: '스토리 제목', required: true),
                  const SizedBox(height: 8),
                  _SheetTextField(
                    hint: "예) '용감한 꼬마 마법사'",
                    value: state.editTitle,
                    onChanged: (v) => bloc.add(HomeEditTitleChanged(v)),
                  ),
                  const SizedBox(height: 16),
                  const _SheetLabel(text: '설명'),
                  const SizedBox(height: 8),
                  _SheetTextField(
                    hint: '스토리에 대한 간단한 설명을 입력하세요',
                    value: state.editDescription,
                    onChanged: (v) => bloc.add(HomeEditDescriptionChanged(v)),
                    minLines: 3,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(
                          '취소',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: state.isEditDisabled
                            ? null
                            : () {
                                bloc.add(const HomeEditSubmitted());
                                Navigator.of(context).pop();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          shape: const StadiumBorder(),
                        ),
                        child: state.isEditing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                '수정하기',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SheetLabel extends StatelessWidget {
  const _SheetLabel({required this.text, this.required = false});
  final String text;
  final bool required;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: required ? Colors.purple : Colors.black,
          ),
        ),
        if (required)
          const Padding(
            padding: EdgeInsets.only(left: 2),
            child: Text('*', style: TextStyle(color: Colors.red, fontSize: 12)),
          ),
      ],
    );
  }
}

class _SheetTextField extends StatefulWidget {
  const _SheetTextField({
    required this.hint,
    required this.value,
    required this.onChanged,
    this.minLines = 1,
    this.maxLines = 1,
  });
  final String hint;
  final String value;
  final ValueChanged<String> onChanged;
  final int minLines;
  final int maxLines;

  @override
  State<_SheetTextField> createState() => _SheetTextFieldState();
}

class _SheetTextFieldState extends State<_SheetTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _SheetTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      decoration: InputDecoration(
        hintText: widget.hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
