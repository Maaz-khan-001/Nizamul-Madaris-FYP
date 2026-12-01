import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NizamMark extends StatelessWidget {
  const NizamMark({super.key, this.size = 64, this.semanticsLabel});

  final double size;

  final String? semanticsLabel;

  static const _asset = 'assets/branding/logo/nizam_ul_madaris_mark.svg';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      _asset,
      width: size,
      height: size,
      semanticsLabel: semanticsLabel ?? 'Nizam ul Madaris',
      fit: BoxFit.contain,
    );
  }
}
