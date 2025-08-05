import 'dart:convert';
import 'package:food_hygiene_app/data/models/subscription_plan_model.dart';
import 'package:http/http.dart' as http;

class SubscriptionService {
  static const String _stripeApiKey = 'pk_test_51Lxxxxxxxxxxxxxxxxxxxxxxxxxxxx';
  static const String _stripeApiUrl = 'https://api.stripe.com/v1';

  // Create a Stripe customer
  static Future<Map<String, dynamic>> createCustomer({
    required String email,
    required String name,
  }) async {
    final response = await http.post(
      Uri.parse('$_stripeApiUrl/customers'),
      headers: {
        'Authorization': 'Bearer $_stripeApiKey',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'email': email, 'name': name},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create customer: ${response.body}');
    }
  }

  // Create a subscription
  static Future<Map<String, dynamic>> createSubscription({
    required String customerId,
    required String priceId,
    String? paymentMethodId,
  }) async {
    final response = await http.post(
      Uri.parse('$_stripeApiUrl/subscriptions'),
      headers: {
        'Authorization': 'Bearer $_stripeApiKey',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'customer': customerId, 'items[0][price]': priceId},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create subscription: ${response.body}');
    }
  }

  // Get subscription plans
  static Future<List<SubscriptionPlan>> getPlans() async {
    final response = await http.get(
      Uri.parse('$_stripeApiUrl/prices?active=true&type=recurring'),
      headers: {'Authorization': 'Bearer $_stripeApiKey'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['data'] as List)
          .map((plan) => SubscriptionPlan.fromJson(plan))
          .toList();
    } else {
      throw Exception('Failed to load plans: ${response.body}');
    }
  }

  // Cancel subscription
  static Future<Map<String, dynamic>> cancelSubscription(
    String subscriptionId,
  ) async {
    final response = await http.post(
      Uri.parse('$_stripeApiUrl/subscriptions/$subscriptionId'),
      headers: {
        'Authorization': 'Bearer $_stripeApiKey',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {'cancel_at_period_end': 'true'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to cancel subscription: ${response.body}');
    }
  }

  // Check subscription status
  static Future<Map<String, dynamic>> getSubscriptionStatus(
    String subscriptionId,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$_stripeApiUrl/subscriptions/$subscriptionId',
      ), // Fixed variable name
      headers: {'Authorization': 'Bearer $_stripeApiKey'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get subscription status: ${response.body}');
    }
  }
}