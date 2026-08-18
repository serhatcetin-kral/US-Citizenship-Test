import 'package:flutter/material.dart';

class FlashCardFront extends StatelessWidget {
  final String question;

  const FlashCardFront({
    super.key,
    required this.question,
  });

  @override
  Widget build(BuildContext context) {
    return _CardSide(
      icon: Icons.help_outline_rounded,
      iconColor: const Color(0xFF1565C0),
      borderColor: const Color(0xFFB7D5F4),
      label: 'QUESTION',
      text: question,
      footer: 'Tap card to show answer',
    );
  }
}

class _CardSide extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final String label;
  final String text;
  final String footer;

  const _CardSide({
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.label,
    required this.text,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            iconColor.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),

      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxHeight < 360;

          return Padding(
            padding: EdgeInsets.all(
              compact ? 18 : 22,
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  size: compact ? 44 : 54,
                  color: iconColor,
                ),

                SizedBox(
                  height: compact ? 8 : 12,
                ),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 14 : 18,
                    vertical: compact ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.10),
                    borderRadius:
                    BorderRadius.circular(30),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: iconColor,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),

                SizedBox(
                  height: compact ? 10 : 16,
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics:
                    const BouncingScrollPhysics(),
                    child: Center(
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize:
                          compact ? 19 : 22,
                          fontWeight:
                          FontWeight.w700,
                          height: 1.3,
                          color:
                          const Color(0xFF263445),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(
                  height: compact ? 10 : 14,
                ),

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: iconColor,
                    borderRadius:
                    BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize:
                    MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.touch_app_rounded,
                        color: Colors.white,
                        size: 18,
                      ),

                      const SizedBox(width: 7),

                      Text(
                        footer,
                        style:
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}