import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/state_info.dart';

class StateService {
  static Future<List<StateInfo>> loadStates() async {
    final String data = await rootBundle.loadString(
      'assets/data/state_information.json',
    );

    final List jsonResult = json.decode(data);

    return jsonResult
        .map((e) => StateInfo.fromJson(e))
        .toList();
  }
}