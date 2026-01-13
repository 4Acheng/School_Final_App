import 'package:flutter/material.dart';

void main() {
  runApp(const TodoApp());
}

/// 奶茶色主題色彩
class MilkTeaColors {
  static const Color primary = Color(0xFFD4A574); // 奶茶主色
  static const Color secondary = Color(0xFFC4956A); // 深奶茶色
  static const Color background = Color(0xFFFAF6F1); // 奶白背景
  static const Color surface = Color(0xFFFFF8F0); // 淺奶油色
  static const Color cardColor = Color(0xFFFFFFFF); // 卡片白色
  static const Color accent = Color(0xFFE8C9A8); // 淺奶茶色
  static const Color textPrimary = Color(0xFF5D4E37); // 深咖啡文字
  static const Color textSecondary = Color(0xFF8B7355); // 淺咖啡文字
  static const Color completed = Color(0xFF8FBC8F); // 完成綠色
  static const Color pending = Color(0xFFDEB887); // 待辦棕色
}

/// 任務資料模型
class Task {
  String name;
  bool isCompleted;
  DateTime createdAt;
  DateTime dueDate; // 使用者設定的待辦日期

  Task({
    required this.name,
    this.isCompleted = false,
    DateTime? createdAt,
    DateTime? dueDate,
  }) : createdAt = createdAt ?? DateTime.now(),
       dueDate = dueDate ?? DateTime.now();
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '任務待辦 App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: MilkTeaColors.primary,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: MilkTeaColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: MilkTeaColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(
          color: MilkTeaColors.cardColor,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: MilkTeaColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: MilkTeaColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: MilkTeaColors.accent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: MilkTeaColors.accent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: MilkTeaColors.primary,
              width: 2,
            ),
          ),
          labelStyle: const TextStyle(color: MilkTeaColors.textSecondary),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: MilkTeaColors.secondary,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),
      home: const TodoHomePage(),
    );
  }
}

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  final List<Task> _tasks = [];
  final TextEditingController _taskController = TextEditingController();
  DateTime _selectedDate = DateTime.now(); // 選擇的待辦日期

  /// 選擇日期
  Future<void> _selectDate(
    BuildContext context, {
    DateTime? initialDate,
    Function(DateTime)? onSelected,
  }) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: '選擇待辦日期',
      cancelText: '取消',
      confirmText: '確定',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: MilkTeaColors.primary,
              onPrimary: Colors.white,
              surface: MilkTeaColors.surface,
              onSurface: MilkTeaColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      if (onSelected != null) {
        onSelected(picked);
      } else {
        setState(() {
          _selectedDate = picked;
        });
      }
    }
  }

  /// 新增任務
  void _addTask() {
    final taskName = _taskController.text.trim();
    if (taskName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('請輸入任務名稱'),
          backgroundColor: MilkTeaColors.pending,
        ),
      );
      return;
    }

    setState(() {
      _tasks.insert(0, Task(name: taskName, dueDate: _selectedDate));
      _selectedDate = DateTime.now(); // 重置日期選擇
    });
    _taskController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已新增任務：$taskName'),
        backgroundColor: MilkTeaColors.completed,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  /// 切換任務完成狀態
  void _toggleTaskCompletion(int index) {
    setState(() {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
    });
  }

  /// 刪除任務
  void _deleteTask(int index) {
    final deletedTask = _tasks[index];
    setState(() {
      _tasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已刪除任務：${deletedTask.name}'),
        backgroundColor: const Color(0xFFCD853F),
        action: SnackBarAction(
          label: '復原',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _tasks.insert(index, deletedTask);
            });
          },
        ),
      ),
    );
  }

  /// 刪除所有已完成的任務
  void _deleteCompletedTasks() {
    final completedCount = _tasks.where((task) => task.isCompleted).length;
    if (completedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('沒有已完成的任務可刪除'),
          backgroundColor: MilkTeaColors.pending,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: MilkTeaColors.surface,
        title: const Text(
          '確認刪除',
          style: TextStyle(color: MilkTeaColors.textPrimary),
        ),
        content: Text(
          '確定要刪除 $completedCount 個已完成的任務嗎？',
          style: const TextStyle(color: MilkTeaColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              '取消',
              style: TextStyle(color: MilkTeaColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _tasks.removeWhere((task) => task.isCompleted);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('已刪除 $completedCount 個已完成的任務'),
                  backgroundColor: const Color(0xFFCD853F),
                ),
              );
            },
            child: const Text('確定', style: TextStyle(color: Color(0xFFCD853F))),
          ),
        ],
      ),
    );
  }

  /// 編輯任務（名稱和日期）
  void _editTask(int index) {
    final editController = TextEditingController(text: _tasks[index].name);
    DateTime editDate = _tasks[index].dueDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: MilkTeaColors.surface,
          title: const Text(
            '編輯任務',
            style: TextStyle(color: MilkTeaColors.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: editController,
                autofocus: true,
                style: const TextStyle(color: MilkTeaColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: '任務名稱',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(
                  context,
                  initialDate: editDate,
                  onSelected: (date) {
                    setDialogState(() {
                      editDate = date;
                    });
                  },
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: MilkTeaColors.accent),
                    borderRadius: BorderRadius.circular(12),
                    color: MilkTeaColors.cardColor,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        color: MilkTeaColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '待辦日期：${editDate.year}/${editDate.month}/${editDate.day}',
                        style: const TextStyle(
                          color: MilkTeaColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                '取消',
                style: TextStyle(color: MilkTeaColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                final newName = editController.text.trim();
                if (newName.isNotEmpty) {
                  setState(() {
                    _tasks[index].name = newName;
                    _tasks[index].dueDate = editDate;
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text(
                '儲存',
                style: TextStyle(color: MilkTeaColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _tasks.where((task) => task.isCompleted).length;
    final totalCount = _tasks.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: MilkTeaColors.primary,
        foregroundColor: Colors.white,
        title: const Text('☕ 任務待辦清單'),
        actions: [
          if (_tasks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: '刪除已完成任務',
              onPressed: _deleteCompletedTasks,
            ),
        ],
      ),
      body: Column(
        children: [
          // 任務統計
          if (_tasks.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: MilkTeaColors.accent,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '📋 總共 $totalCount 個任務',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: MilkTeaColors.textPrimary,
                    ),
                  ),
                  Text(
                    '✅ 已完成 $completedCount 個',
                    style: TextStyle(
                      color: completedCount > 0
                          ? MilkTeaColors.completed
                          : MilkTeaColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          // 新增任務輸入區
          Container(
            padding: const EdgeInsets.all(16.0),
            color: MilkTeaColors.surface,
            child: Column(
              children: [
                // 任務名稱輸入
                TextField(
                  controller: _taskController,
                  style: const TextStyle(color: MilkTeaColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: '輸入新任務...',
                    hintStyle: const TextStyle(
                      color: MilkTeaColors.textSecondary,
                    ),
                    labelText: '任務名稱',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(
                      Icons.task_alt,
                      color: MilkTeaColors.primary,
                    ),
                  ),
                  onSubmitted: (_) => _addTask(),
                ),
                const SizedBox(height: 12),
                // 日期選擇和新增按鈕
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _selectDate(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: MilkTeaColors.accent),
                            borderRadius: BorderRadius.circular(12),
                            color: MilkTeaColors.cardColor,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                color: MilkTeaColors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '待辦日期：${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}',
                                style: const TextStyle(
                                  color: MilkTeaColors.textPrimary,
                                ),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.arrow_drop_down,
                                color: MilkTeaColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _addTask,
                      icon: const Icon(Icons.add),
                      label: const Text('新增'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MilkTeaColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 任務清單
          Expanded(
            child: _tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.coffee_outlined,
                          size: 80,
                          color: MilkTeaColors.accent,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '目前沒有任務',
                          style: TextStyle(
                            fontSize: 18,
                            color: MilkTeaColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '點擊上方「新增」按鈕來新增任務',
                          style: TextStyle(
                            fontSize: 14,
                            color: MilkTeaColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      final isOverdue =
                          !task.isCompleted &&
                          task.dueDate.isBefore(
                            DateTime.now().subtract(const Duration(days: 1)),
                          );
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        elevation: 2,
                        color: task.isCompleted
                            ? MilkTeaColors.accent.withOpacity(0.5)
                            : MilkTeaColors.cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isOverdue
                                ? const Color(0xFFCD853F)
                                : MilkTeaColors.accent,
                            width: isOverdue ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          leading: IconButton(
                            icon: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: task.isCompleted
                                  ? MilkTeaColors.completed
                                  : MilkTeaColors.primary,
                              size: 28,
                            ),
                            onPressed: () => _toggleTaskCompletion(index),
                          ),
                          title: Text(
                            task.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task.isCompleted
                                  ? MilkTeaColors.textSecondary
                                  : MilkTeaColors.textPrimary,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    task.isCompleted
                                        ? Icons.check
                                        : Icons.schedule,
                                    size: 14,
                                    color: task.isCompleted
                                        ? MilkTeaColors.completed
                                        : MilkTeaColors.pending,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    task.isCompleted ? '已完成' : '未完成',
                                    style: TextStyle(
                                      color: task.isCompleted
                                          ? MilkTeaColors.completed
                                          : MilkTeaColors.pending,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 14,
                                    color: MilkTeaColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${task.dueDate.month}/${task.dueDate.day}',
                                    style: TextStyle(
                                      color: isOverdue
                                          ? const Color(0xFFCD853F)
                                          : MilkTeaColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: isOverdue
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                  if (isOverdue) ...[
                                    const SizedBox(width: 4),
                                    const Text(
                                      '(已逾期)',
                                      style: TextStyle(
                                        color: Color(0xFFCD853F),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: MilkTeaColors.primary,
                                ),
                                tooltip: '編輯',
                                onPressed: () => _editTask(index),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Color(0xFFCD853F),
                                ),
                                tooltip: '刪除',
                                onPressed: () => _deleteTask(index),
                              ),
                            ],
                          ),
                          onTap: () => _toggleTaskCompletion(index),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month}/${date.day}';
  }
}
