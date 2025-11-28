import 'package:flutter/material.dart';

class CreditsPage extends StatefulWidget {
  final String Function(String) t;
  final Function(Map<String, dynamic>)? onAddToHistory;

  const CreditsPage({
    super.key,
    required this.t,
    this.onAddToHistory,
  });

  @override
  State<CreditsPage> createState() => _CreditsPageState();
}

class _CreditsPageState extends State<CreditsPage> {
  int _selectedTab = 0;

  final List<Map<String, dynamic>> _creditProducts = [
    {
      'title': 'Потребительский кредит',
      'description': 'На любые цели без залога',
      'amount': 5000000.0,
      'rate': 15.9,
      'term': 60,
      'icon': Icons.shopping_cart,
      'color': Colors.blue.shade700,
      'details': 'Кредит на любые цели без залога и поручителей. Быстрое рассмотрение заявки.',
      'requirements': 'Возраст от 21 года, стаж работы от 3 месяцев',
    },
    {  
      'title': 'Ипотека',
      'description': 'На покупку недвижимости',
      'amount': 50000000.0,
      'rate': 12.5,
      'term': 240,
      'icon': Icons.home,
      'color': Colors.green.shade700,
      'details': 'Ипотечный кредит на покупку готового или строящегося жилья.',
      'requirements': 'Первоначальный взнос от 20%, возраст от 21 до 65 лет',
    },
    {
      'title': 'Автокредит',
      'description': 'На покупку автомобиля',
      'amount': 15000000.0,
      'rate': 13.9,
      'term': 84,
      'icon': Icons.directions_car,
      'color': Colors.orange.shade700,
      'details': 'Кредит на покупку нового или подержанного автомобиля.',
      'requirements': 'Возраст от 21 года, стаж работы от 6 месяцев',
    },
    {
      'title': 'Образовательный кредит',
      'description': 'На обучение в вузах',
      'amount': 3000000.0,
      'rate': 10.9,
      'term': 60,
      'icon': Icons.school,
      'color': Colors.purple.shade700,
      'details': 'Кредит на оплату обучения в высших учебных заведениях.',
      'requirements': 'Возраст от 18 лет, зачисление в учебное заведение',
    },
  ];

  final List<Map<String, dynamic>> _myCredits = [
    {
      'title': 'Потребительский кредит',
      'amount': 1500000.0,
      'remaining': 1250000.0,
      'nextPayment': 25000.0,
      'nextPaymentDate': '15.02.2024',
      'rate': '15.9%',
      'term': '60 месяцев',
      'openingDate': '15.01.2024',
    },
  ];

  // Цветовая схема как в MainApp
  final Color _primaryColor = const Color(0xFF00C6FF);
  final Color _secondaryColor = const Color(0xFF0072FF);
  final Color _backgroundColor = const Color(0xFFF5F7FA);
  final Color _textColor = const Color(0xFF2D3748);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Кредиты'),
        backgroundColor: _secondaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Табы как в истории - растянутые на всю ширину с уменьшенной высотой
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
                _buildTab('Мои кредиты', 0),
                _buildTab('Оформить', 1),
                _buildTab('Калькулятор', 2),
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
            borderRadius: BorderRadius.circular(25), // Скругленные углы как круг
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
      case 0: return _buildMyCredits();
      case 1: return _buildCreditProducts();
      case 2: return _buildCreditCalculator();
      default: return _buildMyCredits();
    }
  }

  Widget _buildMyCredits() {
    return _myCredits.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.credit_card, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                const Text(
                  'У вас нет активных кредитов',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _myCredits.length,
            itemBuilder: (context, index) {
              final credit = _myCredits[index];
              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.credit_card, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              credit['title'] ?? 'Кредит',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildCreditDetailRow('Общая сумма', '${(credit['amount'] ?? 0).toStringAsFixed(0)} ₸'),
                      _buildCreditDetailRow('Остаток долга', '${(credit['remaining'] ?? 0).toStringAsFixed(0)} ₸'),
                      _buildCreditDetailRow('Процентная ставка', credit['rate'] ?? '0%'),
                      _buildCreditDetailRow('Следующий платеж', '${(credit['nextPayment'] ?? 0).toStringAsFixed(0)} ₸'),
                      _buildCreditDetailRow('Дата платежа', credit['nextPaymentDate'] ?? 'Не указана'),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _showCreditDetailsPage(credit),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _secondaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            'Детали кредита',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _buildCreditDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCreditProducts() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Кнопка для создания кредита с произвольными параметрами
        Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.purple.shade400,
                  Colors.purple.shade700,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _showCustomCreditApplication(),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Индивидуальный кредит',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Создайте кредит с вашими параметрами',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Ставка 18%',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        
        // Существующие кредитные продукты
        ..._creditProducts.map((product) => Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (product['color'] as Color?) ?? _secondaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        (product['icon'] as IconData?) ?? Icons.credit_card,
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
                            product['title'] ?? 'Кредитный продукт',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            product['description'] ?? '',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildProductDetail('Сумма', '${(product['amount'] as double).toStringAsFixed(0)} ₸'),
                      _buildProductDetail('Ставка', '${(product['rate'] as double).toStringAsFixed(1)}%'),
                      _buildProductDetail('Срок', '${product['term']} месяцев'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _applyForCredit(product, product['amount'] as double, product['term'] as int),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (product['color'] as Color?) ?? _secondaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Оформить',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )).toList(),
      ],
    );
  }

  Widget _buildProductDetail(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildCreditCalculator() {
    return CreditCalculatorWidget();
  }

  void _showCustomCreditApplication() {
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => CustomCreditApplicationPage(
        onApply: _applyForCustomCredit,
      )
    ));
  }

  void _applyForCustomCredit(double amount, int term) {
    // Фиксированная ставка 18% для индивидуального кредита
    final customProduct = {
      'title': 'Индивидуальный кредит',
      'amount': amount,
      'rate': 18.0,
      'term': term,
    };
    
    _showPaymentSuccess(context, 'Заявка отправлена!', 
      'Кредит: Индивидуальный кредит\nСумма: ${amount.toStringAsFixed(0)} ₸\nСрок: $term месяцев\nСтавка: 18.0%');
  }

  void _applyForCredit(Map<String, dynamic> product, double amount, int term) {
    _showPaymentSuccess(context, 'Заявка отправлена!', 
      'Кредит: ${product['title']}\nСумма: ${amount.toStringAsFixed(0)} ₸\nСрок: $term месяцев\nСтавка: ${product['rate']}%');
  }

  void _showPaymentSuccess(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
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
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  void _showCreditDetailsPage(Map<String, dynamic> credit) {
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => CreditDetailsPage(
        credit: credit,
        onAddToHistory: widget.onAddToHistory,
      )
    ));
  }
}

// Остальные классы (CustomCreditApplicationPage, CreditDetailsPage, CreditCalculatorWidget) 
// остаются без изменений, как в предыдущем коде

class CustomCreditApplicationPage extends StatefulWidget {
  final Function(double, int) onApply;

  const CustomCreditApplicationPage({
    super.key,
    required this.onApply,
  });

  @override
  State<CustomCreditApplicationPage> createState() => _CustomCreditApplicationPageState();
}

class _CustomCreditApplicationPageState extends State<CustomCreditApplicationPage> {
  final TextEditingController _amountController = TextEditingController();
  String _selectedTerm = '12';
  final List<String> _terms = ['6', '12', '24', '36', '48', '60', '72', '84', '96'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Индивидуальный кредит'),
        backgroundColor: const Color(0xFF0072FF),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade400,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.star, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Кредит с индивидуальными параметрами',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info, color: Colors.purple),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ставка фиксированная - 18% годовых',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Поле ввода суммы с градиентом
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.grey.shade100,
                    Colors.white,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Сумма кредита (₸)',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  prefixText: '₸ ',
                ),
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 20),
            
            const Text(
              'Срок кредита:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _terms.map((term) {
                final isSelected = _selectedTerm == term;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTerm = term;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF0072FF) : Colors.transparent,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF0072FF) : Colors.grey.shade300,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      '$term мес.',
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(_amountController.text) ?? 0;
                  if (amount > 0) {
                    widget.onApply(amount, int.parse(_selectedTerm));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Введите корректную сумму')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade700,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  'Подать заявку',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CreditDetailsPage extends StatelessWidget {
  final Map<String, dynamic> credit;
  final Function(Map<String, dynamic>)? onAddToHistory;

  const CreditDetailsPage({
    super.key,
    required this.credit,
    this.onAddToHistory,
  });

  void _makePayment(BuildContext context) {
    final amountController = TextEditingController(text: (credit['nextPayment'] ?? 0).toStringAsFixed(0));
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
                children: [
                  const Text(
                    'Оплата кредита',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildPaymentDetailRow('Кредит:', credit['title'] ?? 'Кредит'),
                        _buildPaymentDetailRow('Следующий платеж:', '${(credit['nextPayment'] ?? 0).toStringAsFixed(0)} ₸'),
                        _buildPaymentDetailRow('Дата платежа:', credit['nextPaymentDate'] ?? 'Не указана'),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'Сумма оплаты',
                      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                      prefixText: '₸ ',
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 18),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: isProcessing ? null : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Отмена'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isProcessing ? null : () async {
                            final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                            
                            if (amount <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Введите корректную сумму')),
                              );
                              return;
                            }
                            
                            setDialogState(() => isProcessing = true);
                            await Future.delayed(const Duration(seconds: 2));
                            setDialogState(() => isProcessing = false);
                            
                            // Добавляем в историю
                            onAddToHistory?.call({
                              'type': 'Перевод',
                              'recipient': 'Оплата кредита: ${credit['title']}',
                              'amount': amount,
                              'date': DateTime.now(),
                              'description': 'Оплата кредита ${credit['title']}',
                            });

                            // Показываем успех с зеленым кругом
                            _showPaymentSuccess(context, amount);
                            
                            Navigator.pop(context); // Закрываем диалог оплаты
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isProcessing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text(
                                  'Оплатить',
                                  style: TextStyle(color: Colors.white, fontSize: 16),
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

  void _showPaymentSuccess(BuildContext context, double amount) {
    showDialog(
      context: context,
      barrierDismissible: false,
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
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                'Оплата выполнена!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text('Кредит: ${credit['title']}'),
              Text('Сумма: ${amount.toStringAsFixed(0)} ₸'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildPaymentDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали кредита'),
        backgroundColor: const Color(0xFF0072FF),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0072FF),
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
                                credit['title'] ?? 'Кредит',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Остаток долга: ${(credit['remaining'] ?? 0).toStringAsFixed(0)} ₸',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Информация о кредите',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('Общая сумма:', '${(credit['amount'] ?? 0).toStringAsFixed(0)} ₸'),
                  _buildDetailRow('Остаток долга:', '${(credit['remaining'] ?? 0).toStringAsFixed(0)} ₸'),
                  _buildDetailRow('Процентная ставка:', credit['rate'] ?? '0%'),
                  _buildDetailRow('Срок кредита:', credit['term'] ?? '0 месяцев'),
                  _buildDetailRow('Следующий платеж:', '${(credit['nextPayment'] ?? 0).toStringAsFixed(0)} ₸'),
                  _buildDetailRow('Дата платежа:', credit['nextPaymentDate'] ?? 'Не указана'),
                  _buildDetailRow('Дата открытия:', credit['openingDate'] ?? 'Не указана'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Управление кредитом',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _makePayment(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Оплатить кредит',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CreditCalculatorWidget extends StatefulWidget {
  @override
  State<CreditCalculatorWidget> createState() => _CreditCalculatorWidgetState();
}

class _CreditCalculatorWidgetState extends State<CreditCalculatorWidget> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _rateController = TextEditingController(text: '15.9');
  final TextEditingController _termController = TextEditingController(text: '12');
  
  String _selectedField = 'amount';
  double _monthlyPayment = 0.0;
  double _totalPayment = 0.0;
  double _totalInterest = 0.0;

  final List<String> _terms = ['6', '12', '24', '36', '48', '60', '72', '84', '96'];

  @override
  void initState() {
    super.initState();
    _calculatePayment();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    _termController.dispose();
    super.dispose();
  }

  void _calculatePayment() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final term = int.tryParse(_termController.text) ?? 12;
    final rate = double.tryParse(_rateController.text) ?? 15.9;

    if (amount > 0 && term > 0 && rate > 0) {
      final monthlyRate = rate / 100 / 12;
      _monthlyPayment = amount * monthlyRate * _pow(1 + monthlyRate, term) / (_pow(1 + monthlyRate, term) - 1);
      _totalPayment = _monthlyPayment * term;
      _totalInterest = _totalPayment - amount;
    } else {
      _monthlyPayment = 0.0;
      _totalPayment = 0.0;
      _totalInterest = 0.0;
    }
    
    setState(() {});
  }

  double _pow(double base, int exponent) {
    double result = 1;
    for (int i = 0; i < exponent; i++) {
      result *= base;
    }
    return result;
  }

  void _onKeyPressed(String key) {
    TextEditingController currentController;
    
    switch (_selectedField) {
      case 'amount':
        currentController = _amountController;
        break;
      case 'rate':
        currentController = _rateController;
        break;
      case 'term':
        currentController = _termController;
        break;
      default:
        currentController = _amountController;
    }

    if (key == '⌫') {
      if (currentController.text.isNotEmpty) {
        currentController.text = currentController.text.substring(0, currentController.text.length - 1);
      }
    } else if (key == '.' && !currentController.text.contains('.')) {
      currentController.text += key;
    } else if (key != '.') {
      currentController.text += key;
    }
    
    _calculatePayment();
  }

  Widget _buildNumberButton(String number) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        child: Material(
          shape: const CircleBorder(),
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _onKeyPressed(number),
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade100,
              ),
              child: Center(
                child: Text(
                  number,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        child: Material(
          shape: const CircleBorder(),
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _onKeyPressed('⌫'),
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade100,
              ),
              child: const Center(
                child: Icon(
                  Icons.backspace,
                  size: 24,
                  color: Colors.red,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDecimalButton() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        child: Material(
          shape: const CircleBorder(),
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _onKeyPressed('.'),
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade100,
              ),
              child: const Center(
                child: Text(
                  '.',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Кредитный калькулятор',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          
          // Поле суммы кредита без контура с градиентом
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedField = 'amount';
              });
            },
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.grey.shade100,
                    Colors.white,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Сумма кредита (₸)',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  prefixText: '₸ ',
                ),
                keyboardType: TextInputType.number,
                readOnly: true,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Поле процентной ставки без контура с градиентом и возможностью редактирования
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedField = 'rate';
              });
            },
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.grey.shade100,
                    Colors.white,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _rateController,
                decoration: const InputDecoration(
                  labelText: 'Процентная ставка (%)',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  suffixText: '%',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 18),
                onChanged: (value) {
                  _calculatePayment();
                },
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Поле срока кредита с выбором из списка
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Срок кредита (мес.):',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _terms.map((term) {
                  final isSelected = _termController.text == term;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _termController.text = term;
                        _calculatePayment();
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF0072FF) : Colors.transparent,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF0072FF) : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        '$term мес.',
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Цифровая клавиатура
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                // Ряд 1: 1, 2, 3
                Row(
                  children: [
                    _buildNumberButton('1'),
                    _buildNumberButton('2'),
                    _buildNumberButton('3'),
                  ],
                ),
                // Ряд 2: 4, 5, 6
                Row(
                  children: [
                    _buildNumberButton('4'),
                    _buildNumberButton('5'),
                    _buildNumberButton('6'),
                  ],
                ),
                // Ряд 3: 7, 8, 9
                Row(
                  children: [
                    _buildNumberButton('7'),
                    _buildNumberButton('8'),
                    _buildNumberButton('9'),
                  ],
                ),
                // Ряд 4: Десятичная, 0, Удаление
                Row(
                  children: [
                    _buildDecimalButton(),
                    _buildNumberButton('0'),
                    _buildDeleteButton(),
                  ],
                ),
              ],
            ),
          ),
          
          if (_monthlyPayment > 0) ...[
            const SizedBox(height: 24),
            Card(
              color: Colors.blue.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildCalculationRow('Ежемесячный платеж', '${_monthlyPayment.toStringAsFixed(0)} ₸'),
                    _buildCalculationRow('Общая сумма выплат', '${_totalPayment.toStringAsFixed(0)} ₸'),
                    _buildCalculationRow('Переплата по процентам', '${_totalInterest.toStringAsFixed(0)} ₸'),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCalculationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }
}