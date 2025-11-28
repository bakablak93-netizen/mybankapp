import 'package:flutter/material.dart';

class CardsPage extends StatelessWidget {
  final String Function(String) t;
  final double balance;
  final Function(Map<String, dynamic>) onAddToHistory;

  const CardsPage({
    super.key, 
    required this.t, 
    required this.balance,
    required this.onAddToHistory
  });
  
  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> userCards = [
      {'title': 'Основная карта', 'number': '•••• 1234', 'balance': balance * 0.7},
      {'title': 'Кредитная карта', 'number': '•••• 5678', 'balance': balance * 0.3},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Карты и счета'),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Карты пользователя
          ...userCards.map((card) => 
            Column(
              children: [
                _buildCardItem(card, userCards, context),
                const SizedBox(height: 16),
              ],
            )
          ),
          
          const SizedBox(height: 24),
          
          // Кнопки действий
          _buildActionButton('Переводы', Icons.send, () {
            // Оригинальная логика для переводов
          }),
          
          const SizedBox(height: 12),
          
          _buildActionButton('Переводы между своими счетами', Icons.swap_horiz, () {
            _showInternalTransferDialog(context, userCards);
          }),
        ],
      ),
    );
  }

  Widget _buildCardItem(Map<String, dynamic> card, List<Map<String, dynamic>> userCards, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (context) => CardDetailsPage(
            card: card, 
            t: t,
            userCards: userCards,
          )
        ));
      },
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade700,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.credit_card, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card['title'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      card['number'],
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Text(
                '${card['balance'].toStringAsFixed(0)} ₸',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String text, IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green.shade700,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInternalTransferDialog(BuildContext context, List<Map<String, dynamic>> userCards) {
    String? selectedFromCard;
    String? selectedToCard;
    final amountController = TextEditingController();
    bool isProcessing = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Перевод между счетами',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  // Выбор карты отправителя
                  DropdownButtonFormField<String>(
                    value: selectedFromCard,
                    decoration: const InputDecoration(
                      labelText: 'С карты',
                      border: OutlineInputBorder(),
                    ),
                    items: userCards.map<DropdownMenuItem<String>>((card) {
                      return DropdownMenuItem<String>(
                        value: card['title'],
                        child: Text('${card['title']} (${card['balance'].toStringAsFixed(0)} ₸)'),
                      );
                    }).toList(),
                    onChanged: (value) => setDialogState(() => selectedFromCard = value),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Выбор карты получателя
                  DropdownButtonFormField<String>(
                    value: selectedToCard,
                    decoration: const InputDecoration(
                      labelText: 'На карту',
                      border: OutlineInputBorder(),
                    ),
                    items: userCards.map<DropdownMenuItem<String>>((card) {
                      return DropdownMenuItem<String>(
                        value: card['title'],
                        child: Text('${card['title']} (${card['balance'].toStringAsFixed(0)} ₸)'),
                      );
                    }).toList(),
                    onChanged: (value) => setDialogState(() => selectedToCard = value),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Сумма перевода
                  TextField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'Сумма перевода',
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
                          onPressed: isProcessing ? null : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Отмена'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isProcessing ? null : () async {
                            final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                            
                            if (selectedFromCard == null || selectedToCard == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Выберите карты для перевода')),
                              );
                              return;
                            }
                            
                            if (selectedFromCard == selectedToCard) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Нельзя перевести на ту же карту')),
                              );
                              return;
                            }
                            
                            if (amount <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Введите корректную сумму')),
                              );
                              return;
                            }
                            
                            final fromCard = userCards.firstWhere((card) => card['title'] == selectedFromCard);
                            if (amount > fromCard['balance']) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Недостаточно средств на карте')),
                              );
                              return;
                            }
                            
                            setDialogState(() => isProcessing = true);
                            await Future.delayed(const Duration(seconds: 2));
                            setDialogState(() => isProcessing = false);
                            
                            // Сохранение через историю
                            onAddToHistory({
                              'type': 'Перевод между счетами',
                              'recipient': selectedToCard!,
                              'amount': amount,
                              'date': DateTime.now(),
                              'description': 'Перевод с $selectedFromCard на $selectedToCard',
                            });

                            _showSuccessDialog(context, selectedFromCard!, selectedToCard!, amount);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: isProcessing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text(
                                  'Перевести',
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
        },
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, String fromCard, String toCard, double amount) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                'Перевод выполнен!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text('С карты: $fromCard'),
              Text('На карту: $toCard'),
              Text('Сумма: ${amount.toStringAsFixed(0)} ₸'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('OK', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CardDetailsPage extends StatefulWidget {
  final Map<String, dynamic> card;
  final String Function(String) t;
  final List<Map<String, dynamic>> userCards;

  const CardDetailsPage({
    super.key, 
    required this.card, 
    required this.t,
    required this.userCards,
  });

  @override
  State<CardDetailsPage> createState() => _CardDetailsPageState();
}

class _CardDetailsPageState extends State<CardDetailsPage> {
  final TextEditingController _amountController = TextEditingController();
  String? _selectedTargetCard;
  bool _isProcessing = false;

  // Используем локальное состояние для баланса текущей карты
  double _currentCardBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _currentCardBalance = widget.card['balance'];
  }

  Future<void> _transferBetweenAccounts() async {
    if (_isProcessing) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final targetCard = _selectedTargetCard;

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите корректную сумму')),
      );
      return;
    }

    if (targetCard == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите карту для перевода')),
      );
      return;
    }

    if (amount > _currentCardBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Недостаточно средств')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(seconds: 2));

    // Обновляем баланс
    setState(() {
      _currentCardBalance -= amount;
    });

    setState(() => _isProcessing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Перевод $amount ₸ на $targetCard выполнен')),
    );
    
    _amountController.clear();
    setState(() => _selectedTargetCard = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.card['title']),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Информация о карте
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade700,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.credit_card, color: Colors.white, size: 40),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.card['title'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.card['number'],
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Доступный баланс',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_currentCardBalance.toStringAsFixed(0)} ₸',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Перевод между счетами
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Перевод между счетами',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Выбор целевой карты
                  DropdownButtonFormField<String>(
                    value: _selectedTargetCard,
                    decoration: const InputDecoration(
                      labelText: 'На какую карту перевести',
                      border: OutlineInputBorder(),
                    ),
                    items: widget.userCards // ИСПРАВЛЕНО: используем widget.userCards
                        .where((card) => card['title'] != widget.card['title'])
                        .map<DropdownMenuItem<String>>((card) { // ИСПРАВЛЕНО: явно указываем тип
                      return DropdownMenuItem<String>(
                        value: card['title'],
                        child: Text('${card['title']} (${card['number']})'),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedTargetCard = value),
                  ),

                  const SizedBox(height: 16),

                  // Сумма перевода
                  TextField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Сумма перевода',
                      border: OutlineInputBorder(),
                      prefixText: '₸ ',
                    ),
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 20),

                  // Кнопка перевода
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _transferBetweenAccounts,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isProcessing
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                ),
                                SizedBox(width: 12),
                                Text('Перевод...', style: TextStyle(color: Colors.white)),
                              ],
                            )
                          : const Text(
                              'Выполнить перевод',
                              style: TextStyle(fontSize: 16, color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Быстрые действия
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Быстрые действия',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildActionChip('Блокировка карты', Icons.block),
                      _buildActionChip('Смена PIN', Icons.lock),
                      _buildActionChip('Лимиты', Icons.speed),
                      _buildActionChip('История операций', Icons.history),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip(String text, IconData icon) {
    return ActionChip(
      avatar: Icon(icon, size: 16),
      label: Text(text),
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Функция "$text" в разработке')),
        );
      },
    );
  }
}