// 共享 UI 原语：分段控件、标签、开关、确认弹窗、空状态、详情行

import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';

// ===== 公共工具 =====

/// 点横线边框 painter
class DashedBorderPainter extends CustomPainter {
  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.dashWidth = 4,
    this.dashSpace = 3,
    this.radius,
  });

  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double? radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius ?? ThemeTokens.radiusMd),
    );
    final path = Path()..addRRect(rrect);

    final dashPath = Path();
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final start = distance;
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        dashPath.addPath(
          metric.extractPath(start, end),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) =>
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth ||
      dashWidth != oldDelegate.dashWidth ||
      dashSpace != oldDelegate.dashSpace ||
      radius != oldDelegate.radius;
}

/// 获取分类对应的图标
IconData iconForCategory(Category c) {
  switch (c) {
    case Category.love:
      return Icons.favorite;
    case Category.birthday:
      return Icons.cake;
    case Category.festival:
      return Icons.celebration;
    case Category.study:
      return Icons.menu_book;
    case Category.work:
      return Icons.work;
    case Category.entertainment:
      return Icons.sports_esports;
    case Category.other:
      return Icons.star;
  }
}

// ===== 提醒天数选项 =====
const List<({int value, String label})> kReminderDaysOptions = [
  (value: 1, label: '1'),
  (value: 3, label: '3'),
  (value: 7, label: '7'),
  (value: 14, label: '14'),
  (value: 30, label: '30'),
];

/// 提醒天数选择器
class ReminderDaysSelect extends StatelessWidget {
  const ReminderDaysSelect({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppSelect<int>(
      value: value,
      options: kReminderDaysOptions,
      onChanged: onChanged,
    );
  }
}

/// 分段控件（用于阳历/农历、显示模式、重复等）
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.equal = false,
    this.size = SegmentedSize.md,
  });

  final List<({T value, String label})> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final bool equal;
  final SegmentedSize size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final padY = size == SegmentedSize.sm ? 6.0 : 8.0;
    return Container(
      decoration: BoxDecoration(
        color: colors.muted,
        borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (final seg in segments) ...[
            Expanded(
              flex: equal ? 1 : 0,
              child: GestureDetector(
                onTap: () => onChanged(seg.value),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: padY),
                  decoration: BoxDecoration(
                    color: value == seg.value
                        ? theme.colorScheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(ThemeTokens.radiusMd - 2),
                  ),
                  child: Center(
                    child: Text(
                      seg.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: value == seg.value
                            ? theme.colorScheme.onPrimary
                            : colors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum SegmentedSize { sm, md }

/// 圆角药丸 chip（与首页类型筛选一致样式，但不带 icon）
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : colors.muted,
            borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : colors.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }
}

/// 开关行（带标题 + 描述）
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.description,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w500)),
                if (description != null) ...[
                  const SizedBox(height: 2),
                  Text(description!,
                      style: TextStyle(fontSize: 12, color: colors.mutedForeground)),
                ],
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// 确认弹窗
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = '确定',
    this.cancelText = '取消',
    this.danger = false,
    this.actions,
  });

  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final bool danger;
  final List<DialogAction>? actions;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = '确定',
    String cancelText = '取消',
    bool danger = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => ConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        danger: danger,
      ),
    );
    return result ?? false;
  }

  /// 自定义多按钮弹窗，返回点击的按钮 index（从 0 开始），取消返回 -1
  static Future<int> showCustom(
    BuildContext context, {
    required String title,
    required String message,
    required List<DialogAction> actions,
  }) async {
    final result = await showDialog<int>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => ConfirmDialog(
        title: title,
        message: message,
        actions: actions,
      ),
    );
    return result ?? -1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final buttons = actions ??
        [
          DialogAction(label: cancelText, onTap: () => Navigator.of(context).pop(false)),
          DialogAction(
            label: confirmText,
            variant: danger ? DialogVariant.danger : DialogVariant.primary,
            onTap: () => Navigator.of(context).pop(true),
          ),
        ];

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
                if (danger) ...[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.error.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.warning_rounded, color: colors.error, size: 28),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(title,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(message,
                    style: TextStyle(fontSize: 13, color: colors.mutedForeground),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
          Container(
            height: 1,
            color: colors.border,
          ),
          if (buttons.length <= 2)
            Row(
              children: [
                for (var i = 0; i < buttons.length; i++)
                  Expanded(
                    child: _DialogButton(
                      action: buttons[i],
                      hasLeftBorder: i > 0,
                    ),
                  ),
              ],
            )
          else
            Column(
              children: [
                for (var i = 0; i < buttons.length; i++)
                  _DialogButton(
                    action: buttons[i],
                    hasTopBorder: i > 0,
                    fullWidth: true,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

enum DialogVariant { primary, danger, defaultBtn }

class DialogAction {
  const DialogAction({
    required this.label,
    required this.onTap,
    this.variant = DialogVariant.defaultBtn,
  });
  final String label;
  final VoidCallback onTap;
  final DialogVariant variant;
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.action,
    this.hasLeftBorder = false,
    this.hasTopBorder = false,
    this.fullWidth = false,
  });

  final DialogAction action;
  final bool hasLeftBorder;
  final bool hasTopBorder;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isPrimary = action.variant == DialogVariant.primary;
    final isDanger = action.variant == DialogVariant.danger;

    final color = isDanger
        ? colors.error
        : isPrimary
            ? Theme.of(context).colorScheme.primary
            : colors.mutedForeground;

    final fontWeight = isPrimary || isDanger ? FontWeight.w600 : FontWeight.w500;

    return InkWell(
      onTap: action.onTap,
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            left: hasLeftBorder ? BorderSide(color: colors.border) : BorderSide.none,
            top: hasTopBorder ? BorderSide(color: colors.border) : BorderSide.none,
          ),
        ),
        child: Center(
          child: Text(
            action.label,
            style: TextStyle(fontSize: 14, color: color, fontWeight: fontWeight),
          ),
        ),
      ),
    );
  }
}

/// 空状态
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
  });

  final IconData icon;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.primary50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 32),
          ),
          const SizedBox(height: 16),
          Text(title,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(hint,
              style: TextStyle(fontSize: 13, color: colors.mutedForeground),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// 详情页属性行
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    this.value,
    this.badge,
    this.hint,
    this.todayBadge = false,
  });

  final String label;
  final String? value;
  final String? badge;
  final String? hint;

  /// 当今日场景下，徽章使用金边框白底黑字样式
  final bool todayBadge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 15, color: colors.mutedForeground)),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    color: todayBadge ? Colors.transparent : colors.primary50,
                    borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
                    border: todayBadge
                        ? Border.all(color: const Color(0xFFC9A96E), width: 1)
                        : null,
                  ),
                  child: Text(badge!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: todayBadge ? Colors.black : theme.colorScheme.primary,
                      )),
                )
              else
                Flexible(
                  child: Text(value ?? '',
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w500),
                      textAlign: TextAlign.right),
                ),
            ],
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.info_outline, size: 14, color: colors.warning),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(hint!,
                        style: TextStyle(fontSize: 12, color: colors.warning)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 通用下拉选择（替代 select 元素）
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
  });

  final T value;
  final List<({T value, String label})> options;
  final ValueChanged<T> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: colors.input,
        borderRadius: BorderRadius.circular(ThemeTokens.radiusMd),
        border: Border.all(color: colors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down,
              color: theme.colorScheme.primary),
          style: theme.textTheme.bodyLarge,
          items: options
              .map((o) => DropdownMenuItem(value: o.value, child: Text(o.label)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

/// 底部"已经到底了"提示
class EndOfListHint extends StatelessWidget {
  const EndOfListHint({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
      child: Center(
        child: Text(
          '— 已经到底了 —',
          style: TextStyle(
            fontSize: 12,
            color: colors.mutedForeground,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
