// 应用根容器：底部导航 + 三个 Tab（首页 / 节日 / 过往 / 设置）

import 'package:flutter/material.dart';

import '../widgets/bottom_nav.dart';
import 'festivals_screen.dart';
import 'home_screen.dart';
import 'past_screen.dart';
import 'settings_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  NavTab _current = NavTab.home;

  void _go(NavTab tab) {
    setState(() => _current = tab);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: NavTab.values.indexOf(_current),
          children: const [
            HomeScreen(),
            FestivalsScreen(),
            PastScreen(),
            SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(current: _current, onTap: _go),
    );
  }
}
