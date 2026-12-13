import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/saved_template_plan.dart';

class TemplatePlanStore {
  static const String _key = 'lifeora_saved_template_plans_v1';

  static List<SavedTemplatePlan> load(SharedPreferences preferences) {
    final raw = preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final items = jsonDecode(raw) as List<dynamic>;
      return items
          .map((item) => SavedTemplatePlan.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(
    SharedPreferences preferences,
    List<SavedTemplatePlan> plans,
  ) async {
    await preferences.setString(
      _key,
      jsonEncode(plans.map((plan) => plan.toJson()).toList()),
    );
  }
}
