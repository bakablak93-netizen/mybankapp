import 'package:flutter/material.dart';

class InvestmentDetailsPage extends StatelessWidget {
  final Map<String, dynamic> investment;

  const InvestmentDetailsPage({super.key, required this.investment});

  // ДОБАВЛЕНО: Метод для парсинга цвета
  Color _parseColor(dynamic colorValue) {
    if (colorValue is Color) return colorValue;
    if (colorValue is String) {
      switch (colorValue) {
        case 'Colors.blue.shade700': return Colors.blue.shade700;
        case 'Colors.green.shade700': return Colors.green.shade700;
        case 'Colors.orange.shade700': return Colors.orange.shade700;
        case 'Colors.purple.shade700': return Colors.purple.shade700;
        default: return Colors.blue.shade700;
      }
    }
    return Colors.blue.shade700;
  }

  @override
  Widget build(BuildContext context) {
    final investmentColor = _parseColor(investment['color']); // ИСПРАВЛЕНО: используем парсинг
    
    return Scaffold(
      appBar: AppBar(
        title: Text(investment['title']),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Основная информация
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: investmentColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(investment['icon'] as IconData, color: Colors.white, size: 40),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                investment['title'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                investment['description'],
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoItem('Текущая сумма', '${investment['currentAmount']} ₸'),
                      _buildInfoItem('Рост', '+${investment['growth']} ₸', isGrowth: true),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Детали инвестиции
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Детали инвестиции',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('Ожидаемая доходность:', investment['expectedReturn']),
                  _buildDetailRow('Уровень риска:', '${investment['risk']}'),
                  _buildDetailRow('Минимальная сумма:', '${investment['minAmount']} ₸'),
                  const SizedBox(height: 16),
                  const Text(
                    'Описание:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(investment['details']),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // История доходности
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'История доходности',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHistoryItem('Январь 2024', '+2.1%'),
                  _buildHistoryItem('Февраль 2024', '+1.8%'),
                  _buildHistoryItem('Март 2024', '+2.4%'),
                  _buildHistoryItem('Апрель 2024', '+1.9%'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, {bool isGrowth = false}) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isGrowth ? Colors.green : Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(String period, String growth) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(period, style: const TextStyle(fontSize: 14)),
          Text(
            growth,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}