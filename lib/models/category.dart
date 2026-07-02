import 'package:flutter/material.dart';

class Category {
  final int id;
  final String key;
  final String icon;
  final String color;

  const Category({
    required this.id,
    required this.key,
    required this.icon,
    required this.color,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      key: json['key'],
      icon: json['icon'],
      color: json['color'],
    );
  }

  IconData get materialIcon {
    switch (icon) {
      case 'gavel':
        return Icons.gavel;

      case 'account_balance':
        return Icons.account_balance;

      case 'how_to_vote':
        return Icons.how_to_vote;

      case 'history_edu':
        return Icons.history_edu;

      case 'public':
        return Icons.public;

      default:
        return Icons.menu_book;
    }
  }

  Color get categoryColor {
    return Color(
      int.parse(
        color.replaceFirst('#', '0xff'),
      ),
    );
  }
}