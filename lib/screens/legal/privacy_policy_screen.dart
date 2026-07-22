import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        centerTitle: true,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Policy',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Last updated: July 2026',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'US Citizenship Test respects your privacy. '
                  'This Privacy Policy explains how information is handled when you use the app.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Information Stored on Your Device',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'The app may store preferences, selected state, favorite questions, '
                  'study progress, and practice test statistics locally on your device. '
                  'This information is used to improve your experience and is not sold.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Advertising',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'The app may display advertisements provided by third-party advertising services. '
                  'Those services may collect device information or advertising identifiers '
                  'according to their own privacy policies.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Internet Access',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Some features may require internet access, including advertisements, '
                  'app updates, external legal pages, or future content updates.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Children’s Privacy',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'The app is designed for people preparing for the United States naturalization test. '
                  'The app does not knowingly request personal information from children.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Changes to This Policy',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'This Privacy Policy may be updated when app features or legal requirements change.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Contact',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'For privacy questions, please contact the app developer using the contact option in the app.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}