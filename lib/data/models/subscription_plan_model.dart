


















class SubscriptionPlan {
  final String id;
  final String name;
  final String description;
  final int amount;
  final String currency;
  final String interval;
  final String intervalCount;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.amount,
    required this.currency,
    required this.interval,
    required this.intervalCount,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'],
      name: json['nickname'] ?? 'Unnamed Plan',
      description: json['product'] is String ? '' : json['product']['description'] ?? '',
      amount: json['unit_amount'] ?? 0,
      currency: json['currency'] ?? 'usd',
      interval: json['recurring']['interval'],
      intervalCount: json['recurring']['interval_count'].toString(),
    );
  }

  String get formattedPrice {
    final amountInDollars = amount / 100;
    return '\$$amountInDollars/${interval.toLowerCase()}';
  }
}