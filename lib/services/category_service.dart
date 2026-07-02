import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/category.dart';

class CategoryService {
  static Future<List<Category>> loadCategories() async {
    final jsonString =
    await rootBundle.loadString(
      'assets/data/categories.json',
    );

    final List data =
    json.decode(jsonString);

    return data
        .map((e) => Category.fromJson(e))
        .toList();
  }
}