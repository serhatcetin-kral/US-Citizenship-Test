import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TestGuideScreen extends StatelessWidget {
  const TestGuideScreen({super.key});

  Future<void> _openUSCIS() async {
    final uri = Uri.parse(
      'https://www.uscis.gov/citizenship',
    );

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  void _showInfo(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Color color,
        required String text,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              24,
              4,
              24,
              28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.55,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      appBar: AppBar(
        title: const Text(
          'Test Guide',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            10,
            16,
            24,
          ),
          children: [
            // =====================================
            // HEADER
            // =====================================

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0D47A1),
                    Color(0xFF1976D2),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Column(
                children: [
                  Text(
                    '🇺🇸',
                    style: TextStyle(
                      fontSize: 52,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    'Know What to Expect',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  SizedBox(height: 7),

                  Text(
                    'Prepare for your naturalization interview and test.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFE7F0FF),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // =====================================
            // IMPORTANT TEST VERSION
            // =====================================

            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFF0D8A5),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_rounded,
                    color: Color(0xFFB7791F),
                    size: 26,
                  ),

                  SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Know Your Test Version',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF80530F),
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          'USCIS currently uses different civics test versions. Check which test applies to your naturalization case before studying.',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: Color(0xFF6B5A3A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            const _SectionTitle(
              title: 'Naturalization Test',
            ),

            const SizedBox(height: 12),

            // CIVICS

            _GuideCard(
              icon: Icons.account_balance_rounded,
              title: 'Civics Test',
              subtitle: 'U.S. government and history',
              color: const Color(0xFF1565C0),
              onTap: () {
                _showInfo(
                  context,
                  title: 'Civics Test',
                  icon: Icons.account_balance_rounded,
                  color: const Color(0xFF1565C0),
                  text:
                  'The civics test is oral. USCIS asks questions about American government and history.\n\n'
                      'For the 2025 civics test, USCIS uses a bank of 128 questions. The officer asks up to 20 questions and you must answer at least 12 correctly to pass.\n\n'
                      'Some answers can change after elections or appointments, so always check current USCIS test updates.',
                );
              },
            ),

            _GuideCard(
              icon: Icons.record_voice_over_rounded,
              title: 'Speaking Test',
              subtitle: 'English during your interview',
              color: const Color(0xFF7B4FA3),
              onTap: () {
                _showInfo(
                  context,
                  title: 'Speaking Test',
                  icon: Icons.record_voice_over_rounded,
                  color: const Color(0xFF7B4FA3),
                  text:
                  'Your ability to speak English is evaluated during the naturalization interview.\n\n'
                      'The USCIS officer evaluates your English as you answer questions about your Form N-400 application and your eligibility for naturalization.',
                );
              },
            ),

            _GuideCard(
              icon: Icons.menu_book_rounded,
              title: 'Reading Test',
              subtitle: 'Read an English sentence',
              color: const Color(0xFF15945A),
              onTap: () {
                _showInfo(
                  context,
                  title: 'Reading Test',
                  icon: Icons.menu_book_rounded,
                  color: const Color(0xFF15945A),
                  text:
                  'You will be given up to three sentences to read in English.\n\n'
                      'You must correctly read one of the three sentences to demonstrate your ability to read English.',
                );
              },
            ),

            _GuideCard(
              icon: Icons.edit_rounded,
              title: 'Writing Test',
              subtitle: 'Write an English sentence',
              color: const Color(0xFFE97818),
              onTap: () {
                _showInfo(
                  context,
                  title: 'Writing Test',
                  icon: Icons.edit_rounded,
                  color: const Color(0xFFE97818),
                  text:
                  'You will be given up to three sentences to write in English.\n\n'
                      'You must correctly write one of the three dictated sentences to demonstrate your ability to write English.',
                );
              },
            ),

            const SizedBox(height: 24),

            const _SectionTitle(
              title: 'Before Your Interview',
            ),

            const SizedBox(height: 12),

            _GuideCard(
              icon: Icons.checklist_rounded,
              title: 'Interview Tips',
              subtitle: 'Prepare before your appointment',
              color: const Color(0xFF00838F),
              onTap: () {
                _showInfo(
                  context,
                  title: 'Interview Tips',
                  icon: Icons.checklist_rounded,
                  color: const Color(0xFF00838F),
                  text:
                  'Review your Form N-400 before the interview and be prepared to answer questions about your application and background.\n\n'
                      'Bring your interview appointment notice, Permanent Resident Card, state-issued identification, and applicable passports and travel documents. Other documents may also be required depending on your case.\n\n'
                      'Follow the instructions on your USCIS appointment notice.',
                );
              },
            ),

            _GuideCard(
              icon: Icons.accessibility_new_rounded,
              title: 'Exceptions & Accommodations',
              subtitle: '50/20, 55/15, 65/20 and more',
              color: const Color(0xFFE5394F),
              onTap: () {
                _showInfo(
                  context,
                  title: 'Exceptions & Accommodations',
                  icon: Icons.accessibility_new_rounded,
                  color: const Color(0xFFE5394F),
                  text:
                  'Some applicants may qualify for exceptions to the English requirement.\n\n'
                      '50/20: Age 50 or older with at least 20 years as a lawful permanent resident.\n\n'
                      '55/15: Age 55 or older with at least 15 years as a lawful permanent resident.\n\n'
                      '65/20: Age 65 or older with at least 20 years as a lawful permanent resident may receive special consideration for the civics test.\n\n'
                      'Medical exceptions and disability accommodations may also be available. Check USCIS for the requirements that apply to your situation.',
                );
              },
            ),

            const SizedBox(height: 26),

            // =====================================
            // OFFICIAL USCIS
            // =====================================

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3FF),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF1565C0),
                    size: 32,
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Official USCIS Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Test requirements and some civics answers can change. Check USCIS for the latest official information.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: Color(0xFF5B6573),
                    ),
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _openUSCIS,
                      icon: const Icon(
                        Icons.open_in_new_rounded,
                      ),
                      label: const Text(
                        'Visit USCIS',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        padding:
                        const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// SECTION TITLE
// ==========================================

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Color(0xFF172B4D),
      ),
    );
  }
}

// ==========================================
// GUIDE CARD
// ==========================================

class _GuideCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _GuideCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 10,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              border: Border.all(
                color: const Color(0xFFE7EBF0),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.11),
                    borderRadius:
                    BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 26,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF707986),
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}