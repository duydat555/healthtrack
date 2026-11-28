import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/app_icons.dart';

/// Tiêu đề mục: 20 semibold. Có [onTap] thì hiện mũi tên (hoặc [actionLabel] màu thương hiệu
/// kèm mũi tên, ví dụ "Xem tất cả"). Vùng chạm cao tối thiểu 44.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onTap, this.actionLabel});

  final String title;
  final VoidCallback? onTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      header: true,
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.xs,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Row(
              children: [
                // Expanded (không phải Flexible + Spacer, vốn chia đôi chỗ trống): tiêu đề dùng hết
                // phần còn lại và chỉ xuống dòng khi thật sự thiếu chỗ, không tràn.
                Expanded(child: Text(title, style: context.text.sectionTitle)),
                if (onTap != null) ...[
                  if (actionLabel != null)
                    Flexible(
                      child: Text(
                        actionLabel!,
                        textAlign: TextAlign.end,
                        style: context.text.secondary.copyWith(
                          color: c.brandText,
                        ),
                      ),
                    ),
                  const SizedBox(width: AppSpacing.xxs),
                  Icon(
                    AppIcons.chevron,
                    color: actionLabel != null ? c.brandText : c.inkSoft,
                    size: actionLabel != null ? 14 : 22,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
