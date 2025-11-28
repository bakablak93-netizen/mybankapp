import 'package:flutter/material.dart';

class DepositDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> deposit;
  final Function(Map<String, dynamic>) onAddToHistory;

  const DepositDetailsScreen({
    super.key,
    required this.deposit,
    required this.onAddToHistory,
  });

  @override
  State<DepositDetailsScreen> createState() => _DepositDetailsScreenState();
}

class _DepositDetailsScreenState extends State<DepositDetailsScreen> {
  final Color _primaryColor = const Color(0xFF00C6FF);
  final Color _secondaryColor = const Color(0xFF0072FF);
  final Color _backgroundColor = const Color(0xFFF5F7FA);
  final Color _textColor = const Color(0xFF2D3748);

  @override
  Widget build(BuildContext context) {
    final deposit = widget.deposit;
    final initialAmount = deposit['initialAmount'] ?? 0;
    final currentAmount = deposit['currentAmount'] ?? 0;
    final profit = currentAmount - initialAmount;
    final progress = initialAmount > 0 ? currentAmount / initialAmount : 0;
    final daysPassed = DateTime.now().difference(deposit['startDate']).inDays;
    final totalDays = deposit['duration'] * 30;
    final daysRemaining = totalDays - daysPassed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали депозита'),
        backgroundColor: _secondaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showDepositInfo,
          ),
        ],
      ),
      backgroundColor: _backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Карточка депозита
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_primaryColor, _secondaryColor],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: _primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.savings, color: Colors.white, size: 50),
                  const SizedBox(height: 16),
                  Text(
                    deposit['title'] ?? 'Депозит',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${currentAmount.toStringAsFixed(0)} ₸',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Доход: +${profit.toStringAsFixed(0)} ₸',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Прогресс депозита
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Прогресс депозита',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _textColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade600),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${(progress * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: _textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '$daysRemaining дней осталось',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Детали депозита
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Детали депозита',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _textColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow('Начальная сумма', '${initialAmount.toStringAsFixed(0)} ₸'),
                    _buildDetailRow('Текущая сумма', '${currentAmount.toStringAsFixed(0)} ₸'),
                    _buildDetailRow('Процентная ставка', '${deposit['interestRate']}% годовых'),
                    _buildDetailRow('Срок депозита', '${deposit['duration']} месяцев'),
                    _buildDetailRow('Дата открытия', _formatDate(deposit['startDate'])),
                    _buildDetailRow('Дата закрытия', _formatDate(deposit['endDate'])),
                    _buildDetailRow('Доходность', '+${profit.toStringAsFixed(0)} ₸',
                        valueColor: Colors.green),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Кнопки действий
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _addFunds,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Пополнить'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _withdrawDeposit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.money_off),
                    label: const Text('Закрыть'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? _textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  void _showDepositInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Информация о депозите'),
        content: const Text(
          'Депозит - это банковский вклад с фиксированной процентной ставкой. '
          'Проценты начисляются ежедневно и капитализируются ежемесячно. '
          'Досрочное закрытие возможно с потерей начисленных процентов.',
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

  void _addFunds() {
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: Colors.white,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Пополнение депозита',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.deposit['title'],
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Сумма пополнения (₸)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Введите сумму';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null || amount <= 0) {
                      return 'Введите корректную сумму';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Отмена'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            _processAddFunds(double.parse(amountController.text));
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Пополнить'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _processAddFunds(double amount) {
    setState(() {
      widget.deposit['currentAmount'] = (widget.deposit['currentAmount'] ?? 0) + amount;
    });

    widget.onAddToHistory({
      'type': 'Депозит',
      'amount': -amount,
      'description': 'Пополнение депозита "${widget.deposit['title']}"',
      'date': DateTime.now(),
      'category': 'deposit',
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Депозит пополнен на ${amount.toStringAsFixed(0)} ₸'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  void _withdrawDeposit() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Закрытие депозита'),
        content: const Text(
          'Вы уверены, что хотите закрыть депозит? '
          'При досрочном закрытии вы можете потерять часть начисленных процентов.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              _processWithdraw();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _processWithdraw() {
    final currentAmount = widget.deposit['currentAmount'] ?? 0;
    final initialAmount = widget.deposit['initialAmount'] ?? 0;
    final profit = currentAmount - initialAmount;

    widget.onAddToHistory({
      'type': 'Депозит',
      'amount': currentAmount,
      'description': 'Закрытие депозита "${widget.deposit['title']}" (доход: +${profit.toStringAsFixed(0)} ₸)',
      'date': DateTime.now(),
      'category': 'deposit',
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Депозит закрыт. Получено ${currentAmount.toStringAsFixed(0)} ₸'),
        backgroundColor: Colors.blue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}