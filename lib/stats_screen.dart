import 'package:flutter/material.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/services/habit_service.dart';
import 'package:habit_tracker/profile.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final HabitService _habitService = HabitService();

  DateTime get _now => DateTime.now();

  DateTimeRange _appRange(List<Habit> habits) {
    final today = _dateOnly(_now);
    if (habits.isEmpty) {
      return DateTimeRange(start: today, end: today);
    }
    final start = habits
        .map((h) => _dateOnly(h.createdDate))
        .reduce((a, b) => a.isBefore(b) ? a : b);
    return DateTimeRange(start: start, end: today);
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  List<Habit> _filterByRange(List<Habit> habits, DateTimeRange range) {
    return habits.where((h) {
      final creationDate = _dateOnly(h.createdDate);
      final expiryDate = creationDate.add(Duration(days: h.streakGoal));
      return !creationDate.isAfter(range.end) &&
          !expiryDate.isBefore(range.start);
    }).toList();
  }

  double _habitCompletionRate(Habit habit, DateTimeRange range) {
    int totalDays = 0;
    int completedDays = 0;
    for (var date = range.start;
        !date.isAfter(range.end);
        date = date.add(const Duration(days: 1))) {
      if (habit.isActiveOn(date)) {
        totalDays++;
        if (habit.isCompletedOn(date)) completedDays++;
      }
    }
    return totalDays == 0 ? 0 : completedDays / totalDays;
  }

  double _weeklyHabitCompletionRate(Habit habit) {
    int totalDays = 0;
    int completedDays = 0;
    final today = _dateOnly(_now);
    final weekStart = today.subtract(const Duration(days: 6)); // Last 7 days
    
    for (var date = weekStart;
        !date.isAfter(today);
        date = date.add(const Duration(days: 1))) {
      // Check if this date should be counted
      final isActive = habit.isActiveOn(date);
      final isCompleted = habit.isCompletedOn(date);
      final isFailed = habit.isFailedOn(date);
      
      // Count day in total if it's active OR explicitly failed
      if (isActive || isFailed) {
        totalDays++;
        // Only count as completed if actually completed
        if (isCompleted) {
          completedDays++;
        }
      }
    }
    return totalDays == 0 ? 0 : completedDays / totalDays;
  }

  int _consistentDays(List<Habit> habits, DateTimeRange range) {
    if (habits.isEmpty) return 0;
    int count = 0;
    for (var date = range.start;
        !date.isAfter(range.end);
        date = date.add(const Duration(days: 1))) {
      final active = habits.where((h) => h.isActiveOn(date)).toList();
      if (active.isEmpty) continue;
      if (active.every((h) => h.isCompletedOn(date))) count++;
    }
    return count;
  }

  MapEntry<String, double>? _mostConsistentHabit(
    List<Habit> habits,
    DateTimeRange range,
  ) {
    if (habits.isEmpty) return null;
    String? bestTitle;
    double bestRate = -1;
    for (final h in habits) {
      final rate = _habitCompletionRate(h, range);
      if (rate > bestRate) {
        bestRate = rate;
        bestTitle = h.title;
      }
    }
    if (bestTitle == null) return null;
    return MapEntry(bestTitle, bestRate);
  }

  Widget _simpleStatRow({
    required IconData icon,
    required String label,
    required String value,
    String subtitle = '',
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF00C853).withValues(alpha: 0.2),
                const Color(0xFF00C853).withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF00C853).withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(icon, color: const Color(0xFF00C853), size: 26),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.white 
                    : Colors.black87,
                ),
              ),
              if (subtitle.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF00C853),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Progress Analytics',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Theme.of(context).brightness == Brightness.dark 
              ? Colors.white 
              : Colors.black87,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<List<Habit>>(
          stream: _habitService.getHabits(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final all = snapshot.data ?? [];
            final range = _appRange(all);
            final activeHabits = _filterByRange(all, range);

            final daysOnApp = range.end.difference(range.start).inDays + 1;
            final consistentDays = _consistentDays(activeHabits, range);
            final mostConsistent = _mostConsistentHabit(activeHabits, range);

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Key Insights Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFF00C853).withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.insights,
                              color: const Color(0xFF00C853),
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Key Insights',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).brightness == Brightness.dark 
                                  ? Colors.white 
                                  : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _simpleStatRow(
                          icon: Icons.calendar_today,
                          label: 'Days on App',
                          value: '$daysOnApp',
                        ),
                        const SizedBox(height: 24),
                        _simpleStatRow(
                          icon: Icons.check_circle,
                          label: 'Consistent Days',
                          value: '$consistentDays',
                        ),
                        const SizedBox(height: 24),
                        _simpleStatRow(
                          icon: Icons.star,
                          label: 'Most Consistent Habit',
                          value: mostConsistent?.key ?? 'No data',
                          subtitle: mostConsistent == null
                              ? ''
                              : '${(mostConsistent.value * 100).round()}% consistency',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Habits Performance
                  Text(
                    "This Week's Performance",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).brightness == Brightness.dark 
                        ? Colors.white 
                        : Colors.black87,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Last 7 days',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFF00C853).withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (activeHabits.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    size: 48,
                                    color: Colors.grey[500],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No habits yet',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: activeHabits.length,
                            separatorBuilder: (_, _) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Divider(
                                color: Colors.grey.withValues(alpha: 0.1),
                                height: 0.5,
                              ),
                            ),
                            itemBuilder: (ctx, i) {
                              final h = activeHabits[i];
                              final rate = _weeklyHabitCompletionRate(h);
                              final percentage = (rate * 100).round();
                              
                              Color barColor;
                              if (percentage >= 80) {
                                barColor = const Color(0xFF00C853);
                              } else if (percentage >= 50) {
                                barColor = Colors.orange;
                              } else {
                                barColor = Colors.red[400]!;
                              }

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            h.title,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                              color: Theme.of(context).brightness == Brightness.dark 
                                                ? Colors.white 
                                                : Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: barColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '$percentage%',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: barColor,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: rate,
                                          minHeight: 8,
                                          backgroundColor: Colors.grey.withValues(alpha: 0.2),
                                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF00C853),
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pop();
          } else if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
