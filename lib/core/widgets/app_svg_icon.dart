import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// مسارات أيقونات SVG الخاصة بالتطبيق (assets/icons، شبكة 64×64).
abstract final class AppSvgIcons {
  static const _base = 'assets/icons';

  static const home = '$_base/home.svg';
  static const quran = '$_base/quran.svg';
  static const audio = '$_base/audio.svg';
  static const adhkar = '$_base/adhkar.svg';
  static const more = '$_base/more.svg';
  static const search = '$_base/search.svg';
  static const bookmark = '$_base/bookmark.svg';
  static const flag = '$_base/flag.svg';
  static const settings = '$_base/settings.svg';
  static const textSize = '$_base/text_size.svg';
  static const bell = '$_base/bell.svg';
  static const check = '$_base/check.svg';
  static const delete = '$_base/delete.svg';
  static const edit = '$_base/edit.svg';
  static const info = '$_base/info.svg';
  static const theme = '$_base/theme.svg';
  static const profile = '$_base/profile.svg';

  static const all = [
    home, quran, audio, adhkar, more, search, bookmark, flag, settings, //
    textSize, bell, check, delete, edit, info, theme, profile,
  ];
}

/// أيقونة SVG بألوانها الأصلية، والحالة غير النشطة تُعرض رمادية ([muted]).
class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon(
    this.asset, {
    super.key,
    this.size = 24,
    this.muted = false,
    this.semanticLabel,
  });

  final String asset;
  final double size;
  final bool muted;
  final String? semanticLabel;

  static const _grayscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 0.55, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset(
      asset,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
    return muted ? ColorFiltered(colorFilter: _grayscale, child: icon) : icon;
  }
}

/// شعار التطبيق (من أيقونة التصميم المعتمد).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/icon-rounded.png',
      width: size,
      height: size,
      semanticLabel: 'شعار نور وهدى',
    );
  }
}
