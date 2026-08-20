// 设置 —— 主题切换 + 通知开关 + 通用设置 + 数据导入/导出 + 关于

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anniversary.dart';
import '../models/enums.dart';
import '../models/settings.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../widgets/primitives.dart';
import '../widgets/toast.dart';
import 'export_screen.dart';
import 'import_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _getExpiredCount(List<Anniversary> items) {
    final now = today();
    return items.where((a) {
      if (a.repeat != Repeat.none) return false;
      if (a.status != AnniversaryStatus.active) return false;
      final effectiveDate = getEffectiveNextDate(a);
      return effectiveDate.isBefore(now) || daysBetween(now, effectiveDate) < 0;
    }).length;
  }

  Future<void> _handleShowPastDataToggle(BuildContext context, AppProvider provider, AppSettings settings) async {
    if (settings.showPastTab) {
      // 关闭，直接设置
      provider.setShowPastTab(false);
      return;
    }

    // 开启，检查是否有过期数据
    final expiredCount = _getExpiredCount(provider.anniversaries);
    
    if (expiredCount > 0) {
      // 有数据，弹出确认对话框
      final confirmed = await ConfirmDialog.showCustom(
        context,
        title: AppStrings.showPastConfirmTitle,
        message: AppStrings.showPastConfirmMessage.replaceAll('{count}', '$expiredCount'),
        actions: [
          DialogAction(
            label: AppStrings.cancelled,
            onTap: () => Navigator.of(context).pop(-1),
          ),
          DialogAction(
            label: AppStrings.enableConfirm,
            onTap: () => Navigator.of(context).pop(0),
          ),
        ],
      );
      if (confirmed == 0) {
        provider.setShowPastTab(true);
      }
    } else {
      // 无数据，弹出提示对话框
      final confirmed = await ConfirmDialog.showCustom(
        context,
        title: AppStrings.showPastNoDataTitle,
        message: AppStrings.showPastNoDataMessage,
        actions: [
          DialogAction(
            label: AppStrings.cancelled,
            onTap: () => Navigator.of(context).pop(-1),
          ),
          DialogAction(
            label: AppStrings.continueEnable,
            onTap: () => Navigator.of(context).pop(0),
          ),
        ],
      );
      if (confirmed == 0) {
        provider.setShowPastTab(true);
      }
    }
  }

  Future<bool?> _showClearDataDialog(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) {
        final theme = Theme.of(context);
        final colors = context.colors;
        return Dialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colors.error.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.warning_rounded,
                          color: colors.error, size: 28),
                    ),
                    const SizedBox(height: 12),
                    Text(AppStrings.clearConfirmTitle,
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  AppStrings.clearConfirmMessage,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.mutedForeground,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.of(context).pop(false),
                        child: Text(AppStrings.cancelled),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.error,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () =>
                            Navigator.of(context).pop(true),
                        child: Text(AppStrings.confirm),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final settings = provider.settings;
    final theme = Theme.of(context);
    final colors = context.colors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, Spacing.pagePaddingBottom),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: Spacing.md),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            child: Text(AppStrings.settings, style: theme.textTheme.titleMedium),
          ),
          _SectionHeader(title: AppStrings.themeStyle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.pagePadding),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: Spacing.md,
              crossAxisSpacing: Spacing.md,
              childAspectRatio: 1.15,
              children: [
                for (final t in [
                  (ThemeName.warm, AppStrings.warmTheme, AppStrings.warmDesc,
                      ThemePreviewType.warm, const Color(0xFFE8734A)),
                  (ThemeName.minimal, AppStrings.minimalTheme, AppStrings.minimalDesc,
                      ThemePreviewType.solid, const Color(0xFF4D9B8C)),
                  (ThemeName.colorful, AppStrings.colorfulTheme, AppStrings.colorfulDesc,
                      ThemePreviewType.rainbow, null),
                  (ThemeName.dark, AppStrings.darkTheme, AppStrings.darkDesc,
                      ThemePreviewType.dark, null),
                ])
                  _ThemeCard(
                    name: t.$2,
                    desc: t.$3,
                    previewType: t.$4,
                    previewColor: t.$5,
                    active: settings.theme == t.$1,
                    onTap: () {
                      context.read<AppProvider>().setTheme(t.$1);
                      ToastManager.instance
                          .show(AppStrings.themeSwitched.replaceAll('{name}', t.$2));
                    },
                    theme: theme,
                    colors: colors,
                  ),
              ],
            ),
          ),
          _SectionHeader(title: AppStrings.notificationSettings),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: Spacing.pagePadding),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                SwitchRow(
                  title: AppStrings.systemNotification,
                  description: AppStrings.systemNotificationDesc,
                  value: settings.notifications.systemNotification,
                  onChanged: (v) => provider.updateNotifications(
                    settings.notifications.copyWith(systemNotification: v),
                  ),
                ),
              ],
            ),
          ),
          _SectionHeader(title: AppStrings.generalSettings),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: Spacing.pagePadding),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                _ListRow(
                  title: AppStrings.defaultView,
                  trailing: settings.defaultView == ViewMode.list
                      ? AppStrings.list
                      : AppStrings.card,
                  onTap: () => provider.setDefaultView(
                    settings.defaultView == ViewMode.list ? ViewMode.card : ViewMode.list,
                  ),
                ),
                _Divider(),
                _ListRow(
                  title: AppStrings.showPastData,
                  onTap: () => _handleShowPastDataToggle(context, provider, settings),
                  trailingIcon: Icons.history_outlined,
                ),
                _Divider(),
                _ListRow(
                  title: AppStrings.exportData,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ExportScreen()),
                  ),
                  trailingIcon: Icons.download_outlined,
                ),
                _Divider(),
                _ListRow(
                  title: AppStrings.importData,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ImportScreen()),
                  ),
                  trailingIcon: Icons.upload_outlined,
                ),
                _Divider(),
                _ListRow(
                  title: AppStrings.syncToCloud,
                  trailing: AppStrings.comingSoon,
                  disabled: true,
                ),
                _Divider(),
                _ListRow(
                  title: AppStrings.festivalCalibration,
                  onTap: () {
                    provider.calibrateFestivals();
                    ToastManager.instance.show(AppStrings.festivalCalibrated);
                  },
                  trailingIcon: Icons.refresh,
                ),
                _Divider(),
                _ListRow(
                  title: AppStrings.clearUserData,
                  onTap: () async {
                    final confirmed = await _showClearDataDialog(context);
                    if (confirmed == true) {
                      provider.clearUserData();
                      ToastManager.instance.show(AppStrings.dataCleared);
                    }
                  },
                  trailingIcon: Icons.delete_outline,
                ),
                _Divider(),
                _ListRow(
                  title: AppStrings.about,
                  trailing: AppStrings.version,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          Spacing.pagePadding, Spacing.xl, Spacing.pagePadding, Spacing.sm),
      child: Text(title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colors.mutedForeground,
            letterSpacing: 0.6,
          )),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
        height: 1,
        color: colors.border,
        margin: const EdgeInsets.symmetric(horizontal: Spacing.pagePadding));
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({
    required this.title,
    this.trailing,
    this.trailingIcon,
    this.onTap,
    this.disabled = false,
  });
  final String title;
  final String? trailing;
  final IconData? trailingIcon;
  final VoidCallback? onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: disabled ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: Spacing.pagePadding, vertical: Spacing.md),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: disabled ? colors.mutedForeground : null,
                ),
              ),
            ),
            if (trailing != null) ...[
              Text(trailing!,
                  style: TextStyle(fontSize: 14, color: colors.mutedForeground)),
              const SizedBox(width: Spacing.xs),
            ],
            if (trailingIcon != null) ...[
              Icon(trailingIcon, size: Spacing.iconMd, color: colors.mutedForeground),
              const SizedBox(width: Spacing.xs),
            ],
            Icon(Icons.chevron_right, size: Spacing.iconMd, color: colors.mutedForeground),
          ],
        ),
      ),
    );
  }
}

/// 主题预览类型
enum ThemePreviewType { warm, solid, rainbow, dark }

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.name,
    required this.desc,
    required this.previewType,
    required this.previewColor,
    required this.active,
    required this.onTap,
    required this.theme,
    required this.colors,
  });
  final String name;
  final String desc;
  final ThemePreviewType previewType;
  final Color? previewColor;
  final bool active;
  final VoidCallback onTap;
  final ThemeData theme;
  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: active ? 1 : 0),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) {
          final borderColor = Color.lerp(
            colors.border,
            theme.colorScheme.primary,
            v,
          )!;
          final borderWidth = 1 + v;
          return Container(
            padding: const EdgeInsets.all(Spacing.md),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
              border: Border.all(
                color: borderColor,
                width: borderWidth,
              ),
              boxShadow: v > 0
                  ? [
                      BoxShadow(
                        color: Color.lerp(
                          const Color(0x00000000),
                          colors.primaryFocusRing,
                          v,
                        )!,
                        blurRadius: 8 + 8 * v,
                      ),
                    ]
                  : null,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      _ThemePreview(
                        type: previewType,
                        primaryColor: previewColor,
                        theme: theme,
                      ),
                      if (v > 0)
                        Positioned(
                          top: -6,
                          right: -6,
                          child: AnimatedScale(
                            scale: 0.5 + 0.5 * v,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check,
                                  color: theme.colorScheme.onPrimary, size: 14),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(name,
                      style:
                          const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(
                        fontSize: 11, color: colors.mutedForeground, height: 1.3),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

/// 统一的主题预览组件
class _ThemePreview extends StatelessWidget {
  const _ThemePreview({
    required this.type,
    this.primaryColor,
    required this.theme,
  });
  final ThemePreviewType type;
  final Color? primaryColor;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case ThemePreviewType.warm:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFE8734A),
            shape: BoxShape.circle,
          ),
        );
      case ThemePreviewType.solid:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: primaryColor ?? const Color(0xFF4D9B8C),
            shape: BoxShape.circle,
          ),
        );
      case ThemePreviewType.rainbow:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                theme.colorScheme.primary,
                Colors.orange,
                Colors.green,
                Colors.blue,
                theme.colorScheme.primary,
              ],
            ),
          ),
        );
      case ThemePreviewType.dark:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1412),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFFD4A853),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
    }
  }
}
