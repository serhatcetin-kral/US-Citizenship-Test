import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'flash_card_front.dart';
import 'flash_card_back.dart';

class FlashCard extends StatefulWidget {
  final String question;
  final List<String> answers;

  const FlashCard({
    super.key,
    required this.question,
    required this.answers,
  });

  @override
  State<FlashCard> createState() => _FlashCardState();
}

class _FlashCardState extends State<FlashCard>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late AnimationController _floatController;

  bool _showFront = true;

  @override
  void initState() {
    super.initState();

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant FlashCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.question != widget.question) {
      _showFront = true;
      _flipController.value = 0;
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _flipCard() {
    HapticFeedback.lightImpact();

    if (_showFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }

    setState(() {
      _showFront = !_showFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _flipController,
        _floatController,
      ]),
      builder: (context, child) {
        final floatOffset =
            sin(_floatController.value * pi) * 6;

        final angle = _flipController.value * pi;
        final isFrontVisible = angle <= pi / 2;

        return Transform.translate(
          offset: Offset(0, -floatOffset),
          child: GestureDetector(
            onTap: _flipCard,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(angle),
              child: isFrontVisible
                  ? FlashCardFront(
                question: widget.question,
              )
                  : Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..rotateY(pi),
                child: FlashCardBack(
                  answers: widget.answers,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}