import 'package:flutter/material.dart';

import '../common/enums/tab_case.dart';
import '../home/view/home_page.dart';
import '../setting/view/setting_page.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  TabCase _current = TabCase.home;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: TabCase.values.indexOf(_current),
        children: const [HomePage(), SettingPage()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: TabCase.values.indexOf(_current),
        onTap: (i) => setState(() => _current = TabCase.values[i]),
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        items: TabCase.values
            .map(
              (tab) => BottomNavigationBarItem(
                icon: Icon(tab.icon),
                label: tab.title,
              ),
            )
            .toList(),
      ),
    );
  }
}
