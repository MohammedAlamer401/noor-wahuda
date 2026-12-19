import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app.dart';
import '../../app/web_chrome_stub.dart' if (dart.library.js_interop) '../../app/web_chrome_web.dart';
import 'settings_kit.dart';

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

  String? _restore;

  @override
  void dispose() {
    // عند مغادرة شاشة بلون خاص (الإقلاع الليلي) يعود شريط الحالة للون الخلفية الزجاجية.
    if (_restore != null && widget.color != null) setAppChrome(_restore!);
    super.dispose();
  }

  String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  void _apply() {
    final theme = Theme.of(context);
    final glass = GlassBackdrop.topColor(theme.brightness == Brightness.dark, theme.colorScheme.primary);
    _restore = _hex(glass);
    final c = widget.color ?? glass;
    setAppChrome(_hex(c));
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
