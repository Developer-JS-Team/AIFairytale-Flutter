import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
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
        child: BlocListener<HomeBloc, HomeState>(
          listenWhen: (p, c) => p.storyToDelete != c.storyToDelete,
          listener: (context, state) async {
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
          },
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

  void _showCreateSheet(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const _CreateStorySheet(),
      ),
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
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const _EditStorySheet(),
      ),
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
      buildWhen: (p, c) =>
          p.isLoading != c.isLoading || p.stories != c.stories,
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
                            errorWidget: (_, _, _) =>
                                _thumbnailPlaceholder(),
                          ),
                  ),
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
                        onSelected: (value) {
                          if (value == 'edit') {
                            bloc.add(HomeEditStarted(story));
                          } else if (value == 'delete') {
                            bloc.add(HomeDeleteRequested(story));
                          }
                        },
                        itemBuilder: (_) => const [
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
              Text(
                story.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
            const SizedBox(height: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                  color: story.status == 'DRAFT'
                      ? Colors.purple
                      : Colors.green,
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
}

class _FloatingButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => context.read<HomeBloc>().add(
        const HomeCreateSheetToggled(true),
      ),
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
            child: Text(
              '*',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
