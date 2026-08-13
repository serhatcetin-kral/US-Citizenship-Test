import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'flash_card_back.dart';
import 'flash_card_front.dart';

class FlashCard extends StatefulWidget {
  final String question;
  final List<String> answers;
  final ValueChanged<bool>? onSideChanged;

  const FlashCard({
    super.key,
    required this.question,
    required this.answers,
    this.onSideChanged,
  });

  @override
  State<FlashCard> createState() => _FlashCardState();
}

class _FlashCardState extends State<FlashCard>
    with TickerProviderStateMixin {
  late final AnimationController _flipController;
  late final AnimationController _floatController;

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

      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onSideChanged?.call(true);
      });
    }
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

    widget.onSideChanged?.call(_showFront);
  }

  @override
  void dispose() {
    _flipController.dispose();
    _floatController.dispose();
    super.dispose();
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