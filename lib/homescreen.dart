// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/habit.dart';
import '../services/habit_service.dart';
import 'package:habit_tracker/profile.dart';
import 'package:habit_tracker/stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitService _habitService = HabitService();
  bool _congratsShown = false;

  User? get user => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  DateTime _selectedDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  String _getDisplayName() {
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user!.displayName!;
    }
    final email = user?.email;
    if (email == null) return 'User';

    // Get the part before '@'
    String localPart = email.split('@')[0];

    // Find first digit index
    int firstDigitIndex = localPart.indexOf(RegExp(r'\d'));

    // If there's a digit, take substring before it. Otherwise take whole localPart.
    if (firstDigitIndex != -1) {
      localPart = localPart.substring(0, firstDigitIndex);
    }

    // Capitalize first letter
    if (localPart.isNotEmpty) {
      return localPart[0].toUpperCase() + localPart.substring(1);
    }
    return 'User';
  }

  Future<void> _addHabit(String title, String subtitle, int streakGoal) async {
    final newHabit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      subtitle: subtitle,
      streakGoal: streakGoal,
      createdDate: DateTime.now(),
    );
    await _habitService.addHabit(newHabit);
  }

  Future<void> _editHabit(
    Habit habit,
    String title,
    String subtitle,
    int streakGoal,
  ) async {
    final updatedHabit = Habit(
      id: habit.id,
      title: title,
      subtitle: subtitle,
      streakGoal: streakGoal,
      createdDate: habit.createdDate,
      completionHistory: habit.completionHistory,
      failureHistory: habit.failureHistory,
    );
    await _habitService.updateHabit(updatedHabit);
  }

  Future<void> _deleteHabit(String id) async {
    await _habitService.deleteHabit(id);
  }

  Future<void> _toggleHabit(Habit habit) async {
    if (_congratsShown) {
      setState(() {
        _congratsShown = false;
      });
    }
    final updatedHabit = habit.toggleCompletion(_selectedDate);
    await _habitService.updateHabit(updatedHabit);
  }

  Future<void> _callItADay(List<Habit> habitsForDate) async {
    for (final habit in habitsForDate) {
      if (!habit.isCompletedOn(_selectedDate) && habit.isActiveOn(_selectedDate)) {
        final updated = habit.markFailed(_selectedDate);
        await _habitService.updateHabit(updated);
      }
    }
  }

  void _showHabitDialog({Habit? habit}) {
    final titleController = TextEditingController(text: habit?.title ?? '');
    final subtitleController = TextEditingController(
      text: habit?.subtitle ?? '',
    );
    final streakController = TextEditingController(
      text: habit?.streakGoal.toString() ?? '30',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          habit == null ? 'Add New Habit' : 'Edit Habit',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: 'Title',
                  filled: true,
                  fillColor: Colors.grey.withValues(alpha: 0.1),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF00C853), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subtitleController,
                decoration: InputDecoration(
                  hintText: 'Subtitle (e.g., 10 mins)',
                  filled: true,
                  fillColor: Colors.grey.withValues(alpha: 0.1),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF00C853), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: streakController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Streak Goal (days)',
                  filled: true,
                  fillColor: Colors.grey.withValues(alpha: 0.1),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF00C853), width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (habit != null)
            TextButton(
              onPressed: () {
                _deleteHabit(habit.id);
                Navigator.of(ctx).pop();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text(
                'Delete',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isEmpty) return;
              final streakGoal = int.tryParse(streakController.text) ?? 30;
              if (habit == null) {
                _addHabit(
                  titleController.text,
                  subtitleController.text,
                  streakGoal,
                );
              } else {
                _editHabit(
                  habit,
                  titleController.text,
                  subtitleController.text,
                  streakGoal,
                );
              }
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00C853),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: Text(
              habit == null ? 'Add' : 'Save',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Habit>>(
          stream: _habitService.getHabits(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final allHabits = snapshot.data ?? [];
            // Show only habits active for the selected date
            final habits = allHabits
                .where((h) => h.isActiveOn(_selectedDate))
                .toList();

            // Calculate progress for the selected date
            int completedCount = habits
                .where((h) => h.isCompletedOn(_selectedDate))
                .length;
            double progress = habits.isEmpty
                ? 0
                : completedCount / habits.length;
            int percentage = (progress * 100).toInt();

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundImage: user?.photoURL != null
                                  ? NetworkImage(user!.photoURL!)
                                  : const AssetImage('assets/images/avatar.png')
                                        as ImageProvider,
                              backgroundColor: Colors.orangeAccent,
                              child: user?.photoURL == null
                                  ? const Icon(
                                      Icons.person,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedDate.day == DateTime.now().day &&
                                          _selectedDate.month ==
                                              DateTime.now().month
                                      ? 'TODAY'
                                      : '${_selectedDate.day}/${_selectedDate.month}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${_getGreeting()}, ${_getDisplayName()}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.notifications),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Progress Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Daily Progress',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  percentage == 100
                                      ? "All done for today!"
                                      : "You've reached $percentage% of today's goals.",
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                                const SizedBox(height: 16),
                                if (percentage == 100 && _congratsShown)
                                  const Center(
                                    child: Text(
                                      "Congratulations!\nYou're staying consistent!",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Color(0xFF00C853),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  )
                                else
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () {
                                            if (percentage == 100) {
                                              setState(() {
                                                _congratsShown = true;
                                              });
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF00C853,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: Text(
                                            percentage == 100
                                                ? 'Call it a day'
                                                : 'Keep going',
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (percentage < 100)
                                        const SizedBox(width: 8),
                                      if (percentage < 100)
                                        OutlinedButton(
                                          onPressed: () async {
                                            final shouldEnd = await showDialog<bool>(
                                                  context: context,
                                                  builder: (ctx) => AlertDialog(
                                                    title: const Text('Call it a day?'),
                                                    content: const Text(
                                                      'Mark all remaining habits as skipped for this day?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.of(ctx).pop(false),
                                                        child: const Text('Cancel'),
                                                      ),
                                                      ElevatedButton(
                                                        onPressed: () => Navigator.of(ctx).pop(true),
                                                        child: const Text('Yes, end day'),
                                                      ),
                                                    ],
                                                  ),
                                                ) ??
                                                false;

                                            if (shouldEnd) {
                                              await _callItADay(habits);
                                              if (mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text('Remaining habits marked as skipped for the day'),
                                                  ),
                                                );
                                              }
                                            }
                                          },
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.orange,
                                            side: const BorderSide(color: Colors.orange),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: const Text('Call day (skip)'),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 80,
                                height: 80,
                                child: CircularProgressIndicator(
                                  value: progress,
                                  strokeWidth: 8,
                                  backgroundColor: Colors.grey[700],
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF00C853),
                                      ),
                                ),
                              ),
                              Text(
                                '$percentage%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Calendar Strip (Dynamic)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(30, (index) {
                          final date = DateTime.now().add(
                            Duration(days: index),
                          );
                          final isSelected =
                              date.year == _selectedDate.year &&
                              date.month == _selectedDate.month &&
                              date.day == _selectedDate.day;
                          const weekDays = [
                            'MON',
                            'TUE',
                            'WED',
                            'THU',
                            'FRI',
                            'SAT',
                            'SUN',
                          ];

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDate = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
                                );
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: _buildDateItem(
                                weekDays[date.weekday - 1],
                                date.day.toString(),
                                isActive: isSelected,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Habits Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Habits',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _showHabitDialog();
                          },
                          child: const Text(
                            'Add',
                            style: TextStyle(color: Color(0xFF00C853)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Habits List
                    if (habits.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Text("No habits yet. Add one!"),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: habits.length,
                        separatorBuilder: (ctx, index) =>
                            const SizedBox(height: 16),
                        itemBuilder: (ctx, index) {
                          final habit = habits[index];
                          return InkWell(
                            onTap: () => _showHabitDialog(habit: habit),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withAlpha(25),
                                    spreadRadius: 1,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: habit.isCompletedOn(_selectedDate),
                                    activeColor: const Color(0xFF00C853),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    onChanged: (val) => _toggleHabit(habit),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          habit.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Text(
                                              habit.subtitle,
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Text(
                                              '•',
                                              style: TextStyle(
                                                color: Colors.grey,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.local_fire_department,
                                              size: 14,
                                              color: Colors.orange,
                                            ),
                                            const SizedBox(width: 4),
                                                       Text(
                                                         '${habit.completedWithinGoal}/${habit.streakGoal} days',
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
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
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const StatsScreen()),
            ).then((_) {
              setState(() {});
            });
          }
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            ).then((_) {
              // Reload state when returning from profile (e.g. name or photo update)
              setState(() {});
            });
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

  Widget _buildDateItem(String day, String date, {bool isActive = false}) {
    return Builder(
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? Theme.of(context).cardColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: isActive
              ? Border.all(color: const Color(0xFF00C853), width: 1.5)
              : null,
        ),
        child: Column(
          children: [
            Text(
              day,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              date,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
