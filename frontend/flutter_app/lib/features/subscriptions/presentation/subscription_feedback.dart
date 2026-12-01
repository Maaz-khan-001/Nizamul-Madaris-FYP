class SubscriptionFeedback {
  const SubscriptionFeedback._();

  static ({String title, String subtitle}) load(Object error) {
    throw UnimplementedError();
  }

  static String paymentFailure(Object error) {
    return '';
  }

  static String receiptFailure(Object error) {
    return '';
  }
}
