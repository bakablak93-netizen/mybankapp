import 'dart:async';
import 'package:flutter/material.dart';

class PaymentsPage extends StatefulWidget {
  final String Function(String) t;
  final Function(Map<String, dynamic>) onAddToHistory;

  const PaymentsPage({
    super.key, 
    required this.t,
    required this.onAddToHistory
  });

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  final List<Map<String, dynamic>> _paymentCategories = [
    {
      'title': 'Мобильная связь',
      'icon': Icons.phone_android,
      'color': Colors.blue.shade700,
      'services': ['Activ', 'Beeline', 'Tele2/Altel', 'Kcell'],
    },
    {
      'title': 'Коммунальные услуги',
      'icon': Icons.home,
      'color': Colors.green.shade700,
      'services': ['Электричество', 'Вода', 'Газ', 'Отопление']
    },
    {
      'title': 'Интернет и ТВ',
      'icon': Icons.wifi,
      'color': Colors.orange.shade700,
      'services': ['Казахтелеком', 'Beeline', 'Сайман']
    },
    {
      'title': 'Штрафы и налоги',
      'icon': Icons.gavel,
      'color': Colors.purple.shade700,
      'services': ['Дорожные штрафы', 'Налоги', 'Госпошлины']
    },
  ];

  // ПРОСТАЯ ПРОВЕРКА НОМЕРА
  String? _validatePhoneNumber(String phone, String? service) {
    if (service == null || phone.isEmpty) {
      return null;
    }

    // Очищаем номер
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    // Проверяем длину
    if (cleanPhone.length != 11) {
      return 'Номер должен содержать 11 цифр';
    }

    // Проверяем начало номера
    if (!cleanPhone.startsWith('8') && !cleanPhone.startsWith('7')) {
      return 'Номер должен начинаться с 8 или +7';
    }

    // Берем префикс (цифры 2,3,4)
    final prefix = cleanPhone.substring(1, 4);

    // Проверяем по операторам
    switch (service) {
      case 'Activ':
        if (prefix != '701' && prefix != '702' && prefix != '775' && prefix != '778') {
          return 'Activ: номер должен содержать 701, 702, 775 или 778';
        }
        break;
      
      case 'Beeline':
        if (prefix != '705' && prefix != '771' && prefix != '776' && prefix != '777') {
          return 'Beeline: номер должен содержать 705, 771, 776 или 777';
        }
        break;
      
      case 'Tele2/Altel':
        if (prefix != '700' && prefix != '707' && prefix != '708' && prefix != '747') {
          return 'Tele2/Altel: номер должен содержать 700, 707, 708 или 747';
        }
        break;
      
      case 'Kcell':
        // Kcell принимает все номера
        break;
    }
    
    return null;
  }

  void _showPaymentDialog(String category, List<String> services) {
    // Для мобильной связи используем расширенный диалог с проверкой номера
    if (category == 'Мобильная связь') {
      _showMobilePaymentDialog(category, services);
    } else {
      // Для остальных категорий используем упрощенный диалог
      showDialog(
        context: context,
        builder: (context) => PaymentDialog(
          category: category, 
          services: services,
          onAddToHistory: widget.onAddToHistory,
        ),
      );
    }
  }

  void _showMobilePaymentDialog(String category, List<String> services) {
    final phoneController = TextEditingController();
    final amountController = TextEditingController();
    String? selectedService;
    bool isProcessing = false;
    String? errorText;

    void updateErrorText() {
      errorText = _validatePhoneNumber(phoneController.text, selectedService);
    }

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
                  Text(
                    'Оплата: $category',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Выбор услуги
                  DropdownButtonFormField<String>(
                    value: selectedService,
                    decoration: const InputDecoration(
                      labelText: 'Выберите оператора',
                      border: OutlineInputBorder(),
                    ),
                    items: services.map((service) {
                      return DropdownMenuItem(
                        value: service,
                        child: Text(service),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedService = value;
                        updateErrorText();
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Номер телефона
                  TextField(
                    controller: phoneController,
                    decoration: InputDecoration(
                      labelText: 'Номер телефона',
                      border: const OutlineInputBorder(),
                      prefixText: '+7 ',
                      errorText: errorText,
                    ),
                    keyboardType: TextInputType.phone,
                    onChanged: (value) {
                      setDialogState(() {
                        updateErrorText();
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // Сумма
                  TextField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'Сумма',
                      border: OutlineInputBorder(),
                      prefixText: '₸ ',
                    ),
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 24),

                  // Кнопки
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: Colors.green.shade700),
                          ),
                          child: Text(
                            'Отмена',
                            style: TextStyle(color: Colors.green.shade700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: (isProcessing || errorText != null || selectedService == null) 
                              ? null 
                              : () async {
                                  if (isProcessing) return;

                                  final phone = phoneController.text.trim();
                                  final amount = double.tryParse(amountController.text.trim()) ?? 0.0;

                                  if (selectedService == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Выберите оператора')),
                                    );
                                    return;
                                  }

                                  if (phone.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Введите номер телефона')),
                                    );
                                    return;
                                  }

                                  if (amount <= 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Введите корректную сумму')),
                                    );
                                    return;
                                  }

                                  // Проверка баланса (имитация)
                                  if (amount > 100000) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Недостаточно средств на балансе')),
                                    );
                                    return;
                                  }

                                  setDialogState(() => isProcessing = true);
                                  await Future.delayed(const Duration(seconds: 2));
                                  setDialogState(() => isProcessing = false);

                                  // Добавляем в историю
                                  widget.onAddToHistory({
                                    'type': 'Платеж',
                                    'recipient': selectedService!,
                                    'amount': amount,
                                    'date': DateTime.now(),
                                    'description': 'Платеж $category - $phone',
                                  });

                                  _showSuccessDialog(amount, selectedService!, phone);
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
                                  'Оплатить',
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

  void _showSuccessDialog(double amount, String service, String account) {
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
                  color: Colors.green.shade700,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                'Платеж выполнен!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text('Услуга: $service'),
              Text('Счет: $account'),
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
                    backgroundColor: Colors.green.shade700,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.t('payments')),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _paymentCategories.length,
        itemBuilder: (context, index) {
          final category = _paymentCategories[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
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
                          color: category['color'] as Color,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(category['icon'] as IconData, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category['title'] as String,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              (category['services'] as List<String>).join(', '),
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildServiceDetail('Операторы', '${(category['services'] as List<String>).length}'),
                        _buildServiceDetail('Категория', category['title'] as String),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _showPaymentDialog(
                        category['title'] as String,
                        category['services'] as List<String>,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: category['color'] as Color,
                      ),
                      child: const Text(
                        'Выбрать',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceDetail(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class PaymentDialog extends StatefulWidget {
  final String category;
  final List<String> services;
  final Function(Map<String, dynamic>)? onAddToHistory;

  const PaymentDialog({
    super.key, 
    required this.category, 
    required this.services,
    this.onAddToHistory
  });

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  final TextEditingController _accountCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();
  String? _selectedService;
  bool _isProcessing = false;

  void _processPayment() async {
    if (_isProcessing) return;

    final account = _accountCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;

    if (account.isEmpty || _selectedService == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля корректно')),
      );
      return;
    }

    // Проверка баланса (имитация)
    if (amount > 100000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Недостаточно средств на балансе')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isProcessing = false);

    if (widget.onAddToHistory != null) {
      widget.onAddToHistory!({
        'type': 'Платеж',
        'recipient': _selectedService!,
        'amount': amount,
        'date': DateTime.now(),
        'description': 'Платеж ${widget.category} - $account',
      });
    }

    _showSuccessDialog(amount, _selectedService!, account);
  }

  void _showSuccessDialog(double amount, String service, String account) {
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
                  color: Colors.green.shade700,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                'Платеж выполнен!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text('Услуга: $service'),
              Text('Счет: $account'),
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
                    backgroundColor: Colors.green.shade700,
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

  @override
  void dispose() {
    _accountCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Оплата: ${widget.category}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedService,
              decoration: const InputDecoration(
                labelText: 'Выберите услугу',
                border: OutlineInputBorder(),
              ),
              items: widget.services.map((service) {
                return DropdownMenuItem(value: service, child: Text(service));
              }).toList(),
              onChanged: (value) => setState(() => _selectedService = value),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _accountCtrl,
              decoration: const InputDecoration(
                labelText: 'Номер счета/телефона',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountCtrl,
              decoration: const InputDecoration(
                labelText: 'Сумма',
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
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: Colors.green.shade700),
                    ),
                    child: Text(
                      'Отмена',
                      style: TextStyle(color: Colors.green.shade700),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _processPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isProcessing 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Оплатить', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}