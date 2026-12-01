import 'package:flutter/material.dart';

import 'student_portfolio_screen.dart';

class MyPortfolioScreen extends StatelessWidget {
  const MyPortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StudentPortfolioScreen(studentId: 'my', isOwnView: true);
  }
}
