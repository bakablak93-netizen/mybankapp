import 'package:flutter/material.dart';

class CloseAccountPage extends StatefulWidget {
  final String Function(String) t;
  final List<Map<String, dynamic>> userDeposits;
  final Function(Map<String, dynamic>) onAddToHistory;

  const CloseAccountPage({
    super.key,
    required this.t,
    required this.userDeposits,
    required this.onAddToHistory,
  });

  @override
  State<CloseAccountPage> createState() => _CloseAccountPageState();
}

class _CloseAccountPageState extends State<CloseAccountPage> {
  final List<Map<String, dynamic>> _userAccounts = [
    {
      'type': 'Текущий счет',
      'number': 'KZ123456789012345678',
      'balance': 125400.0,
      'currency': '₸',
      'openingDate': '15.01.2024',
      'status': 'Активен',
    },
    {
      'type': 'Сберегательный счет',
      'number': 'KZ987654321098765432',
      'balance': 50000.0,
      'currency': '₸',
      'openingDate': '20.01.2024',
      'status': 'Активен',
    },
  ];

  
  void _showCloseAccountDialog(Map<String, dynamic> account) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Закрытие счета ${account['type']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Номер счета: ${account['number']}'),
            Text('Баланс: ${account['balance']} ${account['currency']}'),
            const SizedBox(height: 16),
            const Text(
              'Вы уверены, что хотите закрыть этот счет?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'После закрытия счета:',
              style: TextStyle(fontSize: 12),
            ),
            const Text('• Средства будут переведены на основной счет', style: TextStyle(fontSize: 12)),
            const Text('• Счет будет заблокирован', style: TextStyle(fontSize: 12)),
            const Text('• Восстановление счета невозможно', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => _closeAccount(account),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Закрыть счет', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _closeAccount(Map<String, dynamic> account) {
    if (account['balance'] > 0) {
      _showTransferFundsDialog(account);
    } else {
      _processAccountClosure(account);
    }
  }

  void _showTransferFundsDialog(Map<String, dynamic> account) {
  String? selectedTargetAccount;

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Перевод средств'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('На счете ${account['balance']} ${account['currency']}'),
              const SizedBox(height: 16),
              const Text('Выберите счет для перевода средств:'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>( // Убедитесь что здесь String
                value: selectedTargetAccount,
                decoration: const InputDecoration(
                  labelText: 'Целевой счет',
                  border: OutlineInputBorder(),
                ),
                items: _userAccounts
                    .where((acc) => acc['number'] != account['number'])
                    .map<DropdownMenuItem<String>>((acc) => DropdownMenuItem<String>( // Явно укажите тип
                          value: acc['number'] as String, // Приведите к String
                          child: Text('${acc['type']} (${acc['number']})'),
                        ))
                    .toList(),
                onChanged: (String? value) { // Укажите тип для value
                  setDialogState(() {
                    selectedTargetAccount = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: selectedTargetAccount == null ? null : () {
                _processAccountClosure(account, targetAccount: selectedTargetAccount);
                Navigator.pop(context);
              },
              child: const Text('Перевести и закрыть'),
            ),
          ],
        );
      },
    ),
  );
}
  
  void _processAccountClosure(Map<String, dynamic> account, {String? targetAccount}) {
    setState(() {
      account['status'] = 'Закрыт';
      account['closingDate'] = '${DateTime.now().day.toString().padLeft(2, '0')}.${DateTime.now().month.toString().padLeft(2, '0')}.${DateTime.now().year}';
    });

    // Добавляем в историю
    widget.onAddToHistory({
      'type': 'Закрытие счета',
      'recipient': account['type'],
      'amount': 0.0,
      'date': DateTime.now(),
      'description': 'Закрытие счета ${account['number']}',
    });

    _showSuccessDialog(account);
  }

  void _showSuccessDialog(Map<String, dynamic> account) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Счет закрыт'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Счет ${account['type']} успешно закрыт.'),
            Text('Номер: ${account['number']}'),
            Text('Дата закрытия: ${account['closingDate']}'),
            const SizedBox(height: 8),
            const Text(
              'Средства были переведены на ваш основной счет.',
              style: TextStyle(fontSize: 12, color: Colors.green),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(Map<String, dynamic> account) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  account['type'],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: account['status'] == 'Активен' ? Colors.green.shade100 : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    account['status'],
                    style: TextStyle(
                      color: account['status'] == 'Активен' ? Colors.green.shade800 : Colors.red.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Номер счета: ${account['number']}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Баланс:'),
                Text(
                  '${account['balance']} ${account['currency']}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Дата открытия: ${account['openingDate']}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            if (account['closingDate'] != null) ...[
              const SizedBox(height: 4),
              Text(
                'Дата закрытия: ${account['closingDate']}',
                style: const TextStyle(fontSize: 12, color: Colors.red),
              ),
            ],
            const SizedBox(height: 12),
            if (account['status'] == 'Активен') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showCloseAccountDialog(account),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Закрыть счет'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeAccounts = _userAccounts.where((account) => account['status'] == 'Активен').toList();
    final closedAccounts = _userAccounts.where((account) => account['status'] == 'Закрыт').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Закрытие счетов'),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Информационный баннер
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info, color: Colors.blue, size: 24),
                SizedBox(height: 8),
                Text(
                  'Закрытие счетов',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Вы можете закрыть неиспользуемые счета. Перед закрытием убедитесь, что на счете нет средств или переведите их на другой счет.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Активные счета
          if (activeAccounts.isNotEmpty) ...[
            const Text(
              'Активные счета',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...activeAccounts.map((account) => _buildAccountCard(account)),
          ],

          // Закрытые счета
          if (closedAccounts.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text(
              'Закрытые счета',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ...closedAccounts.map((account) => _buildAccountCard(account)),
          ],

          if (activeAccounts.isEmpty && closedAccounts.isEmpty) ...[
            const SizedBox(height: 60),
            Column(
              children: [
                Icon(Icons.account_balance_wallet, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                const Text(
                  'Нет доступных счетов',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}