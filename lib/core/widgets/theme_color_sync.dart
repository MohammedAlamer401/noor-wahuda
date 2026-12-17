import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app.dart';

/// يضبط لون شريط الحالة في المتصفح/التطبيق المثبَّت (theme-color) ليطابق الشاشة،
/// فلا يظهر شريط أبيض فوق شاشة الإقلاع الليلية.
class ThemeColorSync extends StatefulWidget {
  const ThemeColorSync({super.key, required this.child, this.color});

  final Widget child;

  /// يُؤخذ من خلفية الثيم الحالي إن لم يُحدَّد.
  final Color? color;

  @override
  State<ThemeColorSync> createState() => _ThemeColorSyncState();
}

class _ThemeColorSyncState extends State<ThemeColorSync> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _apply();
  }

  @override
  void didUpdateWidget(ThemeColorSync old) {
    super.didUpdateWidget(old);
    _apply();
  }

  void _apply() {
    final c = widget.color ?? Theme.of(context).scaffoldBackgroundColor;
    SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(
        label: kAppName,
        primaryColor: c.toARGB32(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
