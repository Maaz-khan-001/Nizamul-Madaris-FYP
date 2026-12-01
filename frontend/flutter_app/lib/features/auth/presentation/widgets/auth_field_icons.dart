import 'package:flutter/material.dart';

import '../../../../theme/app_theme_tokens.dart';

class AuthFieldIcons {
  AuthFieldIcons._();

  static const double _size = 20;

  static Widget get email => _icon(Icons.email_outlined);
  static Widget get password => _icon(Icons.lock_outline_rounded);
  static Widget get person => _icon(Icons.person_outline_rounded);
  static Widget get phone => _icon(Icons.phone_outlined);
  static Widget get whatsapp => _icon(Icons.chat_outlined);
  static Widget get institution => _icon(Icons.account_balance_outlined);
  static Widget get address => _icon(Icons.location_on_outlined);
  static Widget get district => _icon(Icons.map_outlined);
  static Widget get year => _icon(Icons.calendar_today_outlined);
  static Widget get board => _icon(Icons.verified_outlined);
  static Widget get qualifications => _icon(Icons.school_outlined);
  static Widget get experience => _icon(Icons.work_history_outlined);
  static Widget get bio => _icon(Icons.notes_outlined);
  static Widget get security => _icon(Icons.security_outlined);
  static Widget get recovery => _icon(Icons.key_outlined);

  static Widget _icon(IconData data) =>
      Icon(data, size: _size, color: AppColors.textTertiary);
}
