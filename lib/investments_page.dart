import 'dart:async';
import 'package:flutter/material.dart';
import 'investment_details_page.dart';

class InvestmentsPage extends StatefulWidget {
  final String Function(String) t;
  final Function(Map<String, dynamic>, double)? onInvestmentAdded;
  final Function(Map<String, dynamic>) onAddToHistory;
  final double balance;
  final List<Map<String, dynamic>> userInvestments;
  final Function(Map<String, dynamic>, double) onAddInvestment;

  const InvestmentsPage({
    super.key, 
    required this.t, 
    this.onInvestmentAdded, 
    required this.onAddToHistory,
    required this.balance,
    required this.userInvestments,
    required this.onAddInvestment,
  });

  @override
  State<InvestmentsPage> createState() => _InvestmentsPageState();
}

class _InvestmentsPageState extends State<InvestmentsPage> {
  double _totalInvestments = 120000.0;
  String _selectedCard = 'Основная карта •••• 1234';

  // Используем ту же цветовую схему что и в main_app
  final Color _primaryBlue = const Color(0xFF2196F3);
  final Color _darkBlue = const Color(0xFF1976D2);
  final Color _lightBlue = const Color(0xFFBBDEFB);
  final Color _backgroundColor = const Color(0xFFF5F9FF);
  final Color _textColor = const Color(0xFF2D3748);

  final List<Map<String, dynamic>> _investmentHistory = [];

  final LinearGradient _blueGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
  );

  Color _parseColor(dynamic colorValue) {
    if (colorValue is Color) return colorValue;
    if (colorValue is String) {
      switch (colorValue) {
        case 'Colors.blue.shade700': return Colors.blue.shade700;
        case 'Colors.green.shade700': return Colors.green.shade700;
        case 'Colors.orange.shade700': return Colors.orange.shade700;
        case 'Colors.purple.shade700': return Colors.purple.shade700;
        case 'Colors.pink.shade700': return Colors.pink.shade700;
        case 'Colors.brown.shade700': return Colors.brown.shade700;
        default: return _darkBlue; // Используем основной синий цвет
      }
    }
    return _darkBlue; // Используем основной синий цвет
  }

  void _showCardSelectionDialog() {
    final List<String> availableCards = [
      'Основная карта •••• 1234',
      'Кредитная карта •••• 5678',
    ];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _backgroundColor,
                Colors.white,
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Выберите карту для списания',
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 20),
              ...availableCards.map((card) => 
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCard = card;
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: card.contains('Основная') 
                            ? [Color(0xFFFFD700), Color(0xFFFFFF00)]
                            : [Color(0xFF2C2C2C), Color(0xFF5A5A5A)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 20,
                          right: 20,
                          child: Container(
                            width: 60,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.credit_card, color: Colors.white, size: 24),
                                  const SizedBox(width: 12),
                                  Text(
                                    card,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                card.contains('Основная') ? 'Премиальная карта' : 'Кредитная карта',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_selectedCard == card)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check, color: Colors.white, size: 16),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              ).toList(),
            ],
          ),
        ),
      ),
    );
  }

  void _showInvestmentDialog(Map<String, dynamic> investment) {
    showDialog(
      context: context,
      builder: (context) => InvestmentDialog(
        investment: investment,
        selectedCard: _selectedCard,
        onInvest: _addToInvestmentHistory,
      ),
    );
  }

  void _showInvestmentDetails(Map<String, dynamic> investment) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => InvestmentDetailsPage(investment: investment)
    ));
  }

  void _addToInvestmentHistory(Map<String, dynamic> investment, double amount) {
    if (amount > widget.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Недостаточно средств на балансе')),
      );
      return;
    }

    setState(() {
      _totalInvestments += amount;
    });
    
    widget.onAddInvestment(investment, amount);
    
    final historyItem = {
      'title': investment['title'] ?? 'Инвестиция',
      'amount': amount,
      'date': DateTime.now(),
      'type': 'Инвестиция',
      'investmentType': investment['title'] ?? '',
      'profit': amount * 0.11,
    };
    
    setState(() {
      _investmentHistory.add(historyItem);
    });
    
    widget.onAddToHistory({
      'type': 'Инвестиция',
      'recipient': investment['title'] ?? 'Инвестиция',
      'amount': amount,
      'date': DateTime.now(),
      'description': 'Инвестиция в ${investment['title'] ?? ''} с $_selectedCard',
    });
    
    widget.onInvestmentAdded?.call(investment, amount);
    
    _showSuccessDialog(investment['title'] ?? 'Инвестиция', amount);
  }

  void _showSuccessDialog(String investmentName, double amount) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _backgroundColor,
                Colors.white,
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.green.shade600,
                      Colors.green.shade400,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                'Инвестиция выполнена!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _textColor),
              ),
              const SizedBox(height: 16),
              Text('Компания: $investmentName', style: TextStyle(color: _textColor)),
              Text('Карта: $_selectedCard', style: TextStyle(color: _textColor)),
              Text('Сумма: ${amount.toStringAsFixed(0)} ₸', style: TextStyle(color: _textColor)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _darkBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('OK', style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInvestmentHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('История инвестиций'),
        content: SizedBox(
          width: double.maxFinite,
          child: _investmentHistory.isEmpty
              ? const Column(
                  children: [
                    Icon(Icons.history, size: 48, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('История инвестиций пуста'),
                  ],
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _investmentHistory.length,
                  itemBuilder: (context, index) {
                    final item = _investmentHistory[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _darkBlue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.trending_up, color: Colors.white, size: 20),
                        ),
                        title: Text(item['title'] ?? 'Инвестиция'),
                        subtitle: Text(_formatDate(item['date'] ?? DateTime.now())),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${(item['amount'] ?? 0.0).toStringAsFixed(0)} ₸',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '+${(item['profit'] ?? 0.0).toStringAsFixed(0)} ₸',
                              style: const TextStyle(color: Colors.green, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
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

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.t('invest')),
        backgroundColor: _darkBlue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showInvestmentHistory,
            tooltip: 'История инвестиций',
          ),
        ],
      ),
      body: Column(
        children: [
          // Блок выбора карты в воксельном стиле
          GestureDetector(
            onTap: _showCardSelectionDialog,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              margin: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _darkBlue,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.credit_card, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Карта списания',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedCard,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.grey),
                ],
              ),
            ),
          ),
          
          // Уменьшенный блок текущих инвестиций
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _darkBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.trending_up, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ваши инвестиции',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _darkBlue),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_totalInvestments.toStringAsFixed(0)} ₸',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _textColor),
                      ),
                      Text(
                        '+${(_totalInvestments * 0.11).toStringAsFixed(0)} ₸ рост',
                        style: TextStyle(color: Colors.green.shade700, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.userInvestments.length,
              itemBuilder: (context, index) {
                final investment = widget.userInvestments[index];
                return _buildInvestmentCard(investment);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestmentCard(Map<String, dynamic> investment) {
    final investmentColor = _parseColor(investment['color']);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _showInvestmentDetails(investment),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: investmentColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      (investment['icon'] as IconData?) ?? Icons.trending_up, 
                      color: Colors.white, 
                      size: 24
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          investment['title'] ?? 'Инвестиция',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          investment['description'] ?? '',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            investment['type'] ?? 'Инвестиция',
                            style: TextStyle(
                              color: Colors.green.shade800,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Текущая сумма', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        '${(investment['currentAmount'] ?? 0.0).toStringAsFixed(0)} ₸',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Рост', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        '+${(investment['growth'] ?? 0.0).toStringAsFixed(0)} ₸',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green.shade700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildInfoChip(investment['expectedReturn'] ?? '', Icons.attach_money),
                _buildInfoChip('${investment['risk'] ?? ''} риск', Icons.warning),
                _buildInfoChip('От ${investment['minAmount'] ?? 0} ₸', Icons.account_balance),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showInvestmentDetails(investment),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: investmentColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(
                      'Подробнее',
                      style: TextStyle(color: investmentColor, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showInvestmentDialog(investment),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: investmentColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text(
                      'Инвестировать',
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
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

  Widget _buildInfoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 10)),
        ],
      ),
    );
  }
}

class InvestmentDialog extends StatefulWidget {
  final Map<String, dynamic> investment;
  final String selectedCard;
  final Function(Map<String, dynamic>, double) onInvest;

  const InvestmentDialog({
    super.key, 
    required this.investment, 
    required this.selectedCard,
    required this.onInvest
  });

  @override
  State<InvestmentDialog> createState() => _InvestmentDialogState();
}

class _InvestmentDialogState extends State<InvestmentDialog> {
  final TextEditingController _amountCtrl = TextEditingController();
  bool _isProcessing = false;

  Color _parseColor(dynamic colorValue) {
    if (colorValue is Color) return colorValue;
    if (colorValue is String) {
      switch (colorValue) {
        case 'Colors.blue.shade700': return Colors.blue.shade700;
        case 'Colors.green.shade700': return Colors.green.shade700;
        case 'Colors.orange.shade700': return Colors.orange.shade700;
        case 'Colors.purple.shade700': return Colors.purple.shade700;
        case 'Colors.pink.shade700': return Colors.pink.shade700;
        case 'Colors.brown.shade700': return Colors.brown.shade700;
        default: return const Color(0xFF1976D2); // Основной синий цвет
      }
    }
    return const Color(0xFF1976D2); // Основной синий цвет
  }

  Future<void> _invest() async {
    if (_isProcessing) return;

    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Введите корректную сумму')));
      return;
    }

    if (amount < (widget.investment['minAmount'] ?? 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Минимальная сумма: ${widget.investment['minAmount'] ?? 0} ₸')));
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isProcessing = false);

    widget.onInvest(widget.investment, amount);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final investmentColor = _parseColor(widget.investment['color']);
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: investmentColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    (widget.investment['icon'] as IconData?) ?? Icons.trending_up, 
                    color: Colors.white, 
                    size: 24
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.investment['title'] ?? 'Инвестиция',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(widget.investment['description'] ?? '', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text(
              'Карта списания: ${widget.selectedCard}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Ожидаемая доходность:', widget.investment['expectedReturn'] ?? ''),
            _buildDetailRow('Уровень риска:', '${widget.investment['risk'] ?? ''}'),
            _buildDetailRow('Минимальная сумма:', '${widget.investment['minAmount'] ?? 0} ₸'),
            const SizedBox(height: 20),
            TextField(
              controller: _amountCtrl,
              decoration: const InputDecoration(
                labelText: 'Сумма инвестиции',
                border: OutlineInputBorder(),
                prefixText: '₸ ',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('Отмена', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _invest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: investmentColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: _isProcessing
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Инвестировать', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}