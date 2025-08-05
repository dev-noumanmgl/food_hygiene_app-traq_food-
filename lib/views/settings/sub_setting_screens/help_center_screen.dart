import 'package:flutter/material.dart';
import 'package:food_hygiene_app/core/colors/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.gradientStart, Colors.white, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Back button and title
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Help Center',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 16),

              // Help items
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ListView(
                    children: [
                      _buildHelpItem(
                        context,
                        'Getting Started',
                        Icons.play_circle_fill,
                        'Learn how to use the app',
                        () => _openGettingStarted(context),
                      ),
                      _buildHelpItem(
                        context,
                        'Temperature Control Guide',
                        Icons.thermostat,
                        'How to properly monitor temperatures',
                        () => _openTempGuide(context),
                      ),
                      _buildHelpItem(
                        context,
                        'Oil Tracking Guide',
                        Icons.oil_barrel,
                        'Best practices for oil management',
                        () => _openOilGuide(context),
                      ),
                      _buildHelpItem(
                        context,
                        'Contact Support',
                        Icons.contact_support,
                        'Get direct help from our team',
                        () => _contactSupport(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpItem(
    BuildContext context,
    String title,
    IconData icon,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primaryBlue, size: 30),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: onTap,
      ),
    );
  }

  void _openGettingStarted(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Getting Started Guide'),
            backgroundColor: AppColors.primaryBlue,
          ),
          body: const Center(child: Text('Getting Started Guide Content')),
        ),
      ),
    );
  }

  void _openTempGuide(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Temperature Control Guide'),
            backgroundColor: AppColors.primaryBlue,
          ),
          body: const Center(child: Text('Temperature Control Guide Content')),
        ),
      ),
    );
  }

  void _openOilGuide(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Oil Tracking Guide'),
            backgroundColor: AppColors.primaryBlue,
          ),
          body: const Center(child: Text('Oil Tracking Guide Content')),
        ),
      ),
    );
  }

  Future<void> _contactSupport(BuildContext context) async {
    final email = 'support@foodhygieneapp.com';
    final subject = 'Help with Food Hygiene App';
    final body = 'I need help with...';

    final url = Uri.parse('mailto:$email?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}');
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch email client')),
      );
    }
  }
}