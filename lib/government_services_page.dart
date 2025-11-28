import 'package:flutter/material.dart';

class GovernmentServicesPage extends StatefulWidget {
  final String Function(String) t;
  final Function(Map<String, dynamic>)? onAddToHistory;

  const GovernmentServicesPage({
    super.key,
    required this.t,
    this.onAddToHistory,
  });

  @override
  State<GovernmentServicesPage> createState() => _GovernmentServicesPageState();
}

class _GovernmentServicesPageState extends State<GovernmentServicesPage> {
  final List<Map<String, dynamic>> _governmentServices = [
    {
      'title': 'Налоги',
      'icon': Icons.account_balance,
      'color': Colors.blue.shade700,
      'services': [
        'Индивидуальный подоходный налог (ИПН)',
        'Налог на транспортные средства',
        'Земельный налог',
        'Налог на имущество'
      ],
    },
    {
      'title': 'Штрафы',
      'icon': Icons.gavel,
      'color': Colors.blue.shade600,
      'services': [
        'Дорожные штрафы (ПДД)',
        'Административные штрафы',
        'Налоговые штрафы',
        'Судебные штрафы'
      ],
    },
    {
      'title': 'Госпошлины',
      'icon': Icons.description,
      'color': Colors.blue.shade500,
      'services': [
        'Регистрация юридического лица',
        'Получение паспорта',
        'Регистрация брака',
        'Регистрация недвижимости',
        'Получение лицензий',
        'Нотариальные услуги'
      ],
    },
    {
      'title': 'Коммунальные услуги',
      'icon': Icons.home,
      'color': Colors.blue.shade400,
      'services': [
        'Электричество (KEGOC)',
        'Водоснабжение',
        'Газоснабжение',
        'Отопление'
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Государственные услуги'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _governmentServices.length,
        itemBuilder: (context, index) {
          final category = _governmentServices[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: category['color'] as Color,
                  shape: BoxShape.circle,
                ),
                child: Icon(category['icon'] as IconData, color: Colors.white, size: 24),
              ),
              title: Text(
                category['title'],
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    (category['services'] as List<String>).join(', '),
                    style: const TextStyle(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showServicePaymentDialog(
                category['title'] as String,
                category['services'] as List<String>,
              ),
            ),
          );
        },
      ),
    );
  }

  void _showServicePaymentDialog(String category, List<String> services) {
    final accountController = TextEditingController();
    final amountController = TextEditingController();
    String? selectedService;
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
                  Text(
                    'Оплата: $category',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Выбор услуги - ИСПРАВЛЕННЫЙ DropdownButtonFormField
                  DropdownButtonFormField<String>(
                    value: selectedService,
                    decoration: const InputDecoration(
                      labelText: 'Выберите услугу',
                      border: OutlineInputBorder(),
                    ),
                    items: services.map((service) {
                      return DropdownMenuItem(
                        value: service,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.6, // Ограничиваем ширину
                          child: Text(
                            service,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedService = value;
                      });
                    },
                    isExpanded: true, // Добавляем это свойство
                  ),

                  const SizedBox(height: 16),

                  // Номер счета/ИИН
                  TextField(
                    controller: accountController,
                    decoration: const InputDecoration(
                      labelText: 'Номер счета/ИИН',
                      border: OutlineInputBorder(),
                    ),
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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Отмена'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: isProcessing ? null : () async {
                            if (selectedService == null || accountController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Заполните все поля')),
                              );
                              return;
                            }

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
                            widget.onAddToHistory?.call({
                              'type': 'Госуслуга',
                              'recipient': selectedService!,
                              'amount': amount,
                              'date': DateTime.now(),
                              'description': 'Оплата $category - $selectedService',
                            });

                            _showSuccessDialog(amount, selectedService!, accountController.text);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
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
                  color: Colors.blue.shade700,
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
                    backgroundColor: Colors.blue.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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