import 'package:flutter/material.dart';

class GoalsPage extends StatefulWidget {
  final double balance;
  final Function(Map<String, dynamic>)? onAddToHistory;

  const GoalsPage({
    super.key,
    required this.balance,
    this.onAddToHistory,
  });

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  final List<Map<String, dynamic>> _goals = [
    {
      'id': 1,
      'title': 'Новый автомобиль',
      'targetAmount': 5000000.0,
      'savedAmount': 1250000.0,
      'deadline': DateTime(2025, 12, 31),
      'icon': Icons.directions_car,
      'color': Colors.blue.shade700,
      'priority': 'high',
      'monthlySavings': 50000.0,
    },
    {
      'id': 2,
      'title': 'Отпуск в Турции',
      'targetAmount': 600000.0,
      'savedAmount': 150000.0,
      'deadline': DateTime(2024, 8, 15),
      'icon': Icons.beach_access,
      'color': Colors.orange.shade700,
      'priority': 'medium',
      'monthlySavings': 30000.0,
    },
    {
      'id': 3,
      'title': 'Новый iPhone',
      'targetAmount': 500000.0,
      'savedAmount': 250000.0,
      'deadline': DateTime(2024, 6, 1),
      'icon': Icons.phone_iphone,
      'color': Colors.purple.shade700,
      'priority': 'low',
      'monthlySavings': 25000.0,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final totalGoalsAmount = _goals.fold<double>(0, (sum, goal) => sum + goal['targetAmount']);
    final totalSaved = _goals.fold<double>(0, (sum, goal) => sum + goal['savedAmount']);
    final overallProgress = totalSaved / totalGoalsAmount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Финансовые цели'),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddGoalDialog,
            tooltip: 'Добавить цель',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Общий прогресс по целям
          _buildOverallProgress(overallProgress, totalSaved, totalGoalsAmount),
          
          const SizedBox(height: 24),
          
          // Список целей
          ..._goals.map((goal) => 
            Column(
              children: [
                _buildGoalCard(goal),
                const SizedBox(height: 16),
              ],
            )
          ),
          
          const SizedBox(height: 24),
          
          // Мотивация и советы
          _buildMotivationSection(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddGoalDialog,
        backgroundColor: Colors.green.shade700,
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Новая цель',
      ),
    );
  }

  Widget _buildOverallProgress(double progress, double saved, double target) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Общий прогресс по целям',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // Круглый прогресс бар
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getProgressColor(progress),
                    ),
                    strokeWidth: 12,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      '${(progress * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_goals.length} целей',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Статистика
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatsItem('Накоплено', '${saved.toStringAsFixed(0)} ₸', Colors.green),
                _buildStatsItem('Цель', '${target.toStringAsFixed(0)} ₸', Colors.blue),
                _buildStatsItem('Осталось', '${(target - saved).toStringAsFixed(0)} ₸', Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsItem(String title, String value, Color color) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildGoalCard(Map<String, dynamic> goal) {
    final progress = goal['savedAmount'] / goal['targetAmount'];
    final remaining = goal['targetAmount'] - goal['savedAmount'];
    final monthsLeft = _calculateMonthsLeft(goal['deadline']);
    final monthlyRequired = remaining / monthsLeft;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: goal['color'] as Color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(goal['icon'] as IconData, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal['title'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _buildPriorityChip(goal['priority']),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleGoalAction(value, goal),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'add_money', child: Text('Добавить средства')),
                    const PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                    const PopupMenuItem(value: 'delete', child: Text('Удалить')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Прогресс бар
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getProgressColor(progress),
              ),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            
            // Прогресс в цифрах
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${goal['savedAmount'].toStringAsFixed(0)} / ${goal['targetAmount'].toStringAsFixed(0)} ₸',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Детали цели
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildGoalDetailItem('Срок', _formatDate(goal['deadline']), Icons.calendar_today),
                  _buildGoalDetailItem('Ежемесячно', '${goal['monthlySavings'].toStringAsFixed(0)} ₸', Icons.savings),
                  _buildGoalDetailItem('Осталось месяцев', '$monthsLeft мес.', Icons.schedule),
                  _buildGoalDetailItem('Требуется в месяц', '${monthlyRequired.toStringAsFixed(0)} ₸', Icons.trending_up),
                ],
              ),
            ),
            const SizedBox(height: 12),
            
            // Кнопки действий
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showAddMoneyDialog(goal),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: goal['color'] as Color,
                      side: BorderSide(color: goal['color'] as Color),
                    ),
                    child: const Text('Добавить средства'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showGoalDetails(goal),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: goal['color'] as Color,
                    ),
                    child: const Text(
                      'Подробнее',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityChip(String priority) {
    final colors = {
      'high': Colors.red,
      'medium': Colors.orange,
      'low': Colors.green,
    };
    
    final labels = {
      'high': 'Высокий приоритет',
      'medium': 'Средний приоритет',
      'low': 'Низкий приоритет',
    };

    return Chip(
      label: Text(
        labels[priority] ?? 'Приоритет',
        style: const TextStyle(fontSize: 10, color: Colors.white),
      ),
      backgroundColor: colors[priority] ?? Colors.grey,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildGoalDetailItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationSection() {
    final nextGoal = _goals.firstWhere(
      (goal) => goal['savedAmount'] < goal['targetAmount'],
      orElse: () => _goals.first,
    );

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Мотивация',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🎯 Вы на правильном пути!',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'До цели "${nextGoal['title']}" осталось ${((nextGoal['targetAmount'] - nextGoal['savedAmount']) / nextGoal['monthlySavings']).ceil()} месяцев',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '💡 Советы по достижению целей:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildTipItem('Увеличьте ежемесячные отчисления на 10%'),
            _buildTipItem('Рассмотрите дополнительные источники дохода'),
            _buildTipItem('Регулярно отслеживайте прогресс'),
            _buildTipItem('Празднуйте маленькие победы'),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 16, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  // Вспомогательные методы
  Color _getProgressColor(double progress) {
    if (progress < 0.3) return Colors.red;
    if (progress < 0.7) return Colors.orange;
    return Colors.green;
  }

  int _calculateMonthsLeft(DateTime deadline) {
    final now = DateTime.now();
    final years = deadline.year - now.year;
    final months = deadline.month - now.month;
    return years * 12 + months;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  // Диалоги и действия
  void _showAddGoalDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новая финансовая цель'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Функция добавления новой цели находится в разработке.'),
            SizedBox(height: 16),
            Text('Скоро вы сможете создавать новые цели и отслеживать их выполнение!'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  void _showAddMoneyDialog(Map<String, dynamic> goal) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Добавить средства - ${goal['title']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Текущий прогресс: ${goal['savedAmount'].toStringAsFixed(0)} ₸'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Сумма пополнения',
                prefixText: '₸ ',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text) ?? 0;
              if (amount > 0 && amount <= widget.balance) {
                setState(() {
                  goal['savedAmount'] = goal['savedAmount'] + amount;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Добавлено ${amount.toStringAsFixed(0)} ₸ к цели!')),
                );
                
                // Добавляем в историю
                widget.onAddToHistory?.call({
                  'type': 'Цель',
                  'recipient': goal['title'],
                  'amount': amount,
                  'date': DateTime.now(),
                  'description': 'Пополнение цели "${goal['title']}"',
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Недостаточно средств или неверная сумма')),
                );
              }
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  void _showGoalDetails(Map<String, dynamic> goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(goal['title']),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              _buildGoalDetailItem('Общая цель', '${goal['targetAmount'].toStringAsFixed(0)} ₸', Icons.flag),
              _buildGoalDetailItem('Накоплено', '${goal['savedAmount'].toStringAsFixed(0)} ₸', Icons.savings),
              _buildGoalDetailItem('Осталось', '${(goal['targetAmount'] - goal['savedAmount']).toStringAsFixed(0)} ₸', Icons.timeline),
              _buildGoalDetailItem('Срок', _formatDate(goal['deadline']), Icons.calendar_today),
              _buildGoalDetailItem('Ежемесячный план', '${goal['monthlySavings'].toStringAsFixed(0)} ₸', Icons.schedule),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _handleGoalAction(String action, Map<String, dynamic> goal) {
    switch (action) {
      case 'add_money':
        _showAddMoneyDialog(goal);
        break;
      case 'edit':
        // Редактирование цели
        break;
      case 'delete':
        _showDeleteConfirmation(goal);
        break;
    }
  }

  void _showDeleteConfirmation(Map<String, dynamic> goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить цель?'),
        content: Text('Вы уверены, что хотите удалить цель "${goal['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _goals.removeWhere((g) => g['id'] == goal['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Цель "${goal['title']}" удалена')),
              );
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}