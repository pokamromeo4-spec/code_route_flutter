import 'package:shared_preferences/shared_preferences.dart';

class PermitStats {
  final int testsCount;
  final int successRate;
  final int mistakesCount;
  final int streakCount;
  final int xp;
  final int level;

  const PermitStats({
    required this.testsCount,
    required this.successRate,
    required this.mistakesCount,
    required this.streakCount,
    required this.xp,
    required this.level,
  });
}

class UserProgressService {
  static const String selectedPermitKey = 'selected_permis_category';

  Future<String> getSelectedPermitCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedPermitKey) ?? 'B';
  }

  Future<void> setSelectedPermitCode(String permitCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedPermitKey, permitCode.toUpperCase());
  }

  Future<PermitStats> getStatsForPermit([String? permitCode]) async {
    final prefs = await SharedPreferences.getInstance();
    final permit = (permitCode ?? await getSelectedPermitCode()).toUpperCase();
    return PermitStats(
      testsCount: prefs.getInt(_key('stat_tests_count', permit)) ??
          prefs.getInt('stat_tests_count') ??
          0,
      successRate: prefs.getInt(_key('stat_success_rate', permit)) ??
          prefs.getInt('stat_success_rate') ??
          0,
      mistakesCount: prefs.getInt(_key('stat_mistakes_count', permit)) ??
          prefs.getInt('stat_mistakes_count') ??
          0,
      streakCount: prefs.getInt(_key('stat_streak_count', permit)) ??
          prefs.getInt('stat_streak_count') ??
          0,
      xp: prefs.getInt(_key('user_xp', permit)) ?? prefs.getInt('user_xp') ?? 0,
      level:
          prefs.getInt(_key('user_level', permit)) ?? prefs.getInt('user_level') ?? 1,
    );
  }

  Future<void> recordTestResult({
    required int score,
    required int total,
    required bool passed,
    required String permitCode,
    String? themeId,
  }) async {
    if (total <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final permit = permitCode.toUpperCase();

    final int currentTests = prefs.getInt(_key('stat_tests_count', permit)) ?? 0;
    final int currentRate = prefs.getInt(_key('stat_success_rate', permit)) ?? 0;
    final int currentMistakes = prefs.getInt(_key('stat_mistakes_count', permit)) ?? 0;
    final int currentXp = prefs.getInt(_key('user_xp', permit)) ?? 0;
    final int previousLevel = (currentXp ~/ 1000) + 1;

    final int percentage = ((score / total) * 100).round();
    final int updatedTests = currentTests + 1;
    final int updatedRate = ((currentRate * currentTests) + percentage) ~/ updatedTests;
    final int updatedMistakes = currentMistakes + (total - score);

    final int xpGain = (score * 10) + (passed ? 50 : 0);
    final int updatedXp = currentXp + xpGain;
    final int updatedLevel = (updatedXp ~/ 1000) + 1;

    final int updatedStreak = await _calculateStreakForPermit(permit);

    await prefs.setInt(_key('stat_tests_count', permit), updatedTests);
    await prefs.setInt(_key('stat_success_rate', permit), updatedRate);
    await prefs.setInt(_key('stat_mistakes_count', permit), updatedMistakes);
    await prefs.setInt(_key('stat_streak_count', permit), updatedStreak);
    await prefs.setInt(_key('user_xp', permit), updatedXp);
    await prefs.setInt(_key('user_level', permit), updatedLevel);

    if (themeId != null && themeId.isNotEmpty) {
      await updateThemeProgressWithScore(
        themeId: themeId,
        permitCode: permit,
        scoreRatio: score / total,
      );
    }

    final selectedPermit = await getSelectedPermitCode();
    if (selectedPermit.toUpperCase() == permit) {
      await _syncLegacyKeys(
        tests: updatedTests,
        rate: updatedRate,
        mistakes: updatedMistakes,
        streak: updatedStreak,
        xp: updatedXp,
        level: updatedLevel,
      );
    }

    if (updatedLevel > previousLevel) {
      await prefs.setInt('last_level_up', updatedLevel);
    }
  }

  Future<double> getThemeProgress({
    required String themeId,
    String? permitCode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final permit = (permitCode ?? await getSelectedPermitCode()).toUpperCase();
    return prefs.getDouble(_themeProgressKey(permit, themeId)) ??
        prefs.getDouble(_legacyThemeKey(themeId)) ??
        0.0;
  }

  Future<Map<String, double>> getThemeProgressMap(
    List<String> themeIds, {
    String? permitCode,
  }) async {
    final map = <String, double>{};
    for (final id in themeIds) {
      map[id] = await getThemeProgress(themeId: id, permitCode: permitCode);
    }
    return map;
  }

  Future<void> updateThemeProgressWithScore({
    required String themeId,
    required String permitCode,
    required double scoreRatio,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _themeProgressKey(permitCode.toUpperCase(), themeId);
    final currentProgress = prefs.getDouble(key) ?? 0.0;
    final updated = ((currentProgress + scoreRatio.clamp(0.0, 1.0)) / 2).clamp(0.0, 1.0);
    await prefs.setDouble(key, updated);

    final selectedPermit = await getSelectedPermitCode();
    if (selectedPermit.toUpperCase() == permitCode.toUpperCase()) {
      await prefs.setDouble(_legacyThemeKey(themeId), updated);
    }
  }

  Future<int> _calculateStreakForPermit(String permit) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _key('stat_last_day', permit);
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final raw = prefs.getString(key);
    final current = prefs.getInt(_key('stat_streak_count', permit)) ?? 0;

    int nextStreak;
    if (raw == null) {
      nextStreak = 1;
    } else {
      final parsed = DateTime.tryParse(raw);
      if (parsed == null) {
        nextStreak = 1;
      } else {
        final normalizedLast = DateTime(parsed.year, parsed.month, parsed.day);
        final diffDays = normalizedToday.difference(normalizedLast).inDays;
        if (diffDays <= 0) {
          nextStreak = current == 0 ? 1 : current;
        } else if (diffDays == 1) {
          nextStreak = current + 1;
        } else {
          nextStreak = 1;
        }
      }
    }

    await prefs.setString(key, normalizedToday.toIso8601String());
    return nextStreak;
  }

  Future<void> _syncLegacyKeys({
    required int tests,
    required int rate,
    required int mistakes,
    required int streak,
    required int xp,
    required int level,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('stat_tests_count', tests);
    await prefs.setInt('stat_success_rate', rate);
    await prefs.setInt('stat_mistakes_count', mistakes);
    await prefs.setInt('stat_streak_count', streak);
    await prefs.setInt('user_xp', xp);
    await prefs.setInt('user_level', level);
  }

  String _key(String base, String permitCode) => '${base}_${permitCode.toUpperCase()}';

  String _themeProgressKey(String permitCode, String themeId) =>
      'prog_${permitCode.toUpperCase()}_$themeId';

  String _legacyThemeKey(String themeId) {
    switch (themeId) {
      case '1':
        return 'prog_circulation';
      case '2':
        return 'prog_conductor';
      case '3':
        return 'prog_road';
      default:
        return 'prog_theme_$themeId';
    }
  }
}
