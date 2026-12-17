import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

/// ترويسة شاشة التبويب: عنوان كبير وسطر وصف اختياري وإجراء اختياري.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.style(
                  26,
                  FontWeight.w700,
                  color: p.textPrimary,
                  height: 1.4,
                ),
              ),
              if (subtitle != null)
                Text(subtitle!, style: context.text.caption),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// دائرة بحجم ثابت تحمل رقماً (للسور والأجزاء).
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.value, {super.key, this.gold = false});

  final String value;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gold ? p.accentSoft : p.primarySoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        value,
        style: AppTextStyles.tabular(
          AppTextStyles.style(
            14,
            FontWeight.w700,
            color: gold ? p.onAccentSoft : p.primaryDark,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}
