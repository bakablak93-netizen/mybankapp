import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class AiChatPage extends StatefulWidget {
  final String Function(String) t;
  const AiChatPage({super.key, required this.t});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _messageCtrl = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isProcessing = false;
  final Random _random = Random();
  
  // Контекст пользователя (теперь используется)
  final Map<String, dynamic> _userContext = {
    'balance': 125400.0,
    'cards': [
      {'name': 'Основная карта', 'number': '•••• 1234', 'balance': 87780.0},
      {'name': 'Кредитная карта', 'number': '•••• 5678', 'balance': 37620.0},
    ],
    'deposits': [
      {'name': 'Сберегательный вклад', 'amount': 125400.0, 'rate': 8.5},
    ],
    'investments': [
      {'name': 'Kimex', 'amount': 75000.0, 'growth': 8250.0},
      {'name': 'Svyaznoi.kz', 'amount': 45000.0, 'growth': 6750.0},
    ],
    'lastTransactions': [
      {'type': 'Пополнение', 'amount': 3000, 'date': 'сегодня'},
      {'type': 'Магазин', 'amount': -540, 'date': 'вчера'},
      {'type': 'Перевод', 'amount': -2000, 'date': '2 дня назад'},
    ]
  };

  Future<void> _sendMessage() async {
    if (_isProcessing || _messageCtrl.text.trim().isEmpty) return;

    final message = _messageCtrl.text.trim();
    setState(() {
      _messages.add({'text': message, 'isUser': true, 'time': DateTime.now()});
      _isProcessing = true;
    });
    _messageCtrl.clear();

    // Имитация "думания" AI
    await Future.delayed(Duration(milliseconds: 500 + _random.nextInt(1000)));
    
    final response = _generateAIResponse(message);
    
    setState(() {
      _messages.add({'text': response, 'isUser': false, 'time': DateTime.now()});
      _isProcessing = false;
    });
  }

  String _generateAIResponse(String message) {
    final analysis = _analyzeMessage(message);
    return _generateContextualResponse(analysis);
  }

  Map<String, dynamic> _analyzeMessage(String message) {
    final lowerMessage = message.toLowerCase();
    
    return {
      'intent': _detectIntent(lowerMessage),
      'amount': _extractAmount(message),
      'urgency': _detectUrgency(lowerMessage),
      'sentiment': _detectSentiment(lowerMessage),
      'keywords': _extractKeywords(lowerMessage), // Теперь используется
      'context': _getConversationContext(),
    };
  }

  String _detectIntent(String message) {
    if (RegExp(r'(привет|здравств|добр|начать|hi|hello)').hasMatch(message)) return 'greeting';
    if (RegExp(r'(баланс|деньги|счет|сколько.*денег|остаток)').hasMatch(message)) return 'balance';
    if (RegExp(r'(перевод|отправ|перевес|отправь)').hasMatch(message)) return 'transfer';
    if (RegExp(r'(депозит|вклад|сбереж|накопит)').hasMatch(message)) return 'deposit';
    if (RegExp(r'(инвест|акци|доход|вложить)').hasMatch(message)) return 'investment';
    if (RegExp(r'(платеж|оплат|коммунал|жкх|связь)').hasMatch(message)) return 'payment';
    if (RegExp(r'(кредит|заем|взять|ипотек)').hasMatch(message)) return 'credit';
    if (RegExp(r'(карт|visa|mastercard)').hasMatch(message)) return 'cards';
    if (RegExp(r'(курс|валют|доллар|евро)').hasMatch(message)) return 'currency';
    if (RegExp(r'(истори|операц|транзакц)').hasMatch(message)) return 'history';
    if (RegExp(r'(контакт|поддерж|помощ|телефон)').hasMatch(message)) return 'contact';
    if (RegExp(r'(безопасн|парол|пин|защит)').hasMatch(message)) return 'security';
    if (RegExp(r'(спасиб|благодар)').hasMatch(message)) return 'thanks';
    
    return 'general';
  }

  String _generateContextualResponse(Map<String, dynamic> analysis) {
    final intent = analysis['intent'];
    final amount = analysis['amount'];
    final keywords = analysis['keywords']; // Теперь используется
    final sentiment = analysis['sentiment']; // Теперь используется

    // Используем данные из _userContext
    final userBalance = _userContext['balance'] as double;
    final userCards = _userContext['cards'] as List<dynamic>;
    final userInvestments = _userContext['investments'] as List<dynamic>;

    switch (intent) {
      case 'greeting':
        return _getRandomResponse([
          '🏦 **Добро пожаловать в JanaQ Bank!**\n\nЯ ваш AI-помощник. Готов помочь с любыми банковскими вопросами! 💫',
          '👋 Приветствую! Рад вас видеть. Чем могу помочь с финансами сегодня? 💼',
          '💫 Здравствуйте! JanaQ Bank к вашим услугам. Что вас интересует? 🏦'
        ]);

      case 'balance':
        if (amount > 0) {
          return '💰 **Запрос по ${amount.toStringAsFixed(0)} ₸**\n\nНа вашем счете достаточно средств! 💳 Доступно: ${userBalance.toStringAsFixed(0)} ₸';
        }
        
        // Используем реальные данные из контекста
        final mainCard = userCards[0];
        final creditCard = userCards[1];
        
        return '''
💰 **Ваш финансовый обзор:**

📊 Общий баланс: **${userBalance.toStringAsFixed(0)} ₸**
💳 ${mainCard['name']}: ${mainCard['balance'].toStringAsFixed(0)} ₸
💳 ${creditCard['name']}: ${creditCard['balance'].toStringAsFixed(0)} ₸
🏦 Депозиты: ${_userContext['deposits'][0]['amount'].toStringAsFixed(0)} ₸
📈 Инвестиции: ${_getTotalInvestments()} ₸

💡 Совет: Рассмотрите инвестиции для роста средств''';

      case 'transfer':
        if (amount > 0) {
          // Проверяем достаточно ли средств
          if (amount > userBalance) {
            return '⚠️ **Недостаточно средств**\n\nЗапрашиваемая сумма: ${amount.toStringAsFixed(0)} ₸\nДоступно: ${userBalance.toStringAsFixed(0)} ₸\n\n💡 Пополните счет или выберите меньшую сумму';
          }
          
          return '''
📤 **Перевод ${amount.toStringAsFixed(0)} ₸**

✅ Доступные способы:
• По номеру телефона
• По номеру карты  
• QR-код
• NFC

💸 Комиссия: 0 ₸ внутри банка
⚡ Мгновенное зачисление''';
        }
        return '''
📤 **Система переводов**

🚀 Мгновенные переводы 24/7
💸 Лимиты: 100 ₸ - 500,000 ₸
🏦 Без комиссии между своими счетами

Доступные способы:
• По номеру телефона
• По номеру карты
• QR-код
• NFC''';

      case 'deposit':
        if (amount > 0) {
          final deposit = _userContext['deposits'][0];
          final monthlyProfit = amount * deposit['rate'] / 12 / 100;
          final annualProfit = amount * deposit['rate'] / 100;
          return '''
🏦 **Депозит ${amount.toStringAsFixed(0)} ₸**

📈 Доходность: ${deposit['rate']}% годовых
💰 Ежемесячно: ~${monthlyProfit.toStringAsFixed(0)} ₸
💵 За год: ~${annualProfit.toStringAsFixed(0)} ₸
📅 Срок: 12 месяцев
🛡️ Страхование вклада''';
        }
        return '''
🏦 **Депозитные программы:**

⭐ **Рахмет** (6 месяцев)
• Ставка: 7.5%
• Минимум: 25,000 ₸
• Пополнение: Да

⭐ **Болашак** (24 месяца)  
• Ставка: 9.0%
• Минимум: 100,000 ₸
• Капитализация

⭐ **Арман** (36 месяцев)
• Ставка: 11.5%
• Минимум: 500,000 ₸
• Премиальное обслуживание''';

      case 'investment':
        // Используем реальные данные инвестиций
        final totalGrowth = _getTotalInvestmentGrowth();
        return '''
📈 **Ваши инвестиции:**

${userInvestments.map((investment) => 
  '🏭 **${investment['name']}**\n• Сумма: ${investment['amount'].toStringAsFixed(0)} ₸\n• Рост: +${investment['growth'].toStringAsFixed(0)} ₸'
).join('\n\n')}

💹 Общий рост портфеля: +${totalGrowth.toStringAsFixed(0)} ₸

💰 Новые инвестиции от 50,000 ₸''';

      case 'payment':
        return '''
📋 **Оплата услуг:**

🔹 **Коммунальные услуги**
• Электричество
• Вода 
• Газ
• Отопление

🔹 **Связь и интернет**
• Tele2, Beeline, Kcell
• Казахтелеком
• Интернет провайдеры

🔹 **Госуслуги**
• Штрафы
• Налоги
• Госпошлины

⚡ Автоплатежи доступны''';

      case 'credit':
        if (amount > 0) {
          final monthlyPayment = (amount * 1.12) / 12;
          return '''
🏠 **Кредит ${amount.toStringAsFixed(0)} ₸**

📅 Ежемесячный платеж: ~${monthlyPayment.toStringAsFixed(0)} ₸
📈 Общая переплата: ${(amount * 0.12).toStringAsFixed(0)} ₸
⏱ Срок: 12 месяцев
💳 Ставка: 12% годовых

📋 Для оформления: паспорт + справка о доходах''';
        }
        return '''
🏠 **Кредитные продукты:**

💳 **Кредитные карты**
• Лимит: до 500,000 ₸
• Ставка: от 24%
• Льготный период: 55 дней

🏠 **Потребительский кредит**  
• Сумма: до 5,000,000 ₸
• Ставка: от 12%
• Срок: до 7 лет

🏡 **Ипотека**
• Ставка: от 8%
• Первый взнос: 20%
• Срок: до 25 лет''';

      case 'currency':
        return '''
💹 **Курсы валют:**

🇺🇸 **USD**: 450 ₸ / 455 ₸
🇪🇺 **EUR**: 490 ₸ / 495 ₸  
🇷🇺 **RUB**: 5.2 ₸ / 5.5 ₸
🇨🇳 **CNY**: 62 ₸ / 65 ₸

🕙 Обновлено: ${_getCurrentTime()}
💱 Конвертация доступна в приложении''';

      case 'history':
        // Используем реальные транзакции
        final transactions = _userContext['lastTransactions'] as List<dynamic>;
        final historyText = transactions.map((t) => 
          '${_getEmojiForTransaction(t['type'])} ${t['type']}: ${t['amount'] > 0 ? '+' : ''}${t['amount'].toStringAsFixed(0)} ₸ (${t['date']})'
        ).join('\n');
        
        return '''
📊 **Последние операции:**

$historyText

🔍 Полная история в разделе "История операций"''';

      case 'contact':
        return '''
📞 **Служба поддержки:**

☎️ Телефон: +7 777 123 4567
💬 WhatsApp: +7 777 123 4567  
📱 Telegram: @janaqbank_support
✉️ Email: info@janaqbank.kz
🌐 Сайт: janaqbank.kz

⏰ Круглосуточная поддержка
🏦 Отделения по всему Казахстану''';

      case 'security':
        return '''
🔒 **Безопасность:**

🚫 Никому не сообщайте PIN/CVV коды
🔔 Включите push-уведомления
📱 Используйте Face ID / отпечаток пальца
⚡ Блокируйте карту при утере через приложение
📞 Немедленно звоните при подозрительных операциях

🛡️ Ваши средства застрахованы''';

      case 'thanks':
        if (sentiment == 'positive') {
          return '😊 **Спасибо за обратную связь!**\n\nРад был помочь! Если возникнут еще вопросы - обращайтесь!\n\n⭐ JanaQ Bank - ваш надежный партнер!';
        }
        return '😊 **Всегда рады помочь!**\n\nСпасибо, что выбрали JanaQ Bank!';

      default:
        return _getSmartDefaultResponse(keywords, sentiment); // Теперь используется
    }
  }

  String _getSmartDefaultResponse(List<String> keywords, String sentiment) {
    // Используем keywords для умного ответа
    if (keywords.contains('счет')) {
      return '💼 Информация о счетах и картах доступна в разделе "Карты". Уточните, что именно вас интересует?';
    }
    
    if (keywords.contains('процент')) {
      return '📊 Актуальные процентные ставки:\n• Депозиты: 7.5%-11.5%\n• Кредиты: от 8%\n• Инвестиции: 12-18%';
    }
    
    if (keywords.contains('лимит')) {
      return '📈 Кредитные лимиты можно увеличить через отделение банка. Требуется справка о доходах.';
    }

    if (keywords.contains('карт')) {
      final userCards = _userContext['cards'] as List<dynamic>;
      final cardsInfo = userCards.map((card) => 
        '${card['name']}: ${card['number']} (${card['balance'].toStringAsFixed(0)} ₸)'
      ).join('\n');
      
      return '💳 **Ваши карты:**\n\n$cardsInfo\n\n⚙️ Управление в разделе "Карты"';
    }

    return '''
🤖 **JanaQ Bank Assistant**

Понял ваш вопрос! Я могу помочь с:

💰 **Финансы**: Баланс, переводы, история операций
🏦 **Накопления**: Депозиты, инвестиции, сбережения  
💳 **Карты**: Управление, лимиты, безопасность
🏠 **Кредиты**: Карты, потребительские, ипотека
📋 **Платежи**: Коммунальные, связь, штрафы

Уточните, пожалуйста, что именно вас интересует?''';
  }

  // Вспомогательные методы
  String _getRandomResponse(List<String> responses) {
    return responses[_random.nextInt(responses.length)];
  }

  double _extractAmount(String message) {
    final regex = RegExp(r'(\d+[.,]?\d*)');
    final match = regex.firstMatch(message);
    if (match != null) {
      return double.tryParse(match.group(1)!.replaceAll(',', '.')) ?? 0;
    }
    return 0;
  }

  List<String> _extractKeywords(String message) {
    final keywords = ['счет', 'карт', 'процент', 'лимит', 'штраф', 'налог', 'ипотек'];
    return keywords.where((keyword) => message.contains(keyword)).toList();
  }

  String _detectUrgency(String message) {
    if (RegExp(r'(срочн|сейчас|немедленно|быстро)').hasMatch(message)) return 'high';
    return 'normal';
  }

  String _detectSentiment(String message) {
    if (RegExp(r'(спасиб|хорош|отличн|супер)').hasMatch(message)) return 'positive';
    if (RegExp(r'(плох|ужасн|кошмар|злюсь)').hasMatch(message)) return 'negative';
    return 'neutral';
  }

  List<String> _getConversationContext() {
    if (_messages.length < 2) return [];
    return _messages.reversed.take(3).map((msg) => msg['text'] as String).toList();
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String _getEmojiForTransaction(String type) {
    switch (type) {
      case 'Пополнение': return '✅';
      case 'Магазин': return '🛒';
      case 'Перевод': return '📤';
      default: return '💳';
    }
  }

  double _getTotalInvestments() {
    final investments = _userContext['investments'] as List<dynamic>;
    return investments.fold<double>(0, (sum, investment) => sum + investment['amount']);
  }

  double _getTotalInvestmentGrowth() {
    final investments = _userContext['investments'] as List<dynamic>;
    return investments.fold<double>(0, (sum, investment) => sum + investment['growth']);
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.smart_toy, color: Colors.green),
              const SizedBox(width: 8),
              const Text('AI Assistant', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.smart_toy, size: 48, color: Colors.green),
                        SizedBox(height: 16),
                        Text('Умный помощник JanaQ Bank'),
                        SizedBox(height: 8),
                        Text('Задайте вопрос о банковских услугах', 
                             style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!message['isUser']) ...[
                              const Icon(Icons.smart_toy, size: 16, color: Colors.green),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: message['isUser'] 
                                      ? Colors.blue.shade100 
                                      : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(message['text'], style: const TextStyle(fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatTime(message['time']),
                                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (message['isUser']) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.person, size: 16, color: Colors.blue),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
          if (_isProcessing)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.smart_toy, size: 16, color: Colors.green),
                  SizedBox(width: 8),
                  Text('AI помощник думает...', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageCtrl,
                  decoration: InputDecoration(
                    hintText: 'Задайте вопрос о банковских услугах...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: Colors.green.shade700,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}