// 数据导入二级页面

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/import_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../widgets/toast.dart';

class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppStrings.importData),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.pagePadding),
        children: [
          const SizedBox(height: Spacing.md),
          _ImportOptionCard(
            icon: Icons.folder_open_outlined,
            title: AppStrings.importFromFile,
            description: AppStrings.importFromFileDesc,
            onTap: () => _handleImportFromFile(context),
          ),
          const SizedBox(height: Spacing.md),
          _ImportOptionCard(
            icon: Icons.content_paste_outlined,
            title: AppStrings.importFromText,
            description: AppStrings.importFromTextDesc,
            onTap: () => _handleImportFromText(context),
          ),
        ],
      ),
    );
  }

  Future<void> _handleImportFromFile(BuildContext context) async {
    final payload = await ShareService.instance.importFromFile();

    if (payload == null) {
      if (context.mounted) {
        ToastManager.instance.show(AppStrings.importNoFileSelected, type: ToastType.info);
      }
      return;
    }

    if (context.mounted) {
      _showImportDialog(context, payload);
    }
  }

  void _handleImportFromText(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const _ImportTextPage(),
      ),
    );
  }

  void _showImportDialog(BuildContext context, ImportPayload payload) {
    final count = payload.anniversaries.length;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.importTitle),
        content: Text(
          AppStrings.importMessage.replaceAll('{count}', '$count'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _applyImport(context, payload, ImportMode.merge);
            },
            child: Text(AppStrings.mergeImport),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _applyImport(context, payload, ImportMode.replace);
            },
            child: Text(AppStrings.replaceImport),
          ),
        ],
      ),
    );
  }

  void _applyImport(BuildContext context, ImportPayload payload, ImportMode mode) {
    final provider = context.read<AppProvider>();
    final result = provider.importAnniversaries(payload, mode);

    if (mode == ImportMode.replace) {
      ToastManager.instance.show(
        AppStrings.importReplaced.replaceAll('{count}', '${result.total}'),
      );
    } else {
      ToastManager.instance.show(
        AppStrings.importMerged.replaceAll('{count}', '${result.added}'),
      );
    }
  }
}

class _ImportOptionCard extends StatelessWidget {
  const _ImportOptionCard({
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

class _ImportTextPage extends StatefulWidget {
  const _ImportTextPage();

  @override
  State<_ImportTextPage> createState() => _ImportTextPageState();
}

class _ImportTextPageState extends State<_ImportTextPage> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleImport() {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      setState(() => _errorText = AppStrings.importTextEmpty);
      return;
    }

    final payload = ShareService.instance.importFromText(text);

    if (payload == null) {
      setState(() => _errorText = AppStrings.importInvalidJson);
      return;
    }

    // 验证通过，弹出导入确认对话框
    _showImportDialog(payload);
  }

  void _showImportDialog(ImportPayload payload) {
    final count = payload.anniversaries.length;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.importTitle),
        content: Text(
          AppStrings.importMessage.replaceAll('{count}', '$count'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppStrings.cancelled),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _applyImport(payload, ImportMode.merge);
            },
            child: Text(AppStrings.mergeImport),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _applyImport(payload, ImportMode.replace);
            },
            child: Text(AppStrings.replaceImport),
          ),
        ],
      ),
    );
  }

  void _applyImport(ImportPayload payload, ImportMode mode) {
    final provider = context.read<AppProvider>();
    final result = provider.importAnniversaries(payload, mode);

    // 返回到导入选择页面
    Navigator.of(context).pop();

    if (mode == ImportMode.replace) {
      ToastManager.instance.show(
        AppStrings.importReplaced.replaceAll('{count}', '${result.total}'),
      );
    } else {
      ToastManager.instance.show(
        AppStrings.importMerged.replaceAll('{count}', '${result.added}'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppStrings.importFromText),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(Spacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.importTextHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedForeground,
              ),
            ),
            const SizedBox(height: Spacing.md),
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  hintText: AppStrings.importTextPlaceholder,
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.mutedForeground,
                  ),
                  errorText: _errorText,
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
                    borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
                    borderSide: BorderSide(color: colors.error),
                  ),
                  contentPadding: const EdgeInsets.all(Spacing.md),
                ),
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
              ),
            ),
            const SizedBox(height: Spacing.lg),
            ElevatedButton(
              onPressed: _handleImport,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
                ),
              ),
              child: Text(AppStrings.import),
            ),
            const SizedBox(height: Spacing.md),
          ],
        ),
      ),
    );
  }
}
