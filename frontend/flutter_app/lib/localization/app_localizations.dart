import 'package:flutter/material.dart';
import 'app_strings.dart';

class AppLocalizationsDelegate extends LocalizationsDelegate<AppStrings> {
  const AppLocalizationsDelegate();

  static const supportedLocales = [Locale('en'), Locale('ur')];

  @override
  bool isSupported(Locale locale) =>
      supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) async {
    return locale.languageCode == 'ur'
        ? const UrduAppStrings()
        : const EnglishAppStrings();
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

class UrduText extends StatelessWidget {
  const UrduText(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text(text, style: style, textAlign: textAlign ?? TextAlign.right),
    );
  }
}
