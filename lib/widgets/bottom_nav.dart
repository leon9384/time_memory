// 底部导航栏（3/4 项：首页 / 节日 / 过往 / 设置）

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.current,
    required this.onTap,
  });

  final NavTab current;
  final ValueChanged<NavTab> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final showPastTab = context.watch<AppProvider>().settings.showPastTab;
    final items = <_NavItem>[
      _NavItem(NavTab.home, Icons.favorite_outline, Icons.favorite, '首页'),
      _NavItem(NavTab.festivals, Icons.celebration_outlined, Icons.celebration, '节日'),
      if (showPastTab)
        _NavItem(NavTab.past, Icons.history_outlined, Icons.history, '过往'),
      _NavItem(NavTab.settings, Icons.settings_outlined, Icons.settings, '设置'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border(top: BorderSide(color: colors.border)),
        ),
        child: Row(
          children: [
            for (final it in items)
              Expanded(
                child: InkWell(
                  onTap: () => onTap(it.tab),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        current == it.tab ? it.iconActive : it.iconInactive,
                        size: 22,
                        color: current == it.tab
                            ? theme.colorScheme.primary
                            : colors.mutedForeground,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        it.label,
                        style: TextStyle(
                          fontSize: 11,
                          color: current == it.tab
                              ? theme.colorScheme.primary
                              : colors.mutedForeground,
                          fontWeight: current == it.tab
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum NavTab { home, festivals, past, settings }

class _NavItem {
  const _NavItem(this.tab, this.iconInactive, this.iconActive, this.label);
  final NavTab tab;
  final IconData iconInactive;
  final IconData iconActive;
  final String label;
}

/// 监听 AppProvider 默认视图变化（保持原 Web 版行为一致性，目前主要用于节日/首页切换）
class NavTabFromProvider extends StatelessWidget {
  const NavTabFromProvider({super.key, required this.builder});

  final Widget Function(BuildContext, NavTab) builder;

  @override
  Widget build(BuildContext context) {
    // provider 仅用于在数据变化时触发刷新，UI 真正状态由外层维护
    context.watch<AppProvider>();
    return Builder(builder: (ctx) => builder(ctx, NavTab.home));
  }
}
