import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class BudgetPage extends StatefulWidget {
  final Map<String, double> monthlySpending;
  final Function(Map<String, dynamic>)? onAddToHistory;

  const BudgetPage({
    super.key,
    required this.monthlySpending,
    this.onAddToHistory,
  });

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  final Map<String, double> _budgetLimits = {
    'Продукты': 30000.0,
    'Транспорт': 20000.0,
    'Развлечения': 15000.0,
    'Коммунальные': 15000.0,
    'Одежда': 12000.0,
    'Другое': 8000.0,
  };

  double _totalBudget = 100000.0;
  bool _showChart = true;

  @override
  Widget build(BuildContext context) {
    final totalSpent = widget.monthlySpending.values.reduce((a, b) => a + b);
    final remainingBudget = _totalBudget - totalSpent;
    final progress = totalSpent / _totalBudget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Управление бюджетом'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_showChart ? Icons.list : Icons.pie_chart),
            onPressed: () => setState(() => _showChart = !_showChart),
            tooltip: _showChart ? 'Список' : 'Диаграмма',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Общая статистика бюджета
          _buildBudgetSummary(totalSpent, remainingBudget, progress),
          
          const SizedBox(height: 24),
          
          // Переключение между диаграммой и списком
          _showChart ? _buildChartSection() : _buildListSection(),
          
          const SizedBox(height: 24),
          
          // Настройка лимитов
          _buildBudgetSettings(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showSetBudgetDialog,
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Icons.edit, color: Colors.white),
        tooltip: 'Настроить бюджет',
      ),
    );
  }

  Widget _buildBudgetSummary(double totalSpent, double remaining, double progress) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Бюджет на месяц',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Chip(
                  backgroundColor: progress > 0.8 ? Colors.red.shade100 : Colors.blue.shade100,
                  label: Text(
                    progress > 0.8 ? 'Превышен!' : 'В норме',
                    style: TextStyle(
                      color: progress > 0.8 ? Colors.red : Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Прогресс бар
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress > 0.8 ? Colors.red : Colors.blue,
              ),
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 8),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${totalSpent.toStringAsFixed(0)} / ${_totalBudget.toStringAsFixed(0)} ₸',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Детали бюджета
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBudgetItem('Бюджет', '${_totalBudget.toStringAsFixed(0)} ₸', Colors.blue),
                _buildBudgetItem('Потрачено', '${totalSpent.toStringAsFixed(0)} ₸', Colors.orange),
                _buildBudgetItem('Осталось', '${remaining.toStringAsFixed(0)} ₸', 
                    remaining >= 0 ? Colors.green : Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetItem(String title, String value, Color color) {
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
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildChartSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Расходы по категориям',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: PieChart(
                PieChartData(
                  sections: _buildChartSections(),
                  centerSpaceRadius: 40,
                  sectionsSpace: 4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildChartLegend(),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildChartSections() {
    final total = widget.monthlySpending.values.reduce((a, b) => a + b);
    final colors = [
      Colors.orange,
      Colors.blue,
      Colors.purple,
      Colors.green,
      Colors.pink,
      Colors.grey,
    ];

    int index = 0;
    return widget.monthlySpending.entries.map((entry) {
      final percentage = (entry.value / total * 100).round();
      final color = colors[index % colors.length];
      index++;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '$percentage%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildChartLegend() {
    final colors = [
      Colors.orange,
      Colors.blue,
      Colors.purple,
      Colors.green,
      Colors.pink,
      Colors.grey,
    ];

    int index = 0;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: widget.monthlySpending.entries.map((entry) {
        final color = colors[index % colors.length];
        index++;
        final spent = entry.value;
        final limit = _budgetLimits[entry.key] ?? 0;
        final percentage = (spent / limit * 100).round();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${spent.toStringAsFixed(0)}/${limit.toStringAsFixed(0)} ₸ ($percentage%)',
                    style: TextStyle(
                      fontSize: 10,
                      color: percentage > 100 ? Colors.red : Colors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildListSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Детализация расходов',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...widget.monthlySpending.entries.map((entry) => 
              _buildBudgetCategoryItem(entry.key, entry.value)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetCategoryItem(String category, double spent) {
    final limit = _budgetLimits[category] ?? 0;
    final progress = spent / limit;
    final percentage = (progress * 100).round();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Chip(
                backgroundColor: progress > 1 ? Colors.red.shade100 : 
                               progress > 0.8 ? Colors.orange.shade100 : Colors.blue.shade100,
                label: Text(
                  progress > 1 ? 'Превышен' : 
                  progress > 0.8 ? 'Внимание' : 'В норме',
                  style: TextStyle(
                    color: progress > 1 ? Colors.red : 
                          progress > 0.8 ? Colors.orange : Colors.blue,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress > 1 ? 1 : progress,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress > 1 ? Colors.red : 
              progress > 0.8 ? Colors.orange : Colors.blue,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Потрачено: ${spent.toStringAsFixed(0)} ₸',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                'Лимит: ${limit.toStringAsFixed(0)} ₸ ($percentage%)',
                style: TextStyle(
                  fontSize: 12,
                  color: progress > 1 ? Colors.red : 
                        progress > 0.8 ? Colors.orange : Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetSettings() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Настройки бюджета',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Установите лимиты для каждой категории расходов:',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ..._budgetLimits.entries.map((entry) => 
              _buildBudgetLimitItem(entry.key, entry.value)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetLimitItem(String category, double currentLimit) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _getCategoryColor(category),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.money, color: Colors.white, size: 16),
      ),
      title: Text(category),
      subtitle: Text('Текущий лимит: ${currentLimit.toStringAsFixed(0)} ₸'),
      trailing: IconButton(
        icon: const Icon(Icons.edit, size: 20),
        onPressed: () => _showEditLimitDialog(category, currentLimit),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    final colors = {
      'Продукты': Colors.orange,
      'Транспорт': Colors.blue,
      'Развлечения': Colors.purple,
      'Коммунальные': Colors.green,
      'Одежда': Colors.pink,
      'Другое': Colors.grey,
    };
    return colors[category] ?? Colors.grey;
  }

  void _showSetBudgetDialog() {
    final controller = TextEditingController(text: _totalBudget.toStringAsFixed(0));
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Установить общий бюджет'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Бюджет на месяц',
            prefixText: '₸ ',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final newBudget = double.tryParse(controller.text) ?? _totalBudget;
              setState(() => _totalBudget = newBudget);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Бюджет обновлен!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
            ),
            child: const Text('Сохранить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditLimitDialog(String category, double currentLimit) {
    final controller = TextEditingController(text: currentLimit.toStringAsFixed(0));
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Лимит для $category'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Новый лимит',
            prefixText: '₸ ',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final newLimit = double.tryParse(controller.text) ?? currentLimit;
              setState(() => _budgetLimits[category] = newLimit);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Лимит для $category обновлен!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
            ),
            child: const Text('Сохранить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}