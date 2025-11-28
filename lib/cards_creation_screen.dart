import 'package:flutter/material.dart';

class CardsCreationScreen extends StatefulWidget {
  final String Function(String) t;
  final Function(Map<String, dynamic>) onAddToHistory;
  final Function(Map<String, dynamic>) onAddCard;

  const CardsCreationScreen({
    super.key,
    required this.t,
    required this.onAddToHistory,
    required this.onAddCard,
  });

  @override
  State<CardsCreationScreen> createState() => _CardsCreationScreenState();
}

class _CardsCreationScreenState extends State<CardsCreationScreen> {
  final Color _primaryColor = const Color(0xFF00C6FF);
  final Color _secondaryColor = const Color(0xFF0072FF);
  final Color _backgroundColor = const Color(0xFFF5F7FA);
  final Color _textColor = const Color(0xFF2D3748);

  final List<Map<String, dynamic>> _availableCards = [
    {
      'id': 'iron',
      'title': 'Iron Card',
      'description': 'Базовая карта для повседневных расходов',
      'type': 'iron',
      'gradient': [
        const Color(0xFF808080),
        const Color(0xFFA9A9A9),
        const Color(0xFFC0C0C0),
      ],
      'features': ['Бесплатное обслуживание', 'Кэшбэк 1%', 'Мобильный банк'],
      'annualFee': 0,
    },
    {
      'id': 'travel',
      'title': 'Travel Card',
      'description': 'Карта для путешественников',
      'type': 'travel',
      'gradient': [
        const Color(0xFFFFD700),
        const Color(0xFFFFEC8B),
        const Color(0xFFFFFF00),
      ],
      'features': ['Страхование путешествий', 'Мильные баллы', 'Привилегии в аэропортах'],
      'annualFee': 5000,
    },
    {
      'id': 'dragon',
      'title': 'Dragon Card',
      'description': 'Премиальная карта с эксклюзивными привилегиями',
      'type': 'dragon',
      'gradient': [
        const Color(0xFF000000),
        const Color(0xFF2F4F4F),
        const Color(0xFF696969),
      ],
      'features': ['Персональный менеджер', 'Доступ в лаунжи', 'Повышенный кэшбэк'],
      'annualFee': 15000,
    },
    {
      'id': 'classical',
      'title': 'Classical Card',
      'description': 'Классическая карта с надежной защитой',
      'type': 'classical',
      'gradient': [
        const Color(0xFF2196F3),
        const Color(0xFF03A9F4),
        const Color(0xFF00BCD4),
      ],
      'features': ['Стандартные условия', 'Надежная защита', 'Бесплатное SMS-информирование'],
      'annualFee': 2000,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Открытие карты'),
        backgroundColor: _secondaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: _backgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Баннер
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 20),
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
                const Icon(Icons.credit_card, color: Colors.white, size: 40),
                const SizedBox(height: 10),
                const Text(
                  'Выберите карту',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${_availableCards.length} типа карт доступно',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          // Список карт
          ..._availableCards.map((card) => _buildCardItem(card)).toList(),
        ],
      ),
    );
  }

  Widget _buildCardItem(Map<String, dynamic> card) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
        children: [
          // Предпросмотр карты
          Container(
            height: 160,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: card['gradient'] as List<Color>,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 20,
                  left: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card['title'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '•••• •••• •••• ${_generateCardNumber()}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  child: Text(
                    'BCC BANK',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  right: 20,
                  child: Icon(
                    Icons.credit_card,
                    color: Colors.white.withOpacity(0.7),
                    size: 30,
                  ),
                ),
              ],
            ),
          ),

          // Информация о карте
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card['description'],
                  style: TextStyle(
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 12),
                ...(card['features'] as List<String>).map((feature) => 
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
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Годовое обслуживание:',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '${card['annualFee']} ₸',
                      style: TextStyle(
                        color: card['annualFee'] == 0 ? Colors.green : _textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _showCreateCardDialog(card);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Открыть карту'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _generateCardNumber() {
    return '${(1000 + DateTime.now().millisecondsSinceEpoch % 9000).toString().substring(0, 4)}';
  }

  void _showCreateCardDialog(Map<String, dynamic> card) {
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: card['gradient'] as List<Color>,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    card['title'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Открытие карты',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Вы уверены, что хотите открыть ${card['title']}?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 20),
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
                        _createCard(card);
                        Navigator.pop(context);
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
    );
  }

  void _createCard(Map<String, dynamic> cardPlan) {
    final newCard = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': cardPlan['title'],
      'type': cardPlan['type'],
      'cardNumber': _generateFullCardNumber(),
      'balance': 0.0,
      'gradient': cardPlan['gradient'],
      'createdDate': DateTime.now(),
      'currency': '₸',
      'status': 'active',
    };

    widget.onAddCard(newCard);

    // Добавляем в историю
    widget.onAddToHistory({
      'type': 'Карта',
      'amount': 0,
      'description': 'Открытие карты "${cardPlan['title']}"',
      'date': DateTime.now(),
      'category': 'card',
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Карта "${cardPlan['title']}" успешно открыта'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  String _generateFullCardNumber() {
    final random = DateTime.now().millisecondsSinceEpoch;
    return '${(4000 + random % 1000).toString().substring(0, 4)} ${(5000 + random % 1000).toString().substring(0, 4)} ${(6000 + random % 1000).toString().substring(0, 4)} ${(7000 + random % 1000).toString().substring(0, 4)}';
  }
}