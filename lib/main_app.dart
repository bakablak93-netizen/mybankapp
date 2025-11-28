import 'package:flutter/material.dart';
import 'transfer_new_page.dart';
import 'payments_page.dart';
import 'history_page.dart';
import 'ai_chat.dart';
import 'investments_page.dart';
import 'balance_details_page.dart';
import 'cards_page.dart';
import 'settings_page.dart';
import 'budget_page.dart';
import 'goals_page.dart';
import 'credits_page.dart';
import 'government_services_page.dart';
import 'bank_deposits_screen.dart';
import 'cards_creation_screen.dart';

class MainApp extends StatefulWidget {
  final String Function(String) t;
  final String lang;
  final void Function(String) changeLang;
  final double balance;
  final double deposit;
  final List<String> history;
  final bool Function(String, double) doTransfer;
  final VoidCallback logout;
  final bool balanceVisible;
  final VoidCallback toggleBalance;
  final List<Map<String, dynamic>> transferHistory;
  final Function(Map<String, dynamic>) onAddToHistory;
  final List<Map<String, dynamic>> userDeposits;
  final List<Map<String, dynamic>> userInvestments;
  final List<Map<String, dynamic>> userCredits;
  final Function(Map<String, dynamic>) onAddDeposit;
  final Function(Map<String, dynamic>, double) onAddInvestment;
  final String? userFullName;
  final String? userPhone;
  final String? userLogin;

  const MainApp({
    super.key,
    required this.t,
    required this.lang,
    required this.changeLang,
    required this.balance,
    required this.deposit,
    required this.history,
    required this.doTransfer,
    required this.logout,
    required this.balanceVisible,
    required this.toggleBalance,
    required this.transferHistory,
    required this.onAddToHistory,
    required this.userDeposits,
    required this.userInvestments,
    required this.userCredits,
    required this.onAddDeposit,
    required this.onAddInvestment,
    this.userFullName,
    this.userPhone,
    this.userLogin,
  });

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with TickerProviderStateMixin {
  int _selectedIndex = 1;
  late TabController _tabController;
  String _selectedCard = 'Основная карта •••• 1234';

  bool _notificationsEnabled = true;
  bool _biometricEnabled = false;
  List<Map<String, dynamic>> _recentTransactions = [];
  Map<String, double> _monthlySpending = {};

  // Синяя цветовая схема с градиентами
  final Color _primaryBlue = const Color(0xFF2196F3);
  final Color _darkBlue = const Color(0xFF1976D2);
  final Color _lightBlue = const Color(0xFFBBDEFB);
  final Color _backgroundColor = const Color(0xFFF5F9FF);
  final Color _textColor = const Color(0xFF2D3748);
  final Color _cardColor = Colors.white;

  final LinearGradient _blueGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
  );

  final LinearGradient _lightBlueGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
  );

  final List<Map<String, dynamic>> _exchangeRates = [
    {
      'currency': 'USD',
      'name': 'Доллар США',
      'buy': 450.0,
      'sell': 452.5,
      'icon': Icons.attach_money,
      'change': '+0.5%',
    },
    {
      'currency': 'EUR', 
      'name': 'Евро',
      'buy': 490.0,
      'sell': 492.5,
      'icon': Icons.euro,
      'change': '+0.3%',
    },
    {
      'currency': 'RUB',
      'name': 'Российский рубль',
      'buy': 5.0,
      'sell': 5.2,
      'icon': Icons.currency_ruble,
      'change': '+0.1%',
    },
    {
      'currency': 'GBP',
      'name': 'Фунт стерлингов',
      'buy': 520.0,
      'sell': 525.0,
      'icon': Icons.currency_pound,
      'change': '+0.4%',
    },
    {
      'currency': 'CNY',
      'name': 'Китайский юань',
      'buy': 62.0,
      'sell': 63.5,
      'icon': Icons.currency_yuan,
      'change': '+0.2%',
    },
    {
      'currency': 'JPY',
      'name': 'Японская йена',
      'buy': 3.2,
      'sell': 3.3,
      'icon': Icons.currency_yen,
      'change': '+0.1%',
    },
    {
      'currency': 'KZT',
      'name': 'Казахстанский тенге',
      'buy': 1.0,
      'sell': 1.0,
      'icon': Icons.currency_exchange,
      'change': '0.0%',
    },
  ];

  final List<Map<String, dynamic>> _ads = [
    {
      'title': 'Сберегательный депозит',
      'description': 'Ставка до 12% годовых',
      'icon': Icons.savings,
      'color': Colors.blue.shade700,
      'actionType': 'deposits',
    },
    {
      'title': 'Потребительский кредит', 
      'description': 'Ставка от 15.9%',
      'icon': Icons.shopping_cart,
      'color': Colors.blue.shade600,
      'actionType': 'credits',
    },
    {
      'title': 'Инвестиции',
      'description': 'Высокая доходность',
      'icon': Icons.trending_up,
      'color': Colors.blue.shade800,
      'actionType': 'investments',
    },
  ];

  // Добавляем список карт пользователя
  List<Map<String, dynamic>> userCards = [
    {
      'id': '1',
      'title': 'Travel Card',
      'type': 'travel',
      'cardNumber': '1234 5678 9012 3456',
      'balance': 0.0,
      'gradient': [
        Color(0xFFFFD700),
        Color(0xFFFFEC8B),
        Color(0xFFFFFF00),
      ],
      'createdDate': DateTime.now(),
      'currency': '₸',
      'status': 'active',
    },
    {
      'id': '2', 
      'title': 'Dragon Card',
      'type': 'dragon',
      'cardNumber': '5678 1234 9012 3456',
      'balance': 0.0,
      'gradient': [
        Color(0xFF000000),
        Color(0xFF2F4F4F),
        Color(0xFF696969),
      ],
      'createdDate': DateTime.now(),
      'currency': '₸',
      'status': 'active',
    },
  ];

  int _currentAdIndex = 0;
  late AnimationController _adAnimationController;
  late Animation<double> _adFadeAnimation;
  late Animation<Offset> _adSlideAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    _adAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _adFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _adAnimationController,
      curve: Curves.easeIn,
    ));
    
    _adSlideAnimation = Tween<Offset>(
      begin: const Offset(0.5, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _adAnimationController,
      curve: Curves.easeOut,
    ));
    
    _initializeData();
    _startAdRotation();
  }

  void _startAdRotation() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        _adAnimationController.reverse().then((_) {
          setState(() {
            _currentAdIndex = (_currentAdIndex + 1) % _ads.length;
          });
          _adAnimationController.forward();
        });
        _startAdRotation();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _adAnimationController.dispose();
    super.dispose();
  }

  void _initializeData() {
    _recentTransactions = widget.transferHistory.take(3).map((transfer) {
      return {
        'title': transfer['description'] ?? transfer['type'] ?? 'Операция',
        'amount': -(transfer['amount'] ?? 0.0),
        'date': transfer['date'] ?? DateTime.now(),
        'icon': _getTransactionIcon(transfer['type']),
        'color': _getTransactionColor(transfer['type']),
      };
    }).toList();

    if (_recentTransactions.length < 3) {
      _recentTransactions.addAll([
        {
          'title': 'Перевод маме',
          'amount': -2000.0,
          'date': DateTime.now().subtract(const Duration(hours: 2)),
          'icon': Icons.send,
          'color': _primaryBlue,
        },
        {
          'title': 'Оплата интернета',
          'amount': -5000.0,
          'date': DateTime.now().subtract(const Duration(days: 1)),
          'icon': Icons.wifi,
          'color': Colors.orange,
        },
      ].take(3 - _recentTransactions.length));
    }

    _monthlySpending = {
      'Продукты': 25000.0,
      'Транспорт': 15000.0,
      'Развлечения': 8000.0,
      'Коммунальные': 12000.0,
    };
    
    _adAnimationController.forward();
  }

  IconData _getTransactionIcon(String? type) {
    switch (type) {
      case 'Перевод':
        return Icons.send;
      case 'Инвестиция':
        return Icons.trending_up;
      case 'Депозит':
        return Icons.savings;
      case 'Платеж':
        return Icons.payment;
      default:
        return Icons.money;
    }
  }

  Color _getTransactionColor(String? type) {
    switch (type) {
      case 'Перевод':
        return _primaryBlue;
      case 'Инвестиция':
        return Colors.orange;
      case 'Депозит':
        return Colors.purple;
      case 'Платеж':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _handleAdAction(String actionType) {
    switch (actionType) {
      case 'credits':
        _showCreditsPage();
        break;
      case 'investments':
        _showInvestmentsPage();
        break;
      case 'deposits':
        _showDepositsPage();
        break;
      case 'cards':
        _showCardsCreation();
        break;
      default:
        _showBalanceDetails();
    }
  }

  double get _currentCardBalance {
    switch (_selectedCard) {
      case 'Основная карта •••• 1234':
        return widget.balance * 0.7;
      case 'Кредитная карта •••• 5678':
        return widget.balance * 0.3;
      default:
        return widget.balance * 0.7;
    }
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
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: _lightBlueGradient,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Выберите карту',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
              ),
              const SizedBox(height: 16),
              ...availableCards.map((card) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 2,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: _blueGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.credit_card, color: Colors.white, size: 20),
                  ),
                  title: Text(card, style: TextStyle(color: _textColor)),
                  subtitle: Text('${_getCardBalance(card).toStringAsFixed(0)} ₸', style: TextStyle(color: Colors.grey)),
                  trailing: _selectedCard == card 
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedCard = card;
                    });
                    Navigator.pop(context);
                  },
                ),
              )).toList(),
            ],
          ),
        ),
      ),
    );
  }

  double _getCardBalance(String card) {
    switch (card) {
      case 'Основная карта •••• 1234':
        return widget.balance * 0.7;
      case 'Кредитная карта •••• 5678':
        return widget.balance * 0.3;
      default:
        return widget.balance * 0.7;
    }
  }

  // === НАВИГАЦИОННЫЕ МЕТОДЫ ===
  // Добавьте этот метод в класс _MainAppState после других методов

void _showAllTransactions() {
  Navigator.push(context, MaterialPageRoute(
    builder: (context) => Scaffold(
      appBar: AppBar(
        title: const Text('Все транзакции'),
        backgroundColor: _darkBlue,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _recentTransactions.length,
        itemBuilder: (context, index) {
          final transaction = _recentTransactions[index];
          return _buildTransactionItem(transaction);
        },
      ),
    ),
  ));
}

  void _showTransfer() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => TransferNewPage(
      t: widget.t, 
      doTransfer: widget.doTransfer,
      balance: widget.balance,
      transferHistory: widget.transferHistory,
      onAddToHistory: widget.onAddToHistory,
    )
  ));

  void _showDepositsPage() {
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => BankDepositsScreen(
        t: widget.t,
        onAddToHistory: widget.onAddToHistory,
        userDeposits: widget.userDeposits,
        onAddDeposit: widget.onAddDeposit,
      )
    ));
  }

  void _showCardsCreation() {
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => CardsCreationScreen(
        t: widget.t,
        onAddToHistory: widget.onAddToHistory,
        onAddCard: _addNewCard,
      )
    ));
  }

  void _addNewCard(Map<String, dynamic> newCard) {
    setState(() {
      userCards.add(newCard);
    });
  }

  void _showInvestmentsPage() {
    try {
      Navigator.push(context, MaterialPageRoute(
        builder: (context) => InvestmentsPage(
          t: widget.t,
          onAddToHistory: widget.onAddToHistory,
          balance: widget.balance,
          userInvestments: widget.userInvestments,
          onAddInvestment: widget.onAddInvestment,
        )
      ));
    } catch (e) {
      print('Ошибка при открытии инвестиций: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Инвестиции временно недоступны'),
          backgroundColor: _primaryBlue,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      );
    }
  }

  void _showBudget() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => BudgetPage(
      monthlySpending: _monthlySpending,
      onAddToHistory: widget.onAddToHistory,
    )
  ));

  void _showGoals() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => GoalsPage(
      balance: widget.balance,
      onAddToHistory: widget.onAddToHistory,
    )
  ));

  void _showCreditsPage() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => CreditsPage(
      t: widget.t,
      onAddToHistory: widget.onAddToHistory,
    )
  ));

  void _showGovernmentServices() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => GovernmentServicesPage(
      t: widget.t,
      onAddToHistory: widget.onAddToHistory,
    )
  ));

  void _showPayments() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => PaymentsPage(
      t: widget.t,
      onAddToHistory: widget.onAddToHistory,
    )
  ));
  
  void _showHistory() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => HistoryPage(
      t: widget.t, 
      history: widget.history,
      transferHistory: widget.transferHistory,
    )
  ));
  
  void _showPersonalInfo() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => _buildSimplePage('Личная информация', _buildPersonalInfoContent())
  ));
  
  void _showCardsPage() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => CardsPage(
      t: widget.t, 
      balance: widget.balance,
      onAddToHistory: widget.onAddToHistory,
    )
  ));
  
  void _showSecurity() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => _buildSimplePage('Безопасность', _buildSecurityContent())
  ));

  void _showSettings() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => SettingsPage(
      t: widget.t,
      currentLanguage: widget.lang,
      onChangeLanguage: widget.changeLang,
      notificationsEnabled: _notificationsEnabled,
      onToggleNotifications: (value) {
        setState(() {
          _notificationsEnabled = value;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(value ? 'Уведомления включены' : 'Уведомления выключены'),
            backgroundColor: _primaryBlue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        );
      },
      biometricEnabled: _biometricEnabled,
      onToggleBiometric: (value) {
        setState(() {
          _biometricEnabled = value;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(value ? 'Биометрия включена' : 'Биометрия выключена'),
            backgroundColor: _primaryBlue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        );
      },
    )
  ));
  
  void _showAiChat() => showModalBottomSheet(
    context: context, 
    builder: (context) => AiChatPage(t: widget.t),
    isScrollControlled: true,
  );
  
  void _showBalanceDetails() => Navigator.push(context, MaterialPageRoute(
    builder: (context) => BalanceDetailsPage(
      t: widget.t,
      balance: widget.balance,
      deposit: widget.deposit,
      onAddToHistory: widget.onAddToHistory,
      userDeposits: widget.userDeposits,
      userInvestments: widget.userInvestments,
      userCredits: widget.userCredits,
      onAddDeposit: widget.onAddDeposit,
      userCards: userCards,
      onAddCard: _addNewCard,
    )
  ));

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: _lightBlueGradient,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Подтверждение выхода',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
              ),
              const SizedBox(height: 16),
              const Text('Вы уверены, что хотите выйти?'),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Отмена', style: TextStyle(color: Colors.black87)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () { 
                        Navigator.pop(context); 
                        widget.logout(); 
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Выйти', style: TextStyle(color: Colors.white)),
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

  // === ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ ===

  Widget _buildSimplePage(String title, Widget content) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: _darkBlue,
        foregroundColor: Colors.white,
      ),
      body: content,
    );
  }

  Widget _buildPersonalInfoContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Основная информация',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
                ),
                const SizedBox(height: 16),
                _buildInfoRow('ФИО', widget.userFullName ?? 'Дуйсеенбек Багдаулет Русланулы'),
                _buildInfoRow('Телефон', '+7 ${widget.userPhone ?? '7051982282'}'),
                _buildInfoRow('Email', 'bakablak99@gmail.com'),
                _buildInfoRow('Дата рождения', '01.01.1990'),
                _buildInfoRow('Гражданство', 'Казахстан'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Документы',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
                ),
                const SizedBox(height: 16),
                _buildInfoRow('ИИН', '123456789012'),
                _buildInfoRow('Номер паспорта', 'N1234567'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecurityContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 4,
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.lock, color: _primaryBlue),
                title: Text('Смена пароля', style: TextStyle(color: _textColor)),
                subtitle: const Text('Последнее изменение: 15.01.2024'),
                trailing: Icon(Icons.arrow_forward_ios, color: _primaryBlue),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Функция смены пароля'),
                      backgroundColor: _primaryBlue,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.fingerprint, color: _primaryBlue),
                title: Text('Биометрическая аутентификация', style: TextStyle(color: _textColor)),
                subtitle: Text(_biometricEnabled ? 'Включена' : 'Отключена'),
                trailing: Switch(
                  value: _biometricEnabled,
                  onChanged: (value) {
                    setState(() {
                      _biometricEnabled = value;
                    });
                  },
                  activeColor: _primaryBlue,
                ),
              ),
              ListTile(
                leading: Icon(Icons.notifications, color: _primaryBlue),
                title: Text('Уведомления о безопасности', style: TextStyle(color: _textColor)),
                subtitle: const Text('Включены'),
                trailing: Icon(Icons.arrow_forward_ios, color: _primaryBlue),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Text(
          '$label:',
          style: TextStyle(fontWeight: FontWeight.bold, color: _textColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(color: _textColor),
          ),
        ),
      ],
    ),
  );
}

void _showSupport() {
  showDialog(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: _lightBlueGradient,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Служба поддержки',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
            ),
            const SizedBox(height: 16),
            const Text('Круглосуточная поддержка клиентов'),
            const SizedBox(height: 12),
            _buildSupportInfo('📞 Телефон', '+7 705 198 22 82'),
            _buildSupportInfo('✉️ Email', 'support@bcc.kz'),
            _buildSupportInfo('💬 WhatsApp', '+7 777 123 4567'),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _darkBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Закрыть', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildSupportInfo(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Text('$label:', style: TextStyle(fontWeight: FontWeight.bold, color: _textColor)),
        const SizedBox(width: 8),
        Text(value, style: TextStyle(color: _textColor)),
      ],
    ),
  );
}
  // === ОСНОВНЫЕ СТРАНИЦЫ ===

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0: return _buildQrPage();
      case 1: return _buildHomePage();
      case 2: return _buildHistoryPage();
      case 3: return _buildProfilePage();
      default: return _buildHomePage();
    }
  }

  Widget _buildQrPage() {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(widget.t('transfer'), style: TextStyle(color: Colors.white)),
        backgroundColor: _darkBlue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: _lightBlueGradient,
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: _primaryBlue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Наведите камеру на QR-код для быстрого перевода',
                    style: TextStyle(color: _darkBlue),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 250, 
                    height: 250,
                    decoration: BoxDecoration(
                      gradient: _lightBlueGradient,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryBlue.withOpacity(0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(Icons.qr_code, size: 100, color: _darkBlue),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'QR-код для перевода',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
                  ),
                  const SizedBox(height: 10),
                  Text('Наведите камеру на QR-код получателя', style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Функция сканирования QR-кода в разработке'),
                            backgroundColor: _primaryBlue,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _darkBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt),
                          SizedBox(width: 8),
                          Text('Сканировать'),
                        ],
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

  Widget _buildHomePage() {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('BCC bank', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: _darkBlue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: _showNotifications,
          ),
          PopupMenuButton<String>(
            onSelected: widget.changeLang,
            icon: const Icon(Icons.language),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'ru', child: Text('Русский')),
              const PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
        ],
      ),
      body: _buildHomeContent(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryBlue,
        onPressed: _showAiChat,
        child: const Icon(Icons.smart_toy, color: Colors.white),
      ),
    );
  }

  Widget _buildHomeContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildAnimatedAdBanner(),
        _buildBalanceCard(),
        const SizedBox(height: 24),
        _buildMainFunctionsSection(),
        const SizedBox(height: 24),
        _buildRecentTransactionsSection(),
        const SizedBox(height: 24),
        _buildExchangeRatesSection(),
        const SizedBox(height: 16),
        _buildSupportButton(),
      ],
    );
  }

  Widget _buildAnimatedAdBanner() {
    final ad = _ads[_currentAdIndex];
    
    return GestureDetector(
      onTap: () => _handleAdAction(ad['actionType'] as String),
      child: SlideTransition(
        position: _adSlideAnimation,
        child: FadeTransition(
          opacity: _adFadeAnimation,
          child: Container(
            height: 120,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  (ad['color'] as Color).withOpacity(0.8),
                  (ad['color'] as Color),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: _darkBlue.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 20,
                  top: 0,
                  bottom: 0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(ad['icon'] as IconData, size: 40, color: Colors.white),
                      const SizedBox(height: 8),
                      Text(
                        ad['title'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ad['description'] as String,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return GestureDetector(
      onTap: _showBalanceDetails,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: _blueGradient,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: _darkBlue.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedCard.split(' ').first,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.balanceVisible ? 
                      '${_currentCardBalance.toStringAsFixed(0)} ₸' : '••••• ₸',
                    style: const TextStyle(
                      color: Colors.white, 
                      fontSize: 32, 
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _showCardSelectionDialog,
                    child: Row(
                      children: [
                        Text(
                          _selectedCard,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const Icon(Icons.arrow_drop_down, color: Colors.white70),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: Icon(
                    widget.balanceVisible ? Icons.visibility_off : Icons.visibility, 
                    color: Colors.white,
                  ),
                  onPressed: widget.toggleBalance,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Активен',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildExchangeRatesSection() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Курсы валют',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 300,
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _exchangeRates.length,
                itemBuilder: (context, index) {
                  final rate = _exchangeRates[index];
                  return _buildExchangeRateRow(
                    rate['currency'] as String,
                    rate['name'] as String,
                    rate['buy'] as double,
                    rate['sell'] as double,
                    rate['icon'] as IconData,
                    rate['change'] as String,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExchangeRateRow(String currency, String name, double buy, double sell, IconData icon, String change) {
    final isPositive = change.contains('+');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _lightBlue,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _darkBlue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(currency, style: TextStyle(fontWeight: FontWeight.bold, color: _textColor)),
                Text(name, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Покупка', style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text('$buy ₸', style: TextStyle(fontWeight: FontWeight.bold, color: _textColor)),
            ],
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Продажа', style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text('$sell ₸', style: TextStyle(fontWeight: FontWeight.bold, color: _textColor)),
            ],
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isPositive ? Colors.green.shade100 : Colors.red.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              change,
              style: TextStyle(
                color: isPositive ? Colors.green.shade800 : Colors.red.shade800,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // === ГЛАВНАЯ ПАНЕЛЬ ФУНКЦИЙ ===

  Widget _buildMainFunctionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Функции', 
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue)
        ),
        const SizedBox(height: 12),
        
        // Первый ряд кнопок
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildFunctionButton(widget.t('transfer'), Icons.send, _showTransfer),
            _buildFunctionButton(widget.t('payments'), Icons.payment, _showPayments),
            _buildFunctionButton('Кредиты', Icons.credit_card, _showCreditsPage),
            _buildFunctionButton('Депозиты', Icons.savings, _showDepositsPage),
          ],
        ),
        const SizedBox(height: 12),
        
        // Второй ряд кнопок
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildFunctionButtonWithCustomText(widget.t('invest'), Icons.trending_up, _showInvestmentsPage, fontSize: 10),
            _buildFunctionButton('Бюджет', Icons.pie_chart, _showBudget),
            _buildFunctionButton('Госуслуги', Icons.account_balance, _showGovernmentServices),
            _buildFunctionButton('Карты', Icons.credit_card, _showCardsCreation),
          ],
        ),
      ],
    );
  }

  Widget _buildFunctionButton(String label, IconData icon, VoidCallback onTap) {
    return Container(
      width: 78,
      height: 88,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: _lightBlue),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _lightBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: _darkBlue, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label, 
                textAlign: TextAlign.center, 
                style: TextStyle(
                  fontSize: 11, 
                  fontWeight: FontWeight.w500, 
                  color: _textColor,
                  height: 1.15,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFunctionButtonWithCustomText(String label, IconData icon, VoidCallback onTap, {double fontSize = 11}) {
    return Container(
      width: 78,
      height: 88,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: _lightBlue),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _lightBlue,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: _darkBlue, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label, 
                textAlign: TextAlign.center, 
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500, 
                  color: _textColor,
                  height: 1.15,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTransactionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Недавние транзакции', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue)),
            TextButton(
              onPressed: _showAllTransactions,
              child: Text('Все', style: TextStyle(color: _primaryBlue)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._recentTransactions.take(3).map((transaction) => 
          Column(
            children: [
              _buildTransactionItem(transaction),
              const SizedBox(height: 8),
            ],
          )
        ),
      ],
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction) {
    final isPositive = (transaction['amount'] as double) > 0;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: transaction['color'] as Color,
            shape: BoxShape.circle,
          ),
          child: Icon(transaction['icon'] as IconData, color: Colors.white, size: 20),
        ),
        title: Text(transaction['title'] as String, style: TextStyle(color: _textColor)),
        subtitle: Text(_formatDate(transaction['date'] as DateTime)),
        trailing: Text(
          '${isPositive ? '+' : ''}${transaction['amount'].toStringAsFixed(0)} ₸',
          style: TextStyle(
            color: isPositive ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSupportButton() {
    return ElevatedButton.icon(
      onPressed: _showSupport,
      style: ElevatedButton.styleFrom(
        backgroundColor: _primaryBlue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        elevation: 4,
      ),
      icon: const Icon(Icons.support_agent),
      label: const Text('Служба поддержки', style: TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  String _formatDate(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.inMinutes < 60) return '${difference.inMinutes} мин. назад';
    if (difference.inHours < 24) return '${difference.inHours} ч. назад';
    return '${difference.inDays} дн. назад';
  }

  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: _lightBlueGradient,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Уведомления',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _darkBlue),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    _buildNotificationItem('Новое предложение', 'Только сегодня!', Icons.savings),
                    _buildNotificationItem('Перевод выполнен', 'Перевод успешно завершен', Icons.check_circle),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _darkBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Закрыть', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationItem(String title, String subtitle, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: _primaryBlue),
        title: Text(title, style: TextStyle(color: _textColor)),
        subtitle: Text(subtitle),
      ),
    );
  }

  Widget _buildProfilePage() {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(widget.t('profile'), style: TextStyle(color: Colors.white)),
        backgroundColor: _darkBlue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 50,
            backgroundColor: _lightBlue,
            child: Icon(Icons.person, size: 50, color: _darkBlue),
          ),
          const SizedBox(height: 10),
          Text(
            widget.userFullName ?? 'Дуйсеенбек Багдаулет Русланулы',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textColor),
          ),
          const SizedBox(height: 4),
          Text(
            '+7 ${widget.userPhone ?? '7051982282'}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 30),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            elevation: 4,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.settings, color: _primaryBlue),
                  title: Text('Настройки', style: TextStyle(color: _textColor)),
                  onTap: _showSettings,
                ),
                ListTile(
                  leading: Icon(Icons.credit_card, color: _primaryBlue),
                  title: Text('Карты и счета', style: TextStyle(color: _textColor)),
                  onTap: _showCardsPage,
                ),
                ListTile(
                  leading: Icon(Icons.security, color: _primaryBlue),
                  title: Text('Безопасность', style: TextStyle(color: _textColor)),
                  onTap: _showSecurity,
                ),
                ListTile(
                  leading: Icon(Icons.person, color: _primaryBlue),
                  title: Text('Личная информация', style: TextStyle(color: _textColor)),
                  onTap: _showPersonalInfo,
                ),
              ],
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            elevation: 4,
            child: ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text(widget.t('logout'), style: TextStyle(color: Colors.red)),
              onTap: _confirmLogout,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryPage() {
    return HistoryPage(
      t: widget.t, 
      history: widget.history,
      transferHistory: widget.transferHistory,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: _buildBody(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            backgroundColor: Colors.white,
            selectedItemColor: _primaryBlue,
            unselectedItemColor: Colors.grey.shade600,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.qr_code),
                label: 'QR',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Главная',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history),
                label: 'История',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Профиль',
              ),
            ],
          ),
        ),
      ),
    );
  } 
}