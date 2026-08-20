// 纪念日详情页今日专属视图
// 触发条件：isTodayArrival(ann) == true
//
// 整体三段式：顶部金线 → 居中标题区 → 底部信息卡 + 编辑按钮。

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/anniversary.dart';
import '../models/enums.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/spacing.dart';
import '../theme/tokens.dart';
import '../utils/app_strings.dart';
import '../utils/date_calculator.dart';
import '../utils/lunar_helper.dart';
import 'primitives.dart';
import 'toast.dart';
import '../screens/add_edit_screen.dart';

/// 今日专属暖金（light 主题）
const Color kTodayDetailGold = Color(0xFFC9A96E);

class TodayDetailView extends StatelessWidget {
  const TodayDetailView({super.key, required this.ann});
  final Anniversary ann;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final isDark = theme.brightness == Brightness.dark;
    final todayGold = isDark
        ? const Color(0xFFD4B872)
        : const Color(0xFFC9A96E);
    final times = getTimesPassed(ann);
    final subtitle = times <= 1
        ? AppStrings.firstAnniversary
        : AppStrings.nthAnniversary.replaceAll('{n}', '$times');

    return PopScope(
      canPop: true,
      child: Scaffold(
        body: Column(
          children: [
            _hero(context, theme, colors, todayGold, subtitle),
            Expanded(
              child: _infoCard(context, theme, colors, todayGold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero(
    BuildContext context,
    ThemeData theme,
    AppColorTokens colors,
    Color todayGold,
    String subtitle,
  ) {
    final provider = context.read<AppProvider>();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        Spacing.sm,
        MediaQuery.of(context).padding.top + Spacing.sm,
        Spacing.sm,
        Spacing.heroPaddingBottom,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors.heroGradient,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          // 顶部操作栏：返回 + 删除
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Container(
                  width: Spacing.heroBackButtonSize,
                  height: Spacing.heroBackButtonSize,
                  decoration: BoxDecoration(
                    color: colors.heroOverlay,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.arrow_back,
                      color: theme.colorScheme.primary, size: Spacing.iconXl),
                ),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              IconButton(
                icon: Container(
                  width: Spacing.heroBackButtonSize,
                  height: Spacing.heroBackButtonSize,
                  decoration: BoxDecoration(
                    color: colors.heroOverlay,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.delete_outline,
                      color: colors.error, size: Spacing.iconLg),
                ),
                onPressed: () async {
                  final ok = await ConfirmDialog.show(
                    context,
                    title: AppStrings.deleteAnniversary,
                    message:
                        AppStrings.confirmDelete.replaceAll('{name}', ann.name),
                    confirmText: AppStrings.deleteConfirm,
                    danger: true,
                  );
                  if (ok) {
                    provider.deleteAnniversary(ann.id);
                    ToastManager.instance.show(AppStrings.anniversaryDeleted);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          // 顶部金线（1pt 哑光金 30% 透明，左右各留 20pt 边距）
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 1,
              color: todayGold.withOpacity(0.30),
            ),
          ),
          const SizedBox(height: Spacing.md),
          // Hero 主区：居中三行
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.pagePadding),
            child: Column(
              children: [
                // 顶部徽章：✦ 如约而至，12pt 极细衬线体暖金色
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.heroOverlay,
                    borderRadius:
                        BorderRadius.circular(ThemeTokens.radiusFull),
                  ),
                  child: Text(
                    AppStrings.todayArrival,
                    style: GoogleFonts.notoSerifSc(
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                      color: todayGold,
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                // 第一行：名称 20pt
                Text(
                  ann.name,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 6),
                // 第二行：仪式感主标题
                Text(
                  AppStrings.todayHere,
                  style: GoogleFonts.notoSerifSc(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                // 第三行：副文案
                Text(
                  subtitle,
                  style:
                      TextStyle(fontSize: 14, color: colors.mutedForeground),
                ),
                const SizedBox(height: Spacing.md),
                // 右侧日期：2026年8月19日（中间分隔符加粗，数字用 old-style figures）
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.mutedForeground,
                      fontFeatures: const [FontFeature.enable('onum')],
                    ),
                    children: [
                      TextSpan(text: formatDateFull(ann.date)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(
    BuildContext context,
    ThemeData theme,
    AppColorTokens colors,
    Color todayGold,
  ) {
    final isLunar = ann.calendarType == CalendarType.lunar;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          Spacing.pagePadding, 0, Spacing.pagePadding, Spacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Transform.translate(
            offset: const Offset(0, Spacing.heroCardOffset),
            child: Container(
              padding: const EdgeInsets.all(Spacing.cardPaddingLg),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(ThemeTokens.radiusLg - 2),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadowLow,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 标题前加金色小点
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: todayGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(AppStrings.anniversaryInfo,
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: Spacing.sm),
                  // 分割线：虚线，左右内缩 16pt，暖金色 30% 透明
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      height: 1,
                      child: CustomPaint(
                        painter: _GoldDashedDividerPainter(
                          color: todayGold.withOpacity(0.30),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  InfoRow(label: AppStrings.anniversaryName, value: ann.name),
                  InfoRow(
                    label: isLunar
                        ? AppStrings.lunarDate
                        : AppStrings.solarDateShort,
                    value: formatDateDisplay(ann.date, ann.calendarType),
                  ),
                  InfoRow(
                    label: AppStrings.calendar,
                    badge: isLunar ? AppStrings.lunar : AppStrings.solar,
                    todayBadge: true,
                  ),
                  InfoRow(
                    label: AppStrings.category,
                    badge: kCategoryMeta[ann.category]!.label,
                    todayBadge: true,
                  ),
                  InfoRow(
                      label: AppStrings.repeatLabel,
                      value: kRepeatLabel[ann.repeat]!),
                  InfoRow(
                      label: AppStrings.timesPassed,
                      value:
                          '${getTimesPassed(ann)} ${AppStrings.timesUnit}'),
                  InfoRow(
                    label: AppStrings.firstDate,
                    value: formatDateDisplay(ann.date, ann.calendarType),
                  ),
                  if (ann.notes.isNotEmpty)
                    InfoRow(label: AppStrings.notes, value: ann.notes),
                ],
              ),
            ),
          ),
          const Spacer(),
          const SizedBox(height: Spacing.xl),
          // 编辑按钮：透明背景 + 暖金描边，按下时边框 100% 暖金
          _TodayEditButton(
            todayGold: todayGold,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AddEditScreen(editId: ann.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 今日编辑按钮 —— 透明背景 + 暖金描边，按下态边框变为 100% 不透明暖金
class _TodayEditButton extends StatefulWidget {
  const _TodayEditButton({required this.todayGold, required this.onTap});
  final Color todayGold;
  final VoidCallback onTap;

  @override
  State<_TodayEditButton> createState() => _TodayEditButtonState();
}

class _TodayEditButtonState extends State<_TodayEditButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: Spacing.buttonPaddingLargeV),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(ThemeTokens.radiusFull),
          border: Border.all(
            color: widget.todayGold.withOpacity(_pressed ? 1.0 : 0.65),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit_outlined,
                size: Spacing.iconMd, color: widget.todayGold),
            const SizedBox(width: 8),
            Text(
              AppStrings.edit,
              style: TextStyle(
                color: widget.todayGold,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 极细虚线 painter（2pt 线 / 2pt 间距）
class _GoldDashedDividerPainter extends CustomPainter {
  _GoldDashedDividerPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const dashWidth = 2.0;
    const dashSpace = 2.0;
    double startX = 0;
    final y = size.height / 2;
    while (startX < size.width) {
      final endX = (startX + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _GoldDashedDividerPainter oldDelegate) =>
      oldDelegate.color != color;
}