import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/di/injection.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/user_service.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/setting_bloc.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingBloc(userService: getIt<UserService>())
        ..add(const SettingProfileRequested()),
      child: const _SettingView(),
    );
  }
}

class _SettingView extends StatelessWidget {
  const _SettingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _ProfileSection(),
              const SizedBox(height: 20),
              _MenuSection(),
              const SizedBox(height: 20),
              _LogoutButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingBloc, SettingState>(
      buildWhen: (p, c) =>
          p.profileImageUrl != c.profileImageUrl ||
          p.nickname != c.nickname ||
          p.loginId != c.loginId,
      builder: (context, state) {
        final bloc = context.read<SettingBloc>();
        return Container(
          width: double.infinity,
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: Column(
            children: [
              GestureDetector(
                onTap: () async {
                  final picker = ImagePicker();
                  final image = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 80,
                  );
                  if (image == null) return;
                  bloc.add(SettingProfileImagePicked(image.path));
                },
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: ClipOval(
                    child: (state.profileImageUrl ?? '').isEmpty
                        ? _placeholder()
                        : CachedNetworkImage(
                            imageUrl: state.profileImageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => _placeholder(),
                            errorWidget: (_, _, _) => _placeholder(),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                state.nickname.isEmpty ? '닉네임' : state.nickname,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                state.loginId.isEmpty ? 'loginId' : state.loginId,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFE5E5EA),
      child: const Center(
        child: Icon(Icons.person, size: 60, color: Color(0xFFC7C7CC)),
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: BlocBuilder<SettingBloc, SettingState>(
          builder: (context, state) {
            final bloc = context.read<SettingBloc>();
            return Column(
              children: [
                _MenuHeader(
                  icon: Icons.person_outline,
                  title: '기본정보 수정',
                  expanded: state.isProfileExpanded,
                  onTap: () => bloc.add(
                    const SettingProfileExpandedToggled(),
                  ),
                ),
                if (state.isProfileExpanded) _ProfileEditContent(),
                const Divider(indent: 20, endIndent: 20, height: 0),
                _MenuHeader(
                  icon: Icons.lock_outline,
                  title: '비밀번호 수정',
                  expanded: state.isPasswordExpanded,
                  onTap: () => bloc.add(
                    const SettingPasswordExpandedToggled(),
                  ),
                ),
                if (state.isPasswordExpanded) _PasswordEditContent(),
                const Divider(indent: 20, endIndent: 20, height: 0),
                InkWell(
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('회원 탈퇴'),
                        content: const Text(
                          '정말로 탈퇴하시겠습니까?\n탈퇴 시 모든 데이터가 삭제되며 복구할 수 없습니다.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('취소'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text(
                              '탈퇴',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                    if (ok != true || !context.mounted) return;
                    await showDialog<void>(
                      context: context,
                      builder: (_) => const _WithdrawDialog(),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(0x1AFF0000),
                          child: Icon(
                            Icons.logout,
                            size: 18,
                            color: Colors.red,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          '회원 탈퇴',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader({
    required this.icon,
    required this.title,
    required this.expanded,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.purple.withValues(alpha: 0.1),
              child: Icon(icon, color: Colors.purple, size: 18),
            ),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontSize: 16)),
            const Spacer(),
            Icon(
              expanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileEditContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingBloc, SettingState>(
      builder: (context, state) {
        final bloc = context.read<SettingBloc>();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SettingLabel('아이디'),
              const SizedBox(height: 4),
              _SettingTextField(
                value: state.loginId,
                onChanged: (_) {},
                enabled: false,
              ),
              const SizedBox(height: 8),
              const _SettingLabel('닉네임'),
              const SizedBox(height: 4),
              _SettingTextField(
                value: state.editNickname,
                onChanged: (v) =>
                    bloc.add(SettingEditNicknameChanged(v)),
              ),
              const SizedBox(height: 8),
              const _SettingLabel('이메일'),
              const SizedBox(height: 4),
              _SettingTextField(
                value: state.editEmail,
                onChanged: (v) => bloc.add(SettingEditEmailChanged(v)),
              ),
              if (state.successMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.successMessage!,
                    style: const TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ),
              if (state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: _ActionButton(
                  title: '저장',
                  isLoading: state.isLoading,
                  onPressed: () => bloc.add(
                    const SettingProfileUpdateSubmitted(),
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

class _PasswordEditContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingBloc, SettingState>(
      builder: (context, state) {
        final bloc = context.read<SettingBloc>();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SettingLabel('현재 비밀번호'),
              const SizedBox(height: 4),
              _SettingTextField(
                value: state.currentPassword,
                onChanged: (v) =>
                    bloc.add(SettingCurrentPasswordChanged(v)),
                obscure: true,
              ),
              const SizedBox(height: 8),
              const _SettingLabel('새 비밀번호'),
              const SizedBox(height: 4),
              _SettingTextField(
                value: state.newPassword,
                onChanged: (v) => bloc.add(SettingNewPasswordChanged(v)),
                obscure: true,
              ),
              const SizedBox(height: 8),
              const _SettingLabel('새 비밀번호 확인'),
              const SizedBox(height: 4),
              _SettingTextField(
                value: state.newPasswordConfirm,
                onChanged: (v) =>
                    bloc.add(SettingNewPasswordConfirmChanged(v)),
                obscure: true,
              ),
              if (state.newPasswordConfirm.isNotEmpty &&
                  !state.isPasswordMatch)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    '비밀번호가 일치하지 않습니다.',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              if (state.successMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.successMessage!,
                    style: const TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ),
              if (state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: _ActionButton(
                  title: '변경',
                  isLoading: state.isLoading,
                  onPressed: () => bloc.add(
                    const SettingPasswordChangeSubmitted(),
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

class _SettingLabel extends StatelessWidget {
  const _SettingLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, color: Colors.black),
    );
  }
}

class _SettingTextField extends StatefulWidget {
  const _SettingTextField({
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.obscure = false,
  });
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final bool obscure;

  @override
  State<_SettingTextField> createState() => _SettingTextFieldState();
}

class _SettingTextFieldState extends State<_SettingTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _SettingTextField oldWidget) {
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
      obscureText: widget.obscure,
      style: TextStyle(
        color: widget.enabled ? Colors.black : Colors.grey,
      ),
      decoration: InputDecoration(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        isDense: true,
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.title,
    required this.isLoading,
    required this.onPressed,
  });
  final String title;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70,
      height: 36,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.purple,
          padding: EdgeInsets.zero,
          shape: const StadiumBorder(),
        ),
        child: isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

class _WithdrawDialog extends StatefulWidget {
  const _WithdrawDialog();

  @override
  State<_WithdrawDialog> createState() => _WithdrawDialogState();
}

class _WithdrawDialogState extends State<_WithdrawDialog> {
  final _passwordCtrl = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final password = _passwordCtrl.text;
    if (password.isEmpty) {
      setState(() => _errorMessage = '비밀번호를 입력해주세요.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final res = await getIt<AuthService>().withdraw(password);
      if (!mounted) return;
      if (res.success) {
        Navigator.of(context).pop();
        context.read<AuthBloc>().add(const AuthLoggedOut());
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = res.message ?? '탈퇴에 실패했습니다.';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final status = e.response?.statusCode;
      setState(() {
        _isSubmitting = false;
        _errorMessage = status == 400 || status == 401
            ? '비밀번호가 올바르지 않습니다.'
            : '탈퇴 중 오류가 발생했습니다. (${status ?? e.type.name})';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = '알 수 없는 오류가 발생했습니다.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('비밀번호 확인'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '회원 탈퇴를 진행하려면 비밀번호를 입력해주세요.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordCtrl,
            obscureText: true,
            autofocus: true,
            enabled: !_isSubmitting,
            decoration: const InputDecoration(
              labelText: '비밀번호',
              border: OutlineInputBorder(),
            ),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        TextButton(
          onPressed: _isSubmitting ? null : _submit,
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('탈퇴'),
        ),
      ],
    );
  }
}

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.read<AuthBloc>().add(const AuthLoggedOut()),
          child: const SizedBox(
            width: double.infinity,
            height: 50,
            child: Center(
              child: Text(
                '로그아웃',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
