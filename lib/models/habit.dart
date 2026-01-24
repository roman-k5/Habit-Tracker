class Habit {
  final String id;
  final String title;
  final String subtitle;
  final int streakGoal; // Number of days for the streak goal
  final DateTime createdDate;
  final Map<String, bool> completionHistory; // date string -> completed
  final Map<String, bool> failureHistory; // date string -> failed/skipped

  Habit({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.streakGoal,
    required this.createdDate,
    Map<String, bool>? completionHistory,
    Map<String, bool>? failureHistory,
  })  : completionHistory = completionHistory ?? {},
        failureHistory = failureHistory ?? {};

  // Get completion status for a specific date
  bool isCompletedOn(DateTime date) {
    final dateKey = _dateKey(date);
    return completionHistory[dateKey] ?? false;
  }

  // Toggle completion for a specific date
  Habit toggleCompletion(DateTime date) {
    final dateKey = _dateKey(date);
    final newHistory = Map<String, bool>.from(completionHistory);
    newHistory[dateKey] = !(completionHistory[dateKey] ?? false);

    // If marking as completed, clear any failure flag for that day
    final newFailures = Map<String, bool>.from(failureHistory);
    if (newHistory[dateKey] == true) {
      newFailures.remove(dateKey);
    }

    return Habit(
      id: id,
      title: title,
      subtitle: subtitle,
      streakGoal: streakGoal,
      createdDate: createdDate,
      completionHistory: newHistory,
      failureHistory: newFailures,
    );
  }

  // Mark this date as failed/skipped (does not overwrite completion)
  Habit markFailed(DateTime date) {
    final dateKey = _dateKey(date);
    if (isCompletedOn(date)) return this;

    final newFailures = Map<String, bool>.from(failureHistory);
    newFailures[dateKey] = true;

    return Habit(
      id: id,
      title: title,
      subtitle: subtitle,
      streakGoal: streakGoal,
      createdDate: createdDate,
      completionHistory: completionHistory,
      failureHistory: newFailures,
    );
  }

  // Total completed days within the streak window
  int get completedWithinGoal {
    int count = 0;
    completionHistory.forEach((key, value) {
      if (!value) return;
      final date = DateTime.tryParse(key);
      if (date == null) return;
      final daysSinceCreation =
          date.difference(DateTime(createdDate.year, createdDate.month, createdDate.day)).inDays;
      if (daysSinceCreation >= 0 && daysSinceCreation < streakGoal) {
        count++;
      }
    });
    return count;
  }

  bool isFailedOn(DateTime date) {
    final dateKey = _dateKey(date);
    return failureHistory[dateKey] ?? false;
  }

  // Longest historical consecutive streak based on completion history
  int get longestHistoricalStreak {
    final completedDates = completionHistory.entries
        .where((entry) => entry.value)
        .map((entry) => DateTime.tryParse(entry.key))
        .whereType<DateTime>()
        .map((d) => DateTime(d.year, d.month, d.day))
        .toList()
      ..sort();

    int best = 0;
    int current = 0;
    DateTime? previous;

    for (final date in completedDates) {
      if (previous == null) {
        current = 1;
      } else {
        final gap = date.difference(previous).inDays;
        if (gap == 1) {
          current += 1;
        } else if (gap == 0) {
          // Same day entry; keep current streak as is
        } else {
          current = 1;
        }
      }
      if (current > best) best = current;
      previous = date;
    }

    return best;
  }

  // Calculate current streak (consecutive days from today backwards)
  int get currentStreak {
    int streak = 0;
    final now = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final date = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      if (isCompletedOn(date)) {
        streak++;
      } else if (i > 0) {
        // Don't break on today if not completed yet
        break;
      }
    }
    return streak;
  }

  // Check if habit is active for a specific date
  bool isActiveOn(DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final createdDateOnly = DateTime(
      createdDate.year,
      createdDate.month,
      createdDate.day,
    );
    final daysSinceCreation = dateOnly.difference(createdDateOnly).inDays;
    return daysSinceCreation >= 0 && daysSinceCreation < streakGoal;
  }

  // Check if habit is still active (for today)
  bool get isActive {
    return isActiveOn(DateTime.now());
  }

  static String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'streakGoal': streakGoal,
      'createdDate': createdDate.toIso8601String(),
      'completionHistory': completionHistory,
      'failureHistory': failureHistory,
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      title: json['title'],
      subtitle: json['subtitle'],
      streakGoal: json['streakGoal'] ?? 30,
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'])
          : DateTime.now(),
      completionHistory: json['completionHistory'] != null
          ? Map<String, bool>.from(json['completionHistory'])
          : {},
        failureHistory: json['failureHistory'] != null
          ? Map<String, bool>.from(json['failureHistory'])
          : {},
    );
  }
}
