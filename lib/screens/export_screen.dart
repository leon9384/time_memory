// 数据导出二级页面

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../widgets/toast.dart';

class ExportScreen extends StatelessWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppStrings.exportData),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.pagePadding),
        children: [
          const SizedBox(height: Spacing.md),
          _ExportOptionCard(
            icon: Icons.share_outlined,
            title: AppStrings.exportViaShare,
            description: AppStrings.exportViaShareDesc,
            onTap: () => _handleExportViaShare(context),
          ),
          const SizedBox(height: Spacing.md),
          _ExportOptionCard(
            icon: Icons.save_alt_outlined,
            title: AppStrings.exportToLocal,
            description: AppStrings.exportToLocalDesc,
            onTap: () => _handleExportToLocal(context),
          ),
          const SizedBox(height: Spacing.xl),
          _ExportHint(),
        ],
      ),
    );
  }

  Future<void> _handleExportViaShare(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final data = ShareService.instance.generateExportData(
      provider.anniversaries,
      provider.settings,
    );

    final success = await ShareService.instance.exportViaShare(data);

    if (success) {
      if (context.mounted) {
        ToastManager.instance.show(AppStrings.exportShareSuccess);
      }
    } else {
      if (context.mounted) {
        ToastManager.instance.show(AppStrings.exportFailed, type: ToastType.error);
      }
    }
  }

  Future<void> _handleExportToLocal(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final data = ShareService.instance.generateExportData(
      provider.anniversaries,
      provider.settings,
    );

    final success = await ShareService.instance.exportToLocalFile(data);

    if (success) {
      if (context.mounted) {
        ToastManager.instance.show(AppStrings.exportLocalSuccess);
      }
    } else {
      if (context.mounted) {
        ToastManager.instance.show(AppStrings.exportFailed, type: ToastType.error);
      }
    }
  }
}

class _ExportOptionCard extends StatelessWidget {
  const _ExportOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(Spacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ThemeTokens.radiusLg),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
                ),
                child: Icon(icon, color: theme.colorScheme.primary, size: 24),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: colors.mutedForeground,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: colors.info.withOpacity(0.08),
        borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: colors.info),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Text(
              AppStrings.exportHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
