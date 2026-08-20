// 轻量 Toast 提示（Overlay + 队列）

import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';

enum ToastType { success, error, info }

class ToastManager {
  ToastManager._();
  static final ToastManager instance = ToastManager._();

  final List<ToastItem> _items = [];
  final StreamController<List<ToastItem>> _controller =
      StreamController<List<ToastItem>>.broadcast();

  Stream<List<ToastItem>> get stream => _controller.stream;
  List<ToastItem> get items => List.unmodifiable(_items);

  void show(String message, {ToastType type = ToastType.success}) {
    final id = DateTime.now().microsecondsSinceEpoch;
    final item = ToastItem(id: id, message: message, type: type);
    _items.insert(0, item);
    _controller.add(List.from(_items));
    Timer(const Duration(milliseconds: 2200), () {
      _items.removeWhere((e) => e.id == id);
      _controller.add(List.from(_items));
    });
  }
}

class ToastItem {
  const ToastItem({required this.id, required this.message, required this.type});
  final int id;
  final String message;
  final ToastType type;
}

class ToastHost extends StatelessWidget {
  const ToastHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: SafeArea(
            bottom: false,
            child: StreamBuilder<List<ToastItem>>(
              stream: ToastManager.instance.stream,
              initialData: const [],
              builder: (context, snapshot) {
                final items = snapshot.data ?? const [];
                return Column(
                  children: [
                    for (final it in items) _ToastCard(item: it),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({required this.item});
  final ToastItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = item.type == ToastType.success
        ? colors.success
        : item.type == ToastType.error
            ? colors.error
            : colors.info;
    final icon = item.type == ToastType.success
        ? Icons.check_circle_outline
        : item.type == ToastType.error
            ? Icons.error_outline
            : Icons.info_outline;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(ThemeTokens.radiusLg - 2),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(color: colors.shadowLow, blurRadius: 12, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.message,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
