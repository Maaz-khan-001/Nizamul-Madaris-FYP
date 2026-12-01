class PortfolioLoadFeedback {
  const PortfolioLoadFeedback({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  static bool isUnlinkedOwnRecord(Object error) {
    return false;
  }

  static PortfolioLoadFeedback forError(
    Object error, {
    String resourceEn = 'portfolio',
    String resourceUr = 'پورٹفولیو',
  }) {
    throw UnimplementedError();
  }
}
