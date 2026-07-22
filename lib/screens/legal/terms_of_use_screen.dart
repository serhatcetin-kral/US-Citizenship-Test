import 'package:flutter/material.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Use'),
        centerTitle: true,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Terms of Use',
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
              'By using US Citizenship Test, you agree to these Terms of Use.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Educational Purpose',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'The app is provided for educational and study purposes only. '
                  'It is intended to help users prepare for the United States naturalization civics test.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'No Government Affiliation',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'This app is not affiliated with, endorsed by, or operated by '
                  'the United States government or U.S. Citizenship and Immigration Services.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Accuracy of Information',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'We try to provide accurate and useful study content. '
                  'However, laws, government officials, test procedures, and official answers may change. '
                  'Users should verify important information using official USCIS resources.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'No Guarantee of Test Results',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Using this app does not guarantee that a user will pass the naturalization interview or civics test.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Acceptable Use',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Users may not misuse the app, attempt to damage it, copy protected content, '
                  'or use it for unlawful purposes.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Limitation of Liability',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'The app is provided as available without guarantees. '
                  'The developer is not responsible for losses resulting from reliance on app content.',
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Changes to These Terms',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'These Terms of Use may be updated when app features, policies, or legal requirements change.',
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