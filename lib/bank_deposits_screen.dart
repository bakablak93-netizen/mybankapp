import 'package:flutter/material.dart';
import 'deposit_details_screen.dart';

class BankDepositsScreen extends StatefulWidget {
  final String Function(String) t;
  final Function(Map<String, dynamic>) onAddToHistory;
  final List<Map<String, dynamic>> userDeposits;
  final Function(Map<String, dynamic>) onAddDeposit;

  const BankDepositsScreen({
    super.key,
    required this.t,
    required this.onAddToHistory,
    required this.userDeposits,
    required this.onAddDeposit,
  });

  @override
  State<BankDepositsScreen> createState() => _BankDepositsScreenState();
}

class _BankDepositsScreenState extends State<BankDepositsScreen> {
  final Color _primaryColor = const Color(0xFF00C6FF);
  final Color _secondaryColor = const Color(0xFF0072FF);
  final Color _backgroundColor = const Color(0xFFF5F7FA);
  final Color _textColor = const Color(0xFF2D3748);

  final List<Map<String, dynamic>> _availableDeposits = [
    {
      'id': '1',
      'title': 'Сберегательный депозит',
      'description': 'Базовый депозит с фиксированной ставкой',
      'interestRate': 8.5,
      'minAmount': 5000,
      'duration': 12,
      'currency': '₸',
      'type': 'savings',
      'features': ['Ежемесячная капитализация', 'Без возможности пополнения', 'Досрочное снятие с потерей %'],
    },
    {
      'id': '2',
      'title': 'Премиум депозит',
      'description': 'Высокая процентная ставка для крупных сумм',
      'interestRate': 12.0,
      'minAmount': 100000,
      'duration': 24,
      'currency': '₸',
      'type': 'premium',
      'features': ['Ежеквартальная капитализация', 'Возможность пополнения', 'Частичное снятие'],
    },
    {
      'id': '3',
      'title': 'Накопительный депозит',
      'description': 'Гибкие условия для регулярных накоплений',
      'interestRate': 10.0,
      'minAmount': 10000,
      'duration': 18,
      'currency': '₸',
      'type': 'accumulative',
      'features': ['Ежемесячное пополнение', 'Капитализация процентов', 'Гибкие сроки'],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Депозиты'),
        backgroundColor: _secondaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: _backgroundColor,
      body: Column(
        children: [
          // Баннер
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.all(16),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.savings, color: Colors.white, size: 40),
                const SizedBox(height: 10),
                const Text(
                  'Выгодные депозиты',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'До ${_availableDeposits.map((d) => d['interestRate']).reduce((a, b) => a > b ? a : b)}% годовых',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          // Заголовок активных депозитов
          if (widget.userDeposits.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    'Мои депозиты',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.userDeposits.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Список активных депозитов
          if (widget.userDeposits.isNotEmpty)
            Expanded(
              flex: 1,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: widget.userDeposits.length,
                itemBuilder: (context, index) {
                  final deposit = widget.userDeposits[index];
                  return _buildActiveDepositItem(deposit, context);
                },
              ),
            ),

          // Доступные депозиты
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Доступные депозиты',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _textColor,
              ),
            ),
          ),

          // Список доступных депозитов
          Expanded(
            flex: 2,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _availableDeposits.length,
              itemBuilder: (context, index) {
                final deposit = _availableDeposits[index];
                return _buildAvailableDepositItem(deposit, context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveDepositItem(Map<String, dynamic> deposit, BuildContext context) {
    final currentAmount = deposit['currentAmount'] ?? 0;
    final initialAmount = deposit['initialAmount'] ?? 0;
    final profit = currentAmount - initialAmount;
    final progress = initialAmount > 0 ? currentAmount / initialAmount : 0;

    return GestureDetector(
      onTap: () {
        _navigateToDepositDetails(deposit);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.green.shade600, Colors.green.shade400],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.savings, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deposit['title'] ?? 'Депозит',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${currentAmount.toStringAsFixed(0)} ₸',
                    style: TextStyle(
                      fontSize: 14,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Доход: +${profit.toStringAsFixed(0)} ₸',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableDepositItem(Map<String, dynamic> deposit, BuildContext context) {
    return GestureDetector(
      onTap: () {
        _showCreateDepositDialog(deposit);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.savings, color: _primaryColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deposit['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textColor,
                        ),
                      ),
                      Text(
                        deposit['description'],
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildFeatureChip('${deposit['interestRate']}%', 'Ставка'),
                _buildFeatureChip('${deposit['duration']} мес', 'Срок'),
                _buildFeatureChip('${deposit['minAmount']} ₸', 'Мин. сумма'),
              ],
            ),
            const SizedBox(height: 16),
            ...(deposit['features'] as List<String>).map((feature) => 
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade600, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      feature,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ).toList(),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _showCreateDepositDialog(deposit);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Открыть депозит'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _primaryColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  void _showCreateDepositDialog(Map<String, dynamic> deposit) {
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
                  'Открытие депозита',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  deposit['title'],
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Сумма депозита (₸)',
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
                    if (amount == null || amount < deposit['minAmount']) {
                      return 'Минимальная сумма: ${deposit['minAmount']} ₸';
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
                            _createDeposit(deposit, double.parse(amountController.text));
                            Navigator.pop(context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Открыть'),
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

  void _createDeposit(Map<String, dynamic> depositPlan, double amount) {
    final duration = depositPlan['duration'] as int;
    final newDeposit = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': depositPlan['title'],
      'initialAmount': amount,
      'currentAmount': amount,
      'interestRate': depositPlan['interestRate'],
      'startDate': DateTime.now(),
      'endDate': DateTime.now().add(Duration(days: 30 * duration)),
      'duration': duration,
      'profit': 0.0,
      'type': depositPlan['type'],
      'currency': '₸',
    };

    widget.onAddDeposit(newDeposit);

    // Добавляем в историю
    widget.onAddToHistory({
      'type': 'Депозит',
      'amount': -amount,
      'description': 'Открытие депозита "${depositPlan['title']}"',
      'date': DateTime.now(),
      'category': 'deposit',
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Депозит "${depositPlan['title']}" успешно открыт'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  void _navigateToDepositDetails(Map<String, dynamic> deposit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DepositDetailsScreen(
          deposit: deposit,
          onAddToHistory: widget.onAddToHistory,
        ),
      ),
    );
  }
}