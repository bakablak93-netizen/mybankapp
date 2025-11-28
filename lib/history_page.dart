import 'package:flutter/material.dart';

class HistoryPage extends StatefulWidget {
  final String Function(String) t;
  final List<String> history;
  final List<Map<String, dynamic>> transferHistory;

  const HistoryPage({
    super.key, 
    required this.t, 
    required this.history,
    required this.transferHistory
  });

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _selectedTab = 0;

  final List<Map<String, dynamic>> _investmentHistory = [
    {
      'title': 'Kimex',
      'amount': 75000.0,
      'date': DateTime.now().subtract(const Duration(days: 5)),
      'type': 'Инвестиция',
      'profit': '+8 250 ₸',
    },
    {
      'title': 'Svyaznoi.kz',
      'amount': 45000.0,
      'date': DateTime.now().subtract(const Duration(days: 15)),
      'type': 'Инвестиция',
      'profit': '+6 750 ₸',
    },
  ];

  final List<Map<String, dynamic>> _depositHistory = [
    {
      'title': 'Сберегательный вклад',
      'amount': 125400.0,
      'date': DateTime.now().subtract(const Duration(days: 90)),
      'type': 'Депозит',
      'profit': '+5 400 ₸',
    },
  ];

  // Цветовая схема как в MainApp
  final Color _primaryColor = const Color(0xFF00C6FF);
  final Color _secondaryColor = const Color(0xFF0072FF);
  final Color _backgroundColor = const Color(0xFFF5F7FA);
  final Color _textColor = const Color(0xFF2D3748);

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  List<Map<String, dynamic>> _getFilteredOperations(String type) {
    return widget.transferHistory.where((operation) => operation['type'] == type).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(widget.t('history')),
        backgroundColor: _secondaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Обновленные табы - растянутые на всю ширину с уменьшенной высотой
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildTab('Переводы', 0),
                _buildTab('Инвестиции', 1),
                _buildTab('Депозиты', 2),
                _buildTab('Платежи', 3),
              ],
            ),
          ),
          
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String text, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12), // Уменьшена высота
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isSelected ? _secondaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: isSelected ? _secondaryColor : Colors.grey.shade300,
              width: 2,
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : _textColor,
              fontWeight: FontWeight.w600,
              fontSize: 12, // Уменьшен шрифт
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedTab) {
      case 0: return _buildTransfers();
      case 1: return _buildInvestments();
      case 2: return _buildDeposits();
      case 3: return _buildPayments();
      default: return _buildTransfers();
    }
  }

  Widget _buildTransfers() {
    final transfers = _getFilteredOperations('Перевод');
    
    return transfers.isEmpty
        ? _buildEmptyState('История переводов пуста')
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: transfers.length,
            itemBuilder: (context, index) {
              final transfer = transfers[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                  title: Text(
                    transfer['description'] ?? 'Перевод',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(_formatDate(transfer['date'])),
                  trailing: Text(
                    '-${transfer['amount'].toStringAsFixed(0)} ₸',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          );
  }

  Widget _buildInvestments() {
    final investments = _getFilteredOperations('Инвестиция');
    final allInvestments = [...investments, ..._investmentHistory];
    
    return allInvestments.isEmpty
        ? _buildEmptyState('История инвестиций пуста')
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: allInvestments.length,
            itemBuilder: (context, index) {
              final investment = allInvestments[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.trending_up, color: Colors.white, size: 20),
                  ),
                  title: Text(
                    investment['description'] ?? investment['title'],
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_formatDate(investment['date'])),
                      if (investment['profit'] != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          investment['profit'].toString().contains('+') 
                              ? investment['profit'].toString()
                              : '+${investment['profit']} ₸',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: Text(
                    '${investment['amount'].toStringAsFixed(0)} ₸',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
  }

  Widget _buildDeposits() {
    final deposits = _getFilteredOperations('Депозит');
    final allDeposits = [...deposits, ..._depositHistory];
    
    return allDeposits.isEmpty
        ? _buildEmptyState('История депозитов пуста')
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: allDeposits.length,
            itemBuilder: (context, index) {
              final deposit = allDeposits[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.purple,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.savings, color: Colors.white, size: 20),
                  ),
                  title: Text(
                    deposit['description'] ?? deposit['title'],
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_formatDate(deposit['date'])),
                      if (deposit['profit'] != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          deposit['profit'].toString().contains('+') 
                              ? deposit['profit'].toString()
                              : '+${deposit['profit']} ₸',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: Text(
                    '${deposit['amount'].toStringAsFixed(0)} ₸',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
  }

  Widget _buildPayments() {
    final payments = _getFilteredOperations('Платеж');
    
    return payments.isEmpty
        ? _buildEmptyState('История платежей пуста')
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            itemBuilder: (context, index) {
              final payment = payments[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.payment, color: Colors.white, size: 20),
                  ),
                  title: Text(
                    payment['description'] ?? 'Платеж',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_formatDate(payment['date'])),
                      const SizedBox(height: 4),
                      Text(
                        'Получатель: ${payment['recipient']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: Text(
                    '-${payment['amount'].toStringAsFixed(0)} ₸',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _selectedTab == 0 ? Icons.send :
            _selectedTab == 1 ? Icons.trending_up : 
            _selectedTab == 2 ? Icons.savings : 
            Icons.payment,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}