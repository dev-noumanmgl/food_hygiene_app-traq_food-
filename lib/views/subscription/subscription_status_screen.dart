import 'package:flutter/material.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/data/models/user_model.dart';
import 'package:food_hygiene_app/services/subscription_service.dart';
import 'package:provider/provider.dart';

class SubscriptionStatusScreen extends StatefulWidget {
  const SubscriptionStatusScreen({Key? key}) : super(key: key);

  @override
  _SubscriptionStatusScreenState createState() => _SubscriptionStatusScreenState();
}

class _SubscriptionStatusScreenState extends State<SubscriptionStatusScreen> {
  Map<String, dynamic>? _subscription;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSubscription();
  }

  Future<void> _loadSubscription() async {
    try {
      final user = Provider.of<UserModel>(context, listen: false);
      if (user.subscriptionId != null) {
        final subscription = await SubscriptionService.getSubscriptionStatus(
          user.subscriptionId!,
        );
        setState(() {
          _subscription = subscription;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _error = 'No active subscription';
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelSubscription() async {
    if (_subscription == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Subscription'),
        content: const Text(
            'Are you sure you want to cancel your subscription?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      await SubscriptionService.cancelSubscription(_subscription!['id']);
      await _loadSubscription(); // Refresh status
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subscription cancelled')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscription Status'),
        backgroundColor: AppColors.primaryBlue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _subscription == null
                  ? const Center(child: Text('No active subscription'))
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Current Plan',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _subscription!['plan']['nickname'] ??
                                        'Unknown Plan',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Status: ${_subscription!['status']}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Next Payment: ${_formatDate(_subscription!['current_period_end'])}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          if (_subscription!['status'] != 'canceled')
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                ),
                                onPressed: _cancelSubscription,
                                child: const Text(
                                  'Cancel Subscription',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
    );
  }

  String _formatDate(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000)
        .toString()
        .substring(0, 10);
  }
}