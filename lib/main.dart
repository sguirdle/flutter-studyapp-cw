import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class Task {
  final String title;
  final int minutes;

  Task({
    required this.title,
    required this.minutes,
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int selectedIndex = 0;

  List<Task> tasks = [];

  String currentTask = "task";
  int workMinutes = 10;

  void selectTask(Task task) {
    setState(() {
      currentTask = task.title;
      workMinutes = task.minutes;
      selectedIndex = 0;
    });
  }

  void addTask(String title, int minutes) {
    setState(() {
      tasks.add(
        Task(
          title: title,
          minutes: minutes,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      PomodoroUI(
        taskName: currentTask,
        workMinutes: workMinutes,
      ),
      PlanPage(
        tasks: tasks,
        onTaskSelected: selectTask,
        onAddTask: addTask,
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: pages[selectedIndex],

        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: const Color(0xFF2A2A40),
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white54,
          currentIndex: selectedIndex,

          onTap: (index) {
            setState(() {
              selectedIndex = index;
            });
          },

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.timer),
              label: "Study",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.checklist),
              label: "Plan",
            ),
          ],
        ),
      ),
    );
  }
}

class PomodoroUI extends StatefulWidget {
  final String taskName;
  final int workMinutes;

  const PomodoroUI({
    super.key,
    required this.taskName,
    required this.workMinutes,
  });

  @override
  State<PomodoroUI> createState() => _PomodoroUIState();
}

class _PomodoroUIState extends State<PomodoroUI> {
  late int secondsRemaining;

  Timer? timer;
  bool isRunning = false;

  @override
  void initState() {
    super.initState();
    secondsRemaining = widget.workMinutes * 60;
  }

  @override
  void didUpdateWidget(covariant PomodoroUI oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.workMinutes != widget.workMinutes) {
      pauseTimer();

      setState(() {
        secondsRemaining = widget.workMinutes * 60;
      });
    }
  }

  void startTimer() {
    if (isRunning) return;

    isRunning = true;

    timer = Timer.periodic(const Duration(seconds: 1), (_) {

      if (secondsRemaining > 0) {
        setState(() {
          secondsRemaining--;
        });
      } else {
        pauseTimer();
      }

    });
  }

  void pauseTimer() {
    timer?.cancel();
    isRunning = false;
  }

  void resetTimer() {
    pauseTimer();

    setState(() {
      secondsRemaining = widget.workMinutes * 60;
    });
  }

  String formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Text(
              widget.taskName,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 28,
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 40,
                vertical: 20,
              ),

              decoration: BoxDecoration(
                color: const Color(0xFF2A2A40),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                formatTime(secondsRemaining),

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                ElevatedButton(
                  onPressed: startTimer,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),

                  child: const Text("start"),
                ),

                const SizedBox(width: 16),

                ElevatedButton(
                  onPressed: pauseTimer,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),

                  child: const Text("stop"),
                ),

                const SizedBox(width: 16),

                ElevatedButton(
                  onPressed: resetTimer,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),

                  child: const Text("reset"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}

class PlanPage extends StatelessWidget {
  final List<Task> tasks;

  final Function(Task) onTaskSelected;
  final Function(String, int) onAddTask;

  const PlanPage({
    super.key,
    required this.tasks,
    required this.onTaskSelected,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),

      appBar: AppBar(
        title: const Text("Plan"),
        backgroundColor: const Color(0xFF2A2A40),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: ListView.builder(
        itemCount: tasks.length,

        itemBuilder: (context, index) {
          final task = tasks[index];

          return Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),

            decoration: BoxDecoration(
              color: const Color(0xFF2A2A40),
              borderRadius: BorderRadius.circular(16),
            ),

            child: ListTile(

              title: Text(
                task.title,

                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              subtitle: Text(
                "${task.minutes} minutes",

                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),

              trailing: ElevatedButton(
                onPressed: () {
                  onTaskSelected(task);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),

                child: const Text("Start"),
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2A2A40),
        foregroundColor: Colors.white,

        child: const Icon(Icons.add),

        onPressed: () {

          final titleController = TextEditingController();
          final minutesController = TextEditingController();

          showDialog(
            context: context,
            builder: (_) {

              return AlertDialog(
                backgroundColor: const Color(0xFF2A2A40),

                title: const Text(
                  "Add Task",

                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),

                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    TextField(
                      controller: titleController,

                      style: const TextStyle(
                        color: Colors.white,
                      ),

                      decoration: const InputDecoration(
                        hintText: "Task name",

                        hintStyle: TextStyle(
                          color: Colors.white38,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: minutesController,
                      keyboardType: TextInputType.number,

                      style: const TextStyle(
                        color: Colors.white,
                      ),

                      decoration: const InputDecoration(
                        hintText: "Minutes",

                        hintStyle: TextStyle(
                          color: Colors.white38,
                        ),
                      ),
                    ),
                  ],
                ),

                actions: [

                  TextButton(
                    onPressed: () {

                      final title = titleController.text;

                      final minutes =
                          int.tryParse(minutesController.text) ?? 10;

                      onAddTask(title, minutes);

                      Navigator.pop(context);
                    },

                    child: const Text(
                      "Add",

                      style: TextStyle(
                        color: Colors.green,
                      ),
                    ),
                  ),

                ],
              );
            },b
          );
        },
      ),
    );
  }
}