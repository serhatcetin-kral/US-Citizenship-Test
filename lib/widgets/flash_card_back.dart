import 'package:flutter/material.dart';

class FlashCardBack extends StatelessWidget {
  final List<String> answers;

  const FlashCardBack({
    super.key,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.green.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.green.shade200,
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
                  Icons.check_circle_outline_rounded,
                  size: compact ? 44 : 54,
                  color: const Color(0xFF15945A),
                ),

                SizedBox(
                  height: compact ? 8 : 12,
                ),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                    compact ? 14 : 18,
                    vertical:
                    compact ? 6 : 8,
                  ),
                  decoration: BoxDecoration(
                    color:
                    const Color(0xFFE9F8EF),
                    borderRadius:
                    BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'ANSWER',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                      FontWeight.w800,
                      color: Color(0xFF117443),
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
                    child: Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: answers
                          .map(
                            (answer) => Padding(
                          padding:
                          const EdgeInsets.symmetric(
                            vertical: 5,
                          ),
                          child: Text(
                            '• $answer',
                            textAlign:
                            TextAlign.center,
                            style: TextStyle(
                              fontSize:
                              compact
                                  ? 17
                                  : 20,
                              fontWeight:
                              FontWeight.w700,
                              height: 1.3,
                              color:
                              const Color(
                                0xFF263445,
                              ),
                            ),
                          ),
                        ),
                      )
                          .toList(),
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
                    color:
                    const Color(0xFF15945A),
                    borderRadius:
                    BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize:
                    MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'Tap card to show question',
                        style: TextStyle(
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