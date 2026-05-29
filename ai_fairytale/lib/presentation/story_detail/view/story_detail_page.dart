import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/models/chapter_model.dart';
import '../bloc/story_detail_bloc.dart';

class StoryDetailPage extends StatelessWidget {
  const StoryDetailPage({super.key, required this.storyTitle});
  final String storyTitle;

  void _showCharacterSheet(BuildContext context) {
    final bloc = context.read<StoryDetailBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const _CharacterSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: Text(
          storyTitle,
          style: const TextStyle(color: Colors.black, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
        actions: [
          BlocBuilder<StoryDetailBloc, StoryDetailState>(
            buildWhen: (p, c) =>
                p.characterImageUrl != c.characterImageUrl ||
                p.isCharacterBusy != c.isCharacterBusy,
            builder: (context, state) {
              return IconButton(
                tooltip: '주인공 캐릭터',
                onPressed: () => _showCharacterSheet(context),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      state.hasCharacter
                          ? Icons.person
                          : Icons.person_add_alt_1_outlined,
                      color: state.hasCharacter ? Colors.purple : Colors.grey,
                    ),
                    if (state.isCharacterBusy)
                      const Positioned(
                        right: -4,
                        bottom: -4,
                        child: SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(strokeWidth: 1.5),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<StoryDetailBloc, StoryDetailState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.chapters.isEmpty) {
              return const _EmptyStateView();
            }
            return const _ChapterPagingView();
          },
        ),
      ),
    );
  }
}

class _EmptyStateView extends StatelessWidget {
  const _EmptyStateView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      child: BlocBuilder<StoryDetailBloc, StoryDetailState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.hasCharacter) ...[
                _CharacterCard(
                  imageUrl: state.characterImageUrl!,
                  isBusy: state.isCharacterBusy,
                ),
                const SizedBox(height: 16),
              ],
              const _StartStoryCard(),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({required this.imageUrl, required this.isBusy});
  final String imageUrl;
  final bool isBusy;

  Future<void> _change(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (picked == null || !context.mounted) return;
    context.read<StoryDetailBloc>().add(
      StoryDetailCharacterUploadRequested(picked.path),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('주인공을 삭제할까요?'),
        content: const Text('등록된 주인공 이미지와 설명이 삭제됩니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    context
        .read<StoryDetailBloc>()
        .add(const StoryDetailCharacterDeleteRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 56,
              height: 56,
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) =>
                    Container(color: const Color(0xFFE5E5EA)),
                errorWidget: (_, _, _) =>
                    Container(color: const Color(0xFFE5E5EA)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '주인공이 등록되었어요',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                SizedBox(height: 4),
                Text(
                  '모든 챕터에 이 캐릭터가 일관되게 등장합니다',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _PillButton(
            label: '변경',
            color: Colors.purple,
            onPressed: isBusy ? null : () => _change(context),
          ),
          const SizedBox(width: 6),
          _PillButton(
            label: '삭제',
            color: Colors.red,
            onPressed: isBusy ? null : () => _delete(context),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }
}

class _StartStoryCard extends StatelessWidget {
  const _StartStoryCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoryDetailBloc, StoryDetailState>(
      builder: (context, state) {
        final bloc = context.read<StoryDetailBloc>();
        final canSubmit =
            state.userPrompt.trim().isNotEmpty && !state.isGenerating;
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Text('✨', style: TextStyle(fontSize: 36))),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  '이야기를 시작해볼까요?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  '도입부를 입력하면 AI가 이야기를 만들어드려요',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
              const SizedBox(height: 20),
              _PromptInputField(
                value: state.userPrompt,
                onChanged: (v) => bloc.add(StoryDetailUserPromptChanged(v)),
                hint: '예) 숲 속 마을에 사는 작은 토끼 이야기. 어느 날 신비로운 빛을 발견하는데...',
                minLines: 4,
                maxLines: 6,
                enabled: !state.isGenerating,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: canSubmit
                      ? () => bloc.add(const StoryDetailGenerateRequested())
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    disabledBackgroundColor: Colors.purple.withValues(
                      alpha: 0.4,
                    ),
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: state.isGenerating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '이야기 시작하기',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.chevron_right, size: 18),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChapterPagingView extends StatelessWidget {
  const _ChapterPagingView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoryDetailBloc, StoryDetailState>(
      builder: (context, state) {
        final chapter = state.currentChapter;
        return Column(
          children: [
            _PageIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                child: Column(
                  children: [
                    if (chapter != null)
                      Stack(
                        children: [
                          _ChapterContent(chapter: chapter),
                          if (state.isLastPage &&
                              !state.isCompleted &&
                              !state.isGenerating)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: _ChapterMenuButton(chapter: chapter),
                            ),
                        ],
                      ),
                    if (chapter != null &&
                        state.isLastPage &&
                        !state.isCompleted) ...[
                      const SizedBox(height: 20),
                      _ChoiceSection(chapter: chapter),
                    ],
                  ],
                ),
              ),
            ),
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            if (state.isGenerating)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    ),
                    SizedBox(width: 8),
                    Text(
                      '이야기를 만들고 있어요...',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PageIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoryDetailBloc, StoryDetailState>(
      buildWhen: (p, c) =>
          p.currentPage != c.currentPage ||
          p.chapters.length != c.chapters.length,
      builder: (context, state) {
        final bloc = context.read<StoryDetailBloc>();
        final canPrev = state.currentPage > 0;
        final canNext = state.currentPage < state.chapters.length - 1;
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: canPrev
                    ? () => bloc.add(const StoryDetailPagePrevious())
                    : null,
                icon: Icon(
                  Icons.chevron_left,
                  color: canPrev ? Colors.purple : Colors.grey,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '챕터 ${state.currentPage + 1} / ${state.chapters.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: canNext
                    ? () => bloc.add(const StoryDetailPageNext())
                    : null,
                icon: Icon(
                  Icons.chevron_right,
                  color: canNext ? Colors.purple : Colors.grey,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChapterContent extends StatelessWidget {
  const _ChapterContent({required this.chapter});
  final ChapterResponse chapter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          if ((chapter.title ?? '').isNotEmpty)
            Text(
              chapter.title!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          if ((chapter.imageUrl ?? '').isNotEmpty) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: chapter.imageUrl!,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  height: 220,
                  color: const Color(0xFFE5E5EA),
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, _, _) =>
                    Container(height: 220, color: const Color(0xFFE5E5EA)),
              ),
            ),
          ],
          if ((chapter.aiText ?? '').isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              chapter.aiText!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChoiceSection extends StatelessWidget {
  const _ChoiceSection({required this.chapter});
  final ChapterResponse chapter;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoryDetailBloc, StoryDetailState>(
      builder: (context, state) {
        final bloc = context.read<StoryDetailBloc>();
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (chapter.aiChoices != null &&
                  chapter.aiChoices!.isNotEmpty) ...[
                const Text(
                  '다음 이야기를 선택해주세요',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),
                ...chapter.aiChoices!.map(
                  (choice) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      onPressed: state.isGenerating
                          ? null
                          : () => bloc.add(StoryDetailChoiceSelected(choice)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: Colors.purple.withValues(alpha: 0.3),
                        ),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        choice,
                        style: const TextStyle(color: Colors.purple),
                      ),
                    ),
                  ),
                ),
              ],
              _OrDivider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _PromptInputField(
                      value: state.userPrompt,
                      onChanged: (v) =>
                          bloc.add(StoryDetailUserPromptChanged(v)),
                      hint: '직접 입력하기',
                      enabled: !state.isGenerating,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: state.userPrompt.isEmpty || state.isGenerating
                        ? null
                        : () => bloc.add(const StoryDetailGenerateRequested()),
                    icon: Icon(
                      Icons.arrow_circle_up,
                      size: 32,
                      color: state.userPrompt.isEmpty
                          ? Colors.grey
                          : Colors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _OrDivider(),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: state.isGenerating
                    ? null
                    : () => bloc.add(const StoryDetailFinishInputToggled()),
                icon: const Icon(Icons.check, color: Colors.orange),
                label: const Text(
                  '이야기 마무리하기',
                  style: TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (state.showFinishInput) ...[
                const SizedBox(height: 8),
                _PromptInputField(
                  value: state.finishPrompt,
                  onChanged: (v) => bloc.add(StoryDetailFinishPromptChanged(v)),
                  hint: '(선택) 마무리 방향 힌트를 입력해주세요...',
                  maxLines: 4,
                  border: Colors.orange,
                  enabled: !state.isGenerating,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: state.isGenerating
                        ? null
                        : () => bloc.add(const StoryDetailFinishRequested()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      '이 방향으로 마무리',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: Divider(color: Color(0xFFD1D1D6))),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text('또는', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ),
        Expanded(child: Divider(color: Color(0xFFD1D1D6))),
      ],
    );
  }
}

class _PromptInputField extends StatefulWidget {
  const _PromptInputField({
    required this.value,
    required this.onChanged,
    required this.hint,
    this.minLines = 1,
    this.maxLines = 1,
    this.border = const Color(0xFFD1D1D6),
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String hint;
  final int minLines;
  final int maxLines;
  final Color border;
  final bool enabled;

  @override
  State<_PromptInputField> createState() => _PromptInputFieldState();
}

class _PromptInputFieldState extends State<_PromptInputField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _PromptInputField oldWidget) {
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
      enabled: widget.enabled,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      decoration: InputDecoration(
        hintText: widget.hint,
        filled: true,
        fillColor: const Color(0xFFF2F2F7),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: widget.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: widget.border),
        ),
      ),
    );
  }
}

class _CharacterSheet extends StatelessWidget {
  const _CharacterSheet();

  Future<void> _pickAndUpload(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (picked == null || !context.mounted) return;
    context.read<StoryDetailBloc>().add(
      StoryDetailCharacterUploadRequested(picked.path),
    );
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('주인공을 삭제할까요?'),
        content: const Text('등록된 주인공 이미지와 설명이 삭제됩니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    context.read<StoryDetailBloc>().add(
      const StoryDetailCharacterDeleteRequested(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.85;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: SafeArea(
          top: false,
          child: BlocBuilder<StoryDetailBloc, StoryDetailState>(
            builder: (context, state) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '주인공 캐릭터',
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
                      const SizedBox(height: 12),
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            width: 180,
                            height: 180,
                            child: state.hasCharacter
                                ? CachedNetworkImage(
                                    imageUrl: state.characterImageUrl!,
                                    fit: BoxFit.cover,
                                    placeholder: (_, _) =>
                                        _placeholder(loading: true),
                                    errorWidget: (_, _, _) => _placeholder(),
                                  )
                                : _placeholder(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if ((state.characterDescription ?? '').isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2F7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            state.characterDescription!,
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            '이미지를 등록하면 AI가 자동으로 주인공을 분석해\n이후 챕터 생성에 반영됩니다.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: state.isCharacterBusy
                              ? null
                              : () => _pickAndUpload(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            disabledBackgroundColor: Colors.purple.withValues(
                              alpha: 0.4,
                            ),
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                          ),
                          icon: state.isCharacterBusy
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.image_outlined),
                          label: Text(state.hasCharacter ? '이미지 변경' : '이미지 등록'),
                        ),
                      ),
                      if (state.hasCharacter) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: TextButton.icon(
                            onPressed: state.isCharacterBusy
                                ? null
                                : () => _confirmDelete(context),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('주인공 삭제'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _placeholder({bool loading = false}) {
    return Container(
      color: const Color(0xFFE5E5EA),
      child: Center(
        child: loading
            ? const CircularProgressIndicator()
            : const Icon(Icons.person, color: Color(0xFFC7C7CC), size: 56),
      ),
    );
  }
}

class _ChapterMenuButton extends StatelessWidget {
  const _ChapterMenuButton({required this.chapter});
  final ChapterResponse chapter;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<StoryDetailBloc>();
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.grey),
      tooltip: '챕터 옵션',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (value) async {
        if (value == 'edit') {
          await _showEditDialog(context, bloc);
        } else if (value == 'delete') {
          await _showDeleteDialog(context, bloc);
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.refresh, size: 18, color: Colors.purple),
              SizedBox(width: 8),
              Text('다시 만들기'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 18, color: Colors.red),
              SizedBox(width: 8),
              Text('삭제', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    StoryDetailBloc bloc,
  ) async {
    final result = await showDialog<_EditChapterResult>(
      context: context,
      builder: (_) => _EditChapterDialog(
        initialTitle: chapter.title ?? '',
        initialPrompt: chapter.userPrompt ?? '',
      ),
    );
    if (result == null) return;
    bloc.add(
      StoryDetailChapterUpdateRequested(
        chapterId: chapter.chapterId,
        userPrompt: result.userPrompt,
        title: result.title.isEmpty ? null : result.title,
      ),
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    StoryDetailBloc bloc,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('챕터를 삭제할까요?'),
        content: const Text('삭제한 챕터는 되돌릴 수 없습니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    bloc.add(StoryDetailChapterDeleteRequested(chapter.chapterId));
  }
}

class _EditChapterResult {
  const _EditChapterResult({required this.title, required this.userPrompt});
  final String title;
  final String userPrompt;
}

class _EditChapterDialog extends StatefulWidget {
  const _EditChapterDialog({
    required this.initialTitle,
    required this.initialPrompt,
  });
  final String initialTitle;
  final String initialPrompt;

  @override
  State<_EditChapterDialog> createState() => _EditChapterDialogState();
}

class _EditChapterDialogState extends State<_EditChapterDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _promptCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.initialTitle);
    _promptCtrl = TextEditingController(text: widget.initialPrompt);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _promptCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('챕터 다시 만들기'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '새로운 프롬프트로 챕터를 다시 생성합니다.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: '제목 (선택)',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _promptCtrl,
              maxLines: 4,
              minLines: 3,
              decoration: const InputDecoration(
                labelText: '프롬프트',
                hintText: '어떤 이야기로 다시 만들까요?',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _promptCtrl,
          builder: (_, value, _) {
            final enabled = value.text.trim().isNotEmpty;
            return TextButton(
              onPressed: enabled
                  ? () => Navigator.of(context).pop(
                      _EditChapterResult(
                        title: _titleCtrl.text.trim(),
                        userPrompt: _promptCtrl.text.trim(),
                      ),
                    )
                  : null,
              child: const Text('다시 만들기'),
            );
          },
        ),
      ],
    );
  }
}

