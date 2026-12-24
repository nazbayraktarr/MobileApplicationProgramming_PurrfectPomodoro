import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const StudyBuddyApp());
}

// Görev veri modeli
class TaskItem {
  String title;
  bool isDone;
  int completedPomodoros;
  int targetPomodoros;
  bool isNow;

  TaskItem({
    required this.title,
    this.isDone = false,
    this.completedPomodoros = 0,
    this.targetPomodoros = 3,
    this.isNow = false,
  });
}

// Not veri modeli
class NoteItem {
  String id;
  String title;
  String content;
  DateTime updatedAt;

  NoteItem({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAt,
  });
}

// Shop eşya veri modeli
class ShopItem {
  final String id;
  final String name;
  final int price;
  final IconData icon;
  final Color iconColor;
  bool isOwned;
  bool isEquipped;

  ShopItem({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
    required this.iconColor,
    this.isOwned = false,
    this.isEquipped = false,
  });
}

class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Study Buddy Pomodoro',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFEAF7E8),
        fontFamily: 'Georgia',
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  // Settings ayarları
  int _focusMinutes = 25;
  int _shortBreakMinutes = 5;
  int _longBreakMinutes = 15;
  bool _soundNotifications = true;

  // Sınav alarmı (Exam Reminder) ayarları
  bool _examReminderEnabled = true;
  TimeOfDay _reminderStart = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _reminderEnd = const TimeOfDay(hour: 22, minute: 0);
  int _reminderIntervalMinutes = 60;
  String _examMessage = 'Your exam is coming! Study!';
  Timer? _examReminderTimer;
  DateTime? _lastReminderShown;

  // Shop puanları ve eşyaları
  int _focusPoints = 1485;
  final List<ShopItem> _shopItems = [
    ShopItem(
      id: 'yarn',
      name: 'Cozy Yarn Ball',
      price: 150,
      icon: Icons.sports_baseball_rounded,
      iconColor: const Color(0xFF7FA99B),
      isOwned: true,
      isEquipped: true,
    ),
    ShopItem(
      id: 'lamp',
      name: 'Miniature Desk Lamp',
      price: 300,
      icon: Icons.lightbulb_outline_rounded,
      iconColor: const Color(0xFFD6A84F),
    ),
    ShopItem(
      id: 'bookshelf',
      name: 'Bookshelf',
      price: 500,
      icon: Icons.menu_book_rounded,
      iconColor: const Color(0xFF9C6B4E),
    ),
    ShopItem(
      id: 'armchair',
      name: 'Cat-Sized Armchair',
      price: 850,
      icon: Icons.chair_rounded,
      iconColor: const Color(0xFFD08C60),
    ),
    ShopItem(
      id: 'laptop',
      name: 'Mini Laptop',
      price: 850,
      icon: Icons.laptop_mac_rounded,
      iconColor: const Color(0xFF6B778D),
    ),
    ShopItem(
      id: 'stickers',
      name: 'Laptop Sticker Set',
      price: 120,
      icon: Icons.auto_awesome_rounded,
      iconColor: const Color(0xFFE78C86),
    ),
  ];

  // Ortak görev listesi
  final List<TaskItem> _tasks = [
    TaskItem(
      title: 'Study Data Structures',
      completedPomodoros: 2,
      targetPomodoros: 3,
      isNow: true,
    ),
    TaskItem(
      title: 'Read cryptography notes',
      completedPomodoros: 2,
      targetPomodoros: 3,
    ),
    TaskItem(
      title: 'Finish Flutter UI screens',
      completedPomodoros: 2,
      targetPomodoros: 3,
    ),
    TaskItem(
      title: 'Prepare project proposal',
      completedPomodoros: 2,
      targetPomodoros: 3,
    ),
    TaskItem(
      title: 'Reply to group chat',
      isDone: true,
      completedPomodoros: 1,
      targetPomodoros: 1,
    ),
  ];

  // Ortak notlar listesi
  final List<NoteItem> _notes = [
    NoteItem(
      id: '1',
      title: 'Data Structures - Trees',
      content:
      'Binary Search Tree: left < root < right.\nInorder traversal gives sorted output.',
      updatedAt: DateTime.now().subtract(const Duration(minutes: 45)),
    ),
    NoteItem(
      id: '2',
      title: 'Exam Study Plan',
      content:
      '- Review Cryptography slides\n- Solve 3 past exam papers\n- Finish Flutter project UI',
      updatedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  // Stats canlı verileri
  final List<double> _weeklyHours = [4.0, 5.5, 6.2, 5.3, 3.0, 4.5, 3.5];
  double _totalFocusHours = 34.5;
  int _completedSessions = 138;
  int _streakDays = 14;

  final Map<String, double> _categoryMinutes = {
    'Math Homework': 38,
    'History': 16,
    'Coding': 28,
    'Reading': 18,
  };

  @override
  void initState() {
    super.initState();
    _startExamReminderChecker();
  }

  @override
  void dispose() {
    _examReminderTimer?.cancel();
    super.dispose();
  }

  void _startExamReminderChecker() {
    _examReminderTimer?.cancel();
    _examReminderTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_examReminderEnabled || !mounted) return;
      final now = DateTime.now();
      final currentMinutes = now.hour * 60 + now.minute;
      final startMinutes = _reminderStart.hour * 60 + _reminderStart.minute;
      final endMinutes = _reminderEnd.hour * 60 + _reminderEnd.minute;

      final inTimeRange = startMinutes <= endMinutes
          ? (currentMinutes >= startMinutes && currentMinutes <= endMinutes)
          : (currentMinutes >= startMinutes || currentMinutes <= endMinutes);

      if (!inTimeRange) return;

      if (_lastReminderShown == null ||
          now.difference(_lastReminderShown!).inMinutes >=
              _reminderIntervalMinutes) {
        _lastReminderShown = now;
        _showExamAlarmDialog();
      }
    });
  }

  void _showExamAlarmDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFFFBF2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.alarm_on_rounded, color: Color(0xFFE78C86), size: 28),
            SizedBox(width: 8),
            Text(
              'Study Reminder!',
              style: TextStyle(
                color: Color(0xFF5D534A),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 90,
              child: Image.asset(
                'assets/cat_study.png.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.pets, size: 56, color: Color(0xFF819A79)),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _examMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Roboto',
                color: Color(0xFF4A443D),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Later',
              style: TextStyle(color: Color(0xFF6B655D)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9EB58F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 0);
            },
            child: const Text(
              "Let's Study!",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // Focus tamamlandığında puan kazan, Tasks ve Stats'ı güncelle (saniye destekli)
  void _onFocusCompleted(String taskTitle, int focusedSeconds) {
    final trimmed = taskTitle.trim();
    if (trimmed.isEmpty) return;

    final focusedMinutes = focusedSeconds / 60.0;
    final earnedPoints = max(10, (focusedMinutes * 10).round());

    setState(() {
      _focusPoints += earnedPoints;

      final existingIndex = _tasks.indexWhere(
            (t) => t.title.toLowerCase() == trimmed.toLowerCase() && !t.isDone,
      );

      for (final task in _tasks) {
        task.isNow = false;
      }

      if (existingIndex != -1) {
        final task = _tasks[existingIndex];
        if (task.completedPomodoros < task.targetPomodoros) {
          task.completedPomodoros++;
        }
        task.isNow = true;
      } else {
        _tasks.insert(
          0,
          TaskItem(
            title: trimmed,
            completedPomodoros: 1,
            targetPomodoros: 3,
            isNow: true,
          ),
        );
      }

      final hoursToAdd = focusedSeconds / 3600.0;
      _totalFocusHours += hoursToAdd;
      _completedSessions += 1;

      final todayIndex = DateTime.now().weekday - 1;
      _weeklyHours[todayIndex] += hoursToAdd;

      final lower = trimmed.toLowerCase();
      final addCategoryValue = focusedMinutes < 1 ? 1.0 : focusedMinutes;
      if (lower.contains('math')) {
        _categoryMinutes['Math Homework'] =
            (_categoryMinutes['Math Homework'] ?? 0) + addCategoryValue;
      } else if (lower.contains('history')) {
        _categoryMinutes['History'] =
            (_categoryMinutes['History'] ?? 0) + addCategoryValue;
      } else if (lower.contains('code') ||
          lower.contains('flutter') ||
          lower.contains('data')) {
        _categoryMinutes['Coding'] =
            (_categoryMinutes['Coding'] ?? 0) + addCategoryValue;
      } else if (lower.contains('read') || lower.contains('book')) {
        _categoryMinutes['Reading'] =
            (_categoryMinutes['Reading'] ?? 0) + addCategoryValue;
      } else {
        _categoryMinutes['Coding'] =
            (_categoryMinutes['Coding'] ?? 0) + addCategoryValue;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF819A79),
        behavior: SnackBarBehavior.floating,
        content: Text(
          '+$earnedPoints Focus Points! "$trimmed" Tasks & Stats\'a eklendi.',
        ),
      ),
    );
  }

  void _onShopItemTap(ShopItem item) {
    setState(() {
      if (item.isOwned) {
        item.isEquipped = !item.isEquipped;
      } else if (_focusPoints >= item.price) {
        _focusPoints -= item.price;
        item.isOwned = true;
        item.isEquipped = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF819A79),
            behavior: SnackBarBehavior.floating,
            content: Text(
              '${item.name} satın alındı ve kedinin yanına eklendi!',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFFD97C72),
            behavior: SnackBarBehavior.floating,
            content: Text('Yeterli Focus Points yok. Biraz daha çalışalım!'),
          ),
        );
      }
    });
  }

  void _addTask(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _tasks.insert(
        0,
        TaskItem(title: trimmed, completedPomodoros: 0, targetPomodoros: 3),
      );
    });
  }

  void _toggleTask(TaskItem task) {
    setState(() {
      task.isDone = !task.isDone;
      if (task.isDone) {
        task.isNow = false;
      }
    });
  }

  void _deleteTask(TaskItem task) {
    setState(() {
      _tasks.remove(task);
    });
  }

  void _saveNote(NoteItem note) {
    setState(() {
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _notes[index] = note;
        final updated = _notes.removeAt(index);
        _notes.insert(0, updated);
      } else {
        _notes.insert(0, note);
      }
    });
  }

  void _deleteNote(String id) {
    setState(() {
      _notes.removeWhere((n) => n.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final equippedIds = _shopItems
        .where((item) => item.isEquipped)
        .map((item) => item.id)
        .toSet();

    final List<Widget> pages = [
      TimerScreen(
        defaultFocusMinutes: _focusMinutes,
        defaultBreakMinutes: _shortBreakMinutes,
        equippedItemIds: equippedIds,
        onFocusCompleted: _onFocusCompleted,
      ),
      TasksScreen(
        tasks: _tasks,
        onAddTask: _addTask,
        onToggleTask: _toggleTask,
        onDeleteTask: _deleteTask,
      ),
      StatsScreen(
        weeklyHours: _weeklyHours,
        totalFocusHours: _totalFocusHours,
        completedSessions: _completedSessions,
        streakDays: _streakDays,
        categoryMinutes: _categoryMinutes,
      ),
      ShopScreen(
        points: _focusPoints,
        items: _shopItems,
        onItemTap: _onShopItemTap,
      ),
      NotesScreen(
        notes: _notes,
        onSaveNote: _saveNote,
        onDeleteNote: _deleteNote,
      ),
      SettingsScreen(
        focusMinutes: _focusMinutes,
        shortBreakMinutes: _shortBreakMinutes,
        longBreakMinutes: _longBreakMinutes,
        soundNotifications: _soundNotifications,
        examReminderEnabled: _examReminderEnabled,
        reminderStart: _reminderStart,
        reminderEnd: _reminderEnd,
        reminderIntervalMinutes: _reminderIntervalMinutes,
        examMessage: _examMessage,
        onFocusMinutesChanged: (v) => setState(() => _focusMinutes = v),
        onShortBreakChanged: (v) => setState(() => _shortBreakMinutes = v),
        onLongBreakChanged: (v) => setState(() => _longBreakMinutes = v),
        onSoundNotificationsChanged: (v) =>
            setState(() => _soundNotifications = v),
        onExamReminderChanged: (v) =>
            setState(() => _examReminderEnabled = v),
        onReminderStartChanged: (v) => setState(() => _reminderStart = v),
        onReminderEndChanged: (v) => setState(() => _reminderEnd = v),
        onReminderIntervalChanged: (v) =>
            setState(() => _reminderIntervalMinutes = v),
        onExamMessageChanged: (v) => setState(() => _examMessage = v),
        onTestAlarm: _showExamAlarmDialog,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: pages[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFFF8F0),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: const Color(0xFFFFF8F0),
            selectedItemColor: const Color(0xFF4A90E2),
            unselectedItemColor: const Color(0xFF6B655D),
            selectedFontSize: 11,
            unselectedFontSize: 10,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.timer_outlined),
                label: 'Timer',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.check_box_outlined),
                label: 'Tasks',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_rounded),
                label: 'Stats',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.storefront_outlined),
                label: 'Shop',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.note_alt_outlined),
                label: 'Notes',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== TIMER EKRANI (Minimum 5 sn Destekli) ====================
class TimerScreen extends StatefulWidget {
  final int defaultFocusMinutes;
  final int defaultBreakMinutes;
  final Set<String> equippedItemIds;
  final void Function(String taskTitle, int focusedSeconds) onFocusCompleted;

  const TimerScreen({
    super.key,
    required this.defaultFocusMinutes,
    required this.defaultBreakMinutes,
    required this.equippedItemIds,
    required this.onFocusCompleted,
  });

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final TextEditingController _taskController = TextEditingController(
    text: 'Math Homework - Chapter 5',
  );

  Timer? _timer;
  late int _selectedSeconds;
  late int _remainingSeconds;
  bool _isRunning = false;
  bool _isBreakMode = false;

  @override
  void initState() {
    super.initState();
    _selectedSeconds = widget.defaultFocusMinutes * 60;
    _remainingSeconds = _selectedSeconds;
  }

  @override
  void didUpdateWidget(covariant TimerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isRunning) {
      if (!_isBreakMode &&
          oldWidget.defaultFocusMinutes != widget.defaultFocusMinutes) {
        _selectedSeconds = widget.defaultFocusMinutes * 60;
        _remainingSeconds = _selectedSeconds;
      } else if (_isBreakMode &&
          oldWidget.defaultBreakMinutes != widget.defaultBreakMinutes) {
        _selectedSeconds = widget.defaultBreakMinutes * 60;
        _remainingSeconds = _selectedSeconds;
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _taskController.dispose();
    super.dispose();
  }

  String _formatDurationLabel(int seconds) {
    if (seconds < 60) {
      return '$seconds sec';
    }
    return '${seconds ~/ 60} min';
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          timer.cancel();
          final wasFocusMode = !_isBreakMode;
          final completedSeconds = _selectedSeconds;
          setState(() {
            _isRunning = false;
            _isBreakMode = !_isBreakMode;
            _selectedSeconds = _isBreakMode
                ? widget.defaultBreakMinutes * 60
                : widget.defaultFocusMinutes * 60;
            _remainingSeconds = _selectedSeconds;
          });
          if (wasFocusMode) {
            widget.onFocusCompleted(_taskController.text, completedSeconds);
          }
        }
      });
    }
  }

  void _takeBreak() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isBreakMode = !_isBreakMode;
      _selectedSeconds = _isBreakMode
          ? widget.defaultBreakMinutes * 60
          : widget.defaultFocusMinutes * 60;
      _remainingSeconds = _selectedSeconds;
    });
  }

  void _showDurationPicker() {
    // 5 sn, 10 sn, 30 sn ve 1..60 dk
    final List<int> durationOptions = [
      5,
      10,
      30,
      ...List.generate(60, (i) => (i + 1) * 60),
    ];

    int currentIndex = durationOptions.indexOf(_selectedSeconds);
    if (currentIndex == -1) {
      currentIndex = 0;
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final chosenSeconds = durationOptions[currentIndex];
            return AlertDialog(
              backgroundColor: const Color(0xFFFFF8F0),
              title: Text(
                _isBreakMode ? 'Mola Süresi Seç' : 'Çalışma Süresi Seç',
                style: const TextStyle(color: Color(0xFF5D534A)),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatDurationLabel(chosenSeconds),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE58C8A),
                    ),
                  ),
                  Slider(
                    value: currentIndex.toDouble(),
                    min: 0,
                    max: (durationOptions.length - 1).toDouble(),
                    divisions: durationOptions.length - 1,
                    activeColor: const Color(0xFFE58C8A),
                    onChanged: (value) {
                      setDialogState(() {
                        currentIndex = value.round();
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('İptal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB3D9FF),
                  ),
                  onPressed: () {
                    _timer?.cancel();
                    setState(() {
                      _isRunning = false;
                      _selectedSeconds = durationOptions[currentIndex];
                      _remainingSeconds = _selectedSeconds;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Ayarla',
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Widget _buildRoomBadge(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFCAD8C3), width: 1.2),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentCatImage = _isBreakMode
        ? 'assets/cat_break.png.png'
        : 'assets/cat_study.png.png';
    final eq = widget.equippedItemIds;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const Text(
            'Study Buddy',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5D534A),
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Pomodoro ',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5D534A),
                ),
              ),
              Icon(Icons.pets, color: Color(0xFF5D534A), size: 24),
            ],
          ),
          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF819A79), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isBreakMode
                      ? 'BREAK TIME!'
                      : 'What are you focusing on today?',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                    _isBreakMode ? FontWeight.bold : FontWeight.normal,
                    color: _isBreakMode
                        ? const Color(0xFFE58C8A)
                        : const Color(0xFF6E6B64),
                  ),
                ),
                TextField(
                  controller: _taskController,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                    fontFamily: 'Roboto',
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.only(top: 4, bottom: 2),
                    border: InputBorder.none,
                    hintText: 'Write your task here...',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Kedi ve Shop'tan kuşanılan eşyalar etrafında
          SizedBox(
            height: 190,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: Image.asset(
                    currentCatImage,
                    key: ValueKey<String>(currentCatImage),
                    height: 170,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isBreakMode ? Icons.weekend_rounded : Icons.pets,
                            size: 70,
                            color: const Color(0xFF819A79),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$currentCatImage bulunamadı',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (eq.contains('yarn'))
                  Positioned(
                    left: 22,
                    bottom: 18,
                    child: _buildRoomBadge(
                      Icons.sports_baseball_rounded,
                      const Color(0xFF7FA99B),
                    ),
                  ),
                if (eq.contains('lamp'))
                  Positioned(
                    right: 26,
                    top: 12,
                    child: _buildRoomBadge(
                      Icons.lightbulb_rounded,
                      const Color(0xFFD6A84F),
                    ),
                  ),
                if (eq.contains('bookshelf'))
                  Positioned(
                    left: 16,
                    top: 16,
                    child: _buildRoomBadge(
                      Icons.menu_book_rounded,
                      const Color(0xFF9C6B4E),
                    ),
                  ),
                if (eq.contains('armchair'))
                  Positioned(
                    right: 18,
                    bottom: 18,
                    child: _buildRoomBadge(
                      Icons.chair_rounded,
                      const Color(0xFFD08C60),
                    ),
                  ),
                if (eq.contains('laptop'))
                  Positioned(
                    left: 52,
                    bottom: 2,
                    child: _buildRoomBadge(
                      Icons.laptop_mac_rounded,
                      const Color(0xFF6B778D),
                    ),
                  ),
                if (eq.contains('stickers'))
                  Positioned(
                    right: 54,
                    bottom: 2,
                    child: _buildRoomBadge(
                      Icons.auto_awesome_rounded,
                      const Color(0xFFE78C86),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Text(
            _isBreakMode
                ? "Time to relax,\nyou earned it!"
                : "You've got this,\nstay focused!",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5D534A),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            _formatTime(_remainingSeconds),
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
              color: _isBreakMode
                  ? const Color(0xFF7FA6C9)
                  : const Color(0xFFE99696),
            ),
          ),

          InkWell(
            onTap: _showDurationPicker,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isBreakMode
                        ? 'break : ${_formatDurationLabel(_selectedSeconds)}'
                        : 'focus : ${_formatDurationLabel(_selectedSeconds)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontFamily: 'Roboto',
                      color: Color(0xFF5D534A),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.edit, size: 14, color: Color(0xFF5D534A)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  GestureDetector(
                    onTap: _toggleTimer,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFFBDE0FE),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        _isRunning ? Icons.pause : Icons.play_arrow_rounded,
                        size: 34,
                        color: const Color(0xFF335C81),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isRunning ? 'Pause' : 'Start',
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Roboto',
                      color: Color(0xFF5D534A),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 42),
              Column(
                children: [
                  GestureDetector(
                    onTap: _takeBreak,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFD6DC),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        _isBreakMode ? Icons.menu_book_rounded : Icons.alarm,
                        size: 32,
                        color: const Color(0xFF7D4F50),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isBreakMode ? 'Back to Focus' : 'Take a Break',
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Roboto',
                      color: Color(0xFF5D534A),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== SHOP EKRANI ====================
class ShopScreen extends StatelessWidget {
  final int points;
  final List<ShopItem> items;
  final ValueChanged<ShopItem> onItemTap;

  const ShopScreen({
    super.key,
    required this.points,
    required this.items,
    required this.onItemTap,
  });

  void _showCollectionSheet(BuildContext context) {
    final owned = items.where((item) => item.isOwned).toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFBF2),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Wardrobe / Collection',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5D534A),
              ),
            ),
            const SizedBox(height: 12),
            if (owned.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Henüz satın alınan eşya yok.'),
              )
            else
              ...owned.map(
                    (item) => ListTile(
                  leading: Icon(item.icon, color: item.iconColor, size: 28),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontFamily: 'Roboto'),
                  ),
                  trailing: Text(
                    item.isEquipped ? 'Equipped' : 'In Bag',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.bold,
                      color: item.isEquipped
                          ? const Color(0xFF6B8E6E)
                          : const Color(0xFF8C857A),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          const Text(
            'Study Buddy',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5D534A),
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Pomodoro ',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5D534A),
                ),
              ),
              Icon(Icons.pets, color: Color(0xFF5D534A), size: 24),
            ],
          ),
          const SizedBox(height: 16),

          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBF2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF819A79),
                    width: 1.4,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Points',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Roboto',
                        color: Color(0xFF4A443D),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '$points',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Roboto',
                            color: Color(0xFF2B2723),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.stars_rounded,
                          color: Color(0xFFE78C86),
                          size: 28,
                        ),
                      ],
                    ),
                    const Text(
                      'Focus Points',
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: 'Roboto',
                        color: Color(0xFF6B655D),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 10,
                bottom: -18,
                child: SizedBox(
                  width: 78,
                  height: 78,
                  child: Image.asset(
                    'assets/cat_study.png.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.pets,
                        size: 48,
                        color: Color(0xFF819A79),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF819A79), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Featured Items',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Roboto',
                    color: Color(0xFF3E3A35),
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return GestureDetector(
                      onTap: () => onItemTap(item),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: item.isEquipped
                              ? const Color(0xFFE7F0E2)
                              : const Color(0xFFFFF7EB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: item.isEquipped
                                ? const Color(0xFF7D9A78)
                                : const Color(0xFFD5CBB8),
                            width: item.isEquipped ? 1.8 : 1.2,
                          ),
                        ),
                        child: Stack(
                          children: [
                            if (item.isOwned)
                              const Positioned(
                                right: 0,
                                top: 0,
                                child: Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: Color(0xFF5D7A58),
                                ),
                              ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  item.icon,
                                  size: 34,
                                  color: item.iconColor,
                                ),
                                const SizedBox(height: 6),
                                if (item.isEquipped)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    margin: const EdgeInsets.only(bottom: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6B8E6E),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Equipped',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontFamily: 'Roboto',
                                      ),
                                    ),
                                  ),
                                Text(
                                  item.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF3E3A35),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.isOwned
                                      ? (item.isEquipped ? 'Active' : 'Equip')
                                      : '${item.price} pts',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF5D534A),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFC2B7A3)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => _showCollectionSheet(context),
                    child: const Text(
                      'My Wardrobe / Collection',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 14,
                        color: Color(0xFF3E3A35),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== TASKS EKRANI ====================
class TasksScreen extends StatefulWidget {
  final List<TaskItem> tasks;
  final void Function(String title) onAddTask;
  final void Function(TaskItem task) onToggleTask;
  final void Function(TaskItem task) onDeleteTask;

  const TasksScreen({
    super.key,
    required this.tasks,
    required this.onAddTask,
    required this.onToggleTask,
    required this.onDeleteTask,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _newTaskController = TextEditingController();

  @override
  void dispose() {
    _newTaskController.dispose();
    super.dispose();
  }

  void _submitNewTask() {
    final text = _newTaskController.text.trim();
    if (text.isNotEmpty) {
      widget.onAddTask(text);
      _newTaskController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  Widget _buildPomodoroDots(int completed, int total) {
    return Row(
      children: List.generate(total, (index) {
        final isFilled = index < completed;
        return Padding(
          padding: const EdgeInsets.only(right: 6, top: 4),
          child: Icon(
            Icons.circle,
            size: 13,
            color: isFilled
                ? const Color(0xFFE99696)
                : const Color(0xFFD5E2CE),
          ),
        );
      }),
    );
  }

  Widget _buildTodoCard(TaskItem task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFCAD8C3), width: 1.4),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => widget.onToggleTask(task),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: const Color(0xFF5D534A), width: 1.6),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Roboto',
                          color: Color(0xFF4A443D),
                        ),
                      ),
                    ),
                    if (task.isNow) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3999B),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Now',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Roboto',
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                _buildPomodoroDots(
                  task.completedPomodoros,
                  task.targetPomodoros,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => widget.onDeleteTask(task),
            icon: const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF6B655D),
            ),
            tooltip: 'Görevi sil',
          ),
        ],
      ),
    );
  }

  Widget _buildDoneCard(TaskItem task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE0ECD8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => widget.onToggleTask(task),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFF7D9A78),
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(Icons.check, size: 16, color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              task.title,
              style: const TextStyle(
                fontSize: 15,
                fontFamily: 'Roboto',
                color: Color(0xFF6B7767),
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
          const Text(
            'Yay!',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Roboto',
              color: Color(0xFF5D6B59),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todoTasks = widget.tasks.where((t) => !t.isDone).toList();
    final doneTasks = widget.tasks.where((t) => t.isDone).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text(
                          'Tasks ',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5D534A),
                          ),
                        ),
                        Icon(Icons.pets, color: Color(0xFF5D534A), size: 24),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${doneTasks.length} of ${widget.tasks.length} done, nice start!',
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Roboto',
                        color: Color(0xFF5D534A),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 68,
                height: 68,
                child: Image.asset(
                  'assets/cat_study.png.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.pets,
                      size: 46,
                      color: Color(0xFF819A79),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.only(left: 16, right: 8, top: 6, bottom: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFBACBA9), width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newTaskController,
                    onSubmitted: (_) => _submitNewTask(),
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15,
                      color: Color(0xFF4A443D),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Add a new task...',
                      hintStyle: TextStyle(color: Color(0xFF7D786F)),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _submitNewTask,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFF9EB58F),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 26),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const Row(
            children: [
              Text(
                'To do',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Roboto',
                  color: Color(0xFF5D534A),
                ),
              ),
              SizedBox(width: 10),
              Expanded(child: Divider(color: Color(0xFFBACBA9), thickness: 1.2)),
            ],
          ),
          const SizedBox(height: 12),

          if (todoTasks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Tüm görevler tamamlandı!',
                style: TextStyle(color: Color(0xFF6E6B64), fontFamily: 'Roboto'),
              ),
            )
          else
            ...todoTasks.map(_buildTodoCard),

          const SizedBox(height: 16),

          const Row(
            children: [
              Text(
                'Done',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Roboto',
                  color: Color(0xFF5D534A),
                ),
              ),
              SizedBox(width: 10),
              Expanded(child: Divider(color: Color(0xFFBACBA9), thickness: 1.2)),
            ],
          ),
          const SizedBox(height: 12),

          ...doneTasks.map(_buildDoneCard),
        ],
      ),
    );
  }
}

// ==================== STATS EKRANI ====================
class StatsScreen extends StatelessWidget {
  final List<double> weeklyHours;
  final double totalFocusHours;
  final int completedSessions;
  final int streakDays;
  final Map<String, double> categoryMinutes;

  const StatsScreen({
    super.key,
    required this.weeklyHours,
    required this.totalFocusHours,
    required this.completedSessions,
    required this.streakDays,
    required this.categoryMinutes,
  });

  String _getMostProductiveDay() {
    const dayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    int bestIndex = 0;
    double bestValue = weeklyHours[0];
    for (int i = 1; i < weeklyHours.length; i++) {
      if (weeklyHours[i] > bestValue) {
        bestValue = weeklyHours[i];
        bestIndex = i;
      }
    }
    return dayNames[bestIndex];
  }

  @override
  Widget build(BuildContext context) {
    const dayLabels = ['M', 'T', 'W', 'Th', 'F', 'S', 'Su'];
    final maxHour = weeklyHours.reduce(max).clamp(1.0, double.infinity);

    final categoryColors = [
      const Color(0xFFE78C86),
      const Color(0xFFE6CF7E),
      const Color(0xFF476C9B),
      const Color(0xFF81A896),
    ];

    final totalCategoryValue = categoryMinutes.values
        .fold<double>(0, (sum, v) => sum + v)
        .clamp(1.0, double.infinity);
    final entries = categoryMinutes.entries.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          const Text(
            'Study Buddy',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5D534A),
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Pomodoro ',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5D534A),
                ),
              ),
              Icon(Icons.pets, color: Color(0xFF5D534A), size: 24),
            ],
          ),
          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF819A79), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weekly Focus Summary',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Roboto',
                    color: Color(0xFF3E3A35),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (index) {
                      final ratio =
                      (weeklyHours[index] / maxHour).clamp(0.15, 1.0);
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 24,
                            height: 82 * ratio,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE78C86),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dayLabels[index],
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'Roboto',
                              color: Color(0xFF5D534A),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5E8),
                  borderRadius: BorderRadius.circular(18),
                  border:
                  Border.all(color: const Color(0xFFE3D8C8), width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            color: Color(0xFFD97C72),
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Total Focus Time',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontFamily: 'Roboto',
                              color: Color(0xFF5D534A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                color: Color(0xFF2B2723),
                                fontFamily: 'Roboto',
                              ),
                              children: [
                                TextSpan(
                                  text: totalFocusHours.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' hours',
                                  style: TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.alarm_on_rounded,
                            color: Color(0xFFD97C72),
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Pomodoro Sessions\nCompleted',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontFamily: 'Roboto',
                              color: Color(0xFF5D534A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$completedSessions',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Roboto',
                              color: Color(0xFF2B2723),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.thumb_up_rounded,
                            color: Color(0xFFD97C72),
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Most Productive\nDay',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontFamily: 'Roboto',
                              color: Color(0xFF5D534A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _getMostProductiveDay(),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Roboto',
                              color: Color(0xFF2B2723),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 6,
                bottom: -24,
                child: SizedBox(
                  width: 58,
                  height: 58,
                  child: Image.asset(
                    'assets/cat_study.png.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.pets,
                        size: 38,
                        color: Color(0xFF819A79),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF819A79), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Focus Category Breakdown',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Roboto',
                    color: Color(0xFF3E3A35),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: CustomPaint(
                        painter: DonutChartPainter(
                          values: entries.map((e) => e.value).toList(),
                          colors: categoryColors,
                          total: totalCategoryValue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 22),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(entries.length, (i) {
                          final entry = entries[i];
                          final color =
                          categoryColors[i % categoryColors.length];
                          final percent =
                          ((entry.value / totalCategoryValue) * 100)
                              .round();
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontFamily: 'Roboto',
                                      color: Color(0xFF3E3A35),
                                    ),
                                  ),
                                ),
                                Text(
                                  '$percent%',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF5D534A),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF819A79), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Streaks',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Roboto',
                    color: Color(0xFF3E3A35),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: Color(0xFFE78C86),
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$streakDays ',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                        color: Color(0xFF2B2723),
                      ),
                    ),
                    const Text(
                      'Day Focus Streak',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Roboto',
                        color: Color(0xFF3E3A35),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DonutChartPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final double total;

  DonutChartPainter({
    required this.values,
    required this.colors,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 14;
    const strokeWidth = 26.0;

    double startAngle = -pi / 2;

    for (int i = 0; i < values.length; i++) {
      final sweepAngle = (values[i] / total) * 2 * pi;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - 0.04,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) {
    return oldDelegate.total != total || oldDelegate.values != values;
  }
}

// ==================== NOTES EKRANI ====================
class NotesScreen extends StatelessWidget {
  final List<NoteItem> notes;
  final ValueChanged<NoteItem> onSaveNote;
  final ValueChanged<String> onDeleteNote;

  const NotesScreen({
    super.key,
    required this.notes,
    required this.onSaveNote,
    required this.onDeleteNote,
  });

  String _formatDate(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    return '$day/$month  $hour:$minute';
  }

  void _openNoteEditor(BuildContext context, {NoteItem? existingNote}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => NoteEditorPage(
          existingNote: existingNote,
          onSave: onSaveNote,
          onDelete:
          existingNote != null ? () => onDeleteNote(existingNote.id) : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text(
                              'Notes ',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5D534A),
                              ),
                            ),
                            Icon(Icons.pets, color: Color(0xFF5D534A), size: 24),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${notes.length} ${notes.length == 1 ? "note" : "notes"}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontFamily: 'Roboto',
                            color: Color(0xFF5D534A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: Image.asset(
                      'assets/cat_study.png.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.pets,
                          size: 46,
                          color: Color(0xFF819A79),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: notes.isEmpty
                    ? const Center(
                  child: Text(
                    'Henüz not yok.\nSağ alttaki + butonuna basarak yeni not ekle!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF6B655D),
                      fontSize: 15,
                    ),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    final preview = note.content.trim().isEmpty
                        ? 'No additional text'
                        : note.content.trim().replaceAll('\n', ' ');

                    return GestureDetector(
                      onTap: () =>
                          _openNoteEditor(context, existingNote: note),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBF2),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFCAD8C3),
                            width: 1.4,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    note.title.isEmpty
                                        ? 'Untitled Note'
                                        : note.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Roboto',
                                      color: Color(0xFF3E3A35),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        _formatDate(note.updatedAt),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontFamily: 'Roboto',
                                          color: Color(0xFF8C857A),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          preview,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Roboto',
                                            color: Color(0xFF6B655D),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => onDeleteNote(note.id),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFD97C72),
                                size: 20,
                              ),
                              tooltip: 'Notu sil',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 20,
          bottom: 20,
          child: FloatingActionButton(
            backgroundColor: const Color(0xFF9EB58F),
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            onPressed: () => _openNoteEditor(context),
            tooltip: 'New Note',
            child: const Icon(Icons.add, size: 30),
          ),
        ),
      ],
    );
  }
}

class NoteEditorPage extends StatefulWidget {
  final NoteItem? existingNote;
  final ValueChanged<NoteItem> onSave;
  final VoidCallback? onDelete;

  const NoteEditorPage({
    super.key,
    this.existingNote,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existingNote?.title ?? '');
    _contentController =
        TextEditingController(text: widget.existingNote?.content ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveAndClose() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isNotEmpty || content.isNotEmpty) {
      final note = NoteItem(
        id: widget.existingNote?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.isEmpty ? 'New Note' : title,
        content: content,
        updatedAt: DateTime.now(),
      );
      widget.onSave(note);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFEAF7E8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF5D534A),
          ),
          onPressed: _saveAndClose,
        ),
        title: Text(
          widget.existingNote == null ? 'New Note' : 'Edit Note',
          style: const TextStyle(
            color: Color(0xFF5D534A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          if (widget.onDelete != null)
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFD97C72),
              ),
              onPressed: () {
                widget.onDelete!();
                Navigator.of(context).pop();
              },
            ),
          TextButton(
            onPressed: _saveAndClose,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Color(0xFF5D534A),
                fontWeight: FontWeight.bold,
                fontSize: 16,
                fontFamily: 'Roboto',
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: 'Roboto',
                color: Color(0xFF3E3A35),
              ),
              decoration: const InputDecoration(
                hintText: 'Title',
                hintStyle: TextStyle(color: Color(0xFFA8A298)),
                border: InputBorder.none,
              ),
            ),
            const Divider(color: Color(0xFFDDE6D5), thickness: 1.2),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: 'Roboto',
                  color: Color(0xFF4A443D),
                  height: 1.5,
                ),
                decoration: const InputDecoration(
                  hintText: 'Start writing your note...',
                  hintStyle: TextStyle(color: Color(0xFFA8A298)),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== SETTINGS EKRANI ====================
class SettingsScreen extends StatefulWidget {
  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final bool soundNotifications;
  final bool examReminderEnabled;
  final TimeOfDay reminderStart;
  final TimeOfDay reminderEnd;
  final int reminderIntervalMinutes;
  final String examMessage;

  final ValueChanged<int> onFocusMinutesChanged;
  final ValueChanged<int> onShortBreakChanged;
  final ValueChanged<int> onLongBreakChanged;
  final ValueChanged<bool> onSoundNotificationsChanged;
  final ValueChanged<bool> onExamReminderChanged;
  final ValueChanged<TimeOfDay> onReminderStartChanged;
  final ValueChanged<TimeOfDay> onReminderEndChanged;
  final ValueChanged<int> onReminderIntervalChanged;
  final ValueChanged<String> onExamMessageChanged;
  final VoidCallback onTestAlarm;

  const SettingsScreen({
    super.key,
    required this.focusMinutes,
    required this.shortBreakMinutes,
    required this.longBreakMinutes,
    required this.soundNotifications,
    required this.examReminderEnabled,
    required this.reminderStart,
    required this.reminderEnd,
    required this.reminderIntervalMinutes,
    required this.examMessage,
    required this.onFocusMinutesChanged,
    required this.onShortBreakChanged,
    required this.onLongBreakChanged,
    required this.onSoundNotificationsChanged,
    required this.onExamReminderChanged,
    required this.onReminderStartChanged,
    required this.onReminderEndChanged,
    required this.onReminderIntervalChanged,
    required this.onExamMessageChanged,
    required this.onTestAlarm,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(text: widget.examMessage);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Widget _buildStepperButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFFE0ECD8),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF4A443D)),
      ),
    );
  }

  Widget _buildIconBadge(IconData icon) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: Color(0xFFE0ECD8),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: const Color(0xFF5D534A), size: 22),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Text(
                      'Settings ',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5D534A),
                      ),
                    ),
                    Icon(Icons.pets, color: Color(0xFF5D534A), size: 24),
                  ],
                ),
              ),
              SizedBox(
                width: 68,
                height: 68,
                child: Image.asset(
                  'assets/cat_study.png.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.pets,
                      size: 46,
                      color: Color(0xFF819A79),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          const Text(
            'Timer Settings',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
              color: Color(0xFF3E3A35),
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFCAD8C3), width: 1.4),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildIconBadge(Icons.timer_outlined),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Focus Duration',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Roboto',
                          color: Color(0xFF3E3A35),
                        ),
                      ),
                    ),
                    Text(
                      '${widget.focusMinutes} min',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                        color: Color(0xFF3E3A35),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: const Color(0xFFA7BFA0),
                    inactiveTrackColor: const Color(0xFFE0ECD8),
                    thumbColor: const Color(0xFF91AC8A),
                    trackHeight: 6,
                  ),
                  child: Slider(
                    value: widget.focusMinutes.toDouble(),
                    min: 5,
                    max: 60,
                    divisions: 55,
                    onChanged: (value) =>
                        widget.onFocusMinutesChanged(value.round()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFCAD8C3), width: 1.4),
            ),
            child: Row(
              children: [
                _buildIconBadge(Icons.coffee_outlined),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Short Break',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Roboto',
                      color: Color(0xFF3E3A35),
                    ),
                  ),
                ),
                _buildStepperButton(Icons.remove, () {
                  if (widget.shortBreakMinutes > 1) {
                    widget.onShortBreakChanged(widget.shortBreakMinutes - 1);
                  }
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      Text(
                        '${widget.shortBreakMinutes}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      const Text(
                        'min',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Roboto',
                          color: Color(0xFF6B655D),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStepperButton(Icons.add, () {
                  if (widget.shortBreakMinutes < 30) {
                    widget.onShortBreakChanged(widget.shortBreakMinutes + 1);
                  }
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFCAD8C3), width: 1.4),
            ),
            child: Row(
              children: [
                _buildIconBadge(Icons.notifications_none_rounded),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Long Break',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Roboto',
                      color: Color(0xFF3E3A35),
                    ),
                  ),
                ),
                _buildStepperButton(Icons.remove, () {
                  if (widget.longBreakMinutes > 5) {
                    widget.onLongBreakChanged(widget.longBreakMinutes - 1);
                  }
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      Text(
                        '${widget.longBreakMinutes}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      const Text(
                        'min',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Roboto',
                          color: Color(0xFF6B655D),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStepperButton(Icons.add, () {
                  if (widget.longBreakMinutes < 45) {
                    widget.onLongBreakChanged(widget.longBreakMinutes + 1);
                  }
                }),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'Notifications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Roboto',
              color: Color(0xFF3E3A35),
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFCAD8C3), width: 1.4),
            ),
            child: Row(
              children: [
                _buildIconBadge(Icons.graphic_eq_rounded),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'Sound Notifications',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Roboto',
                      color: Color(0xFF3E3A35),
                    ),
                  ),
                ),
                Switch(
                  value: widget.soundNotifications,
                  activeColor: Colors.white,
                  activeTrackColor: const Color(0xFF91AC8A),
                  onChanged: widget.onSoundNotificationsChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFCAD8C3), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildIconBadge(Icons.alarm_rounded),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Exam Reminder',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Roboto',
                          color: Color(0xFF3E3A35),
                        ),
                      ),
                    ),
                    Switch(
                      value: widget.examReminderEnabled,
                      activeColor: Colors.white,
                      activeTrackColor: const Color(0xFF91AC8A),
                      onChanged: widget.onExamReminderChanged,
                    ),
                  ],
                ),
                if (widget.examReminderEnabled) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _messageController,
                    onChanged: widget.onExamMessageChanged,
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Roboto',
                      color: Color(0xFF3E3A35),
                    ),
                    decoration: InputDecoration(
                      labelText: 'Reminder Message',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                        const BorderSide(color: Color(0xFFCAD8C3)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: widget.reminderStart,
                            );
                            if (picked != null) {
                              widget.onReminderStartChanged(picked);
                            }
                          },
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text(
                            'From: ${widget.reminderStart.format(context)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: widget.reminderEnd,
                            );
                            if (picked != null) {
                              widget.onReminderEndChanged(picked);
                            }
                          },
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text(
                            'To: ${widget.reminderEnd.format(context)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        'Every: ',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Roboto',
                          color: Color(0xFF5D534A),
                        ),
                      ),
                      DropdownButton<int>(
                        value: widget.reminderIntervalMinutes,
                        items: const [
                          DropdownMenuItem(
                            value: 1,
                            child: Text('1 min (Test)'),
                          ),
                          DropdownMenuItem(value: 30, child: Text('30 min')),
                          DropdownMenuItem(value: 60, child: Text('60 min')),
                          DropdownMenuItem(value: 120, child: Text('2 hours')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            widget.onReminderIntervalChanged(value);
                          }
                        },
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE78C86),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: widget.onTestAlarm,
                        child: const Text(
                          'Test Alarm',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}