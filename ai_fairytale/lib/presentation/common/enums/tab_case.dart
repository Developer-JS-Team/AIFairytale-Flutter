import 'package:flutter/material.dart';

enum TabCase {
  home(title: '홈', icon: Icons.home_outlined),
  setting(title: '설정', icon: Icons.settings_outlined);

  const TabCase({required this.title, required this.icon});
  final String title;
  final IconData icon;
}
