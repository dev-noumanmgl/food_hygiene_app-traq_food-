import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:food_hygiene_app/data/models/user_model.dart';
import 'package:food_hygiene_app/view_models/auth_view_model.dart';
import 'package:food_hygiene_app/views/settings/sub_setting_screens/change_email_screen.dart';
import 'package:food_hygiene_app/views/settings/sub_setting_screens/change_password_screen.dart';
import 'package:food_hygiene_app/views/settings/sub_setting_screens/feedback_screen.dart';
import 'package:food_hygiene_app/views/settings/sub_setting_screens/help_center_screen.dart';
import 'package:food_hygiene_app/views/settings/sub_setting_screens/privacy_policy_screen.dart';
import 'package:food_hygiene_app/views/settings/sub_setting_screens/terms_and_conditions_screen.dart';
import 'package:food_hygiene_app/views/subscription/subscription_screen.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primaryBlue,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: FutureBuilder<UserModel?>(
        future: authService.getCurrentUser(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = snapshot.data;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // User Profile Section
                _buildUserProfile(user),
                const SizedBox(height: 24),

                // Subscription Section
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.subscriptions, 
                            color: AppColors.primaryBlue),
                        title: const Text('Subscription'),
                        subtitle: Text(
                          user?.subscriptionStatus?.toUpperCase() ?? 'INACTIVE',
                          style: TextStyle(
                            color: user?.subscriptionStatus == 'active'
                                ? Colors.green
                                : Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stripe\'s Api required to use that feature')),
        );
                        },
                      ),
                      if (user?.subscriptionStatus == 'active') ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: Icon(Icons.calendar_today, 
                              color: AppColors.primaryBlue),
                          title: const Text('Next Billing Date'),
                          subtitle: Text(
                            user?.subscriptionExpiry != null
                                ? '${user?.subscriptionExpiry!.day}/${user?.subscriptionExpiry!.month}/${user?.subscriptionExpiry!.year}'
                                : 'Not available',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Account Settings Section
                _buildSectionTitle('Account Settings'),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildSettingsTile(
                        context,
                        Icons.password,
                        'Change Password',
                        () => _navigateTo(context, const ChangePasswordScreen()),
                      ),
                      const Divider(height: 1),
                      _buildSettingsTile(
                        context,
                        Icons.email,
                        'Change Email',
                        () => _navigateTo(context, const ChangeEmailScreen()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Support Section
                _buildSectionTitle('Support'),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildSettingsTile(
                        context,
                        Icons.help,
                        'Help Center',
                        () => _navigateTo(context, const HelpCenterScreen()),
                      ),
                      const Divider(height: 1),
                      _buildSettingsTile(
                        context,
                        Icons.feedback,
                        'Send Feedback',
                        () => _navigateTo(context, const FeedbackScreen()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Legal Section
                _buildSectionTitle('Legal'),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildSettingsTile(
                        context,
                        Icons.privacy_tip,
                        'Privacy Policy',
                        () => _navigateTo(context, const PrivacyPolicyScreen()),
                      ),
                      const Divider(height: 1),
                      _buildSettingsTile(
                        context,
                        Icons.description,
                        'Terms & Conditions',
                        () => _navigateTo(context, const TermsAndConditionsScreen()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _confirmLogout(context, authService),
                    child: const Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserProfile(UserModel? user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppColors.primaryBlue.withOpacity(0.2),
          child: Icon(
            Icons.person,
            size: 30,
            color: AppColors.primaryBlue,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user?.fullName ?? 'Guest User',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user?.email ?? 'guest@example.com',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.darkGrey,
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryBlue),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }


void _confirmLogout(BuildContext context, AuthViewModel authService) {
  showCupertinoDialog(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: const Text('Log Out'),
      content: const Text('Are you sure you want to log out?'),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () {
            authService.logout();
            Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
          },
          child: const Text('Log Out'),
        ),
      ],
    ),
  );
}

}