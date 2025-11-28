import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'main_app.dart';

class JanaQApp extends StatefulWidget {
  const JanaQApp({super.key});

  @override
  State<JanaQApp> createState() => _JanaQAppState();
}

class _JanaQAppState extends State<JanaQApp> {
  String _lang = 'ru';
  String? userLogin;
  String? userPassword;
  String? userFullName;
  String? userPhone;
  double balance = 125400.0;
  double deposit = 50000.0;
  List<String> history = [];
  bool _balanceVisible = false;

  // ДОБАВЛЕНО: Глобальная история всех операций
  List<Map<String, dynamic>> transferHistory = [];
  
  // ДОБАВЛЕНО: Глобальные списки депозитов и инвестиций
  List<Map<String, dynamic>> userDeposits = [];
  List<Map<String, dynamic>> userInvestments = [];
  List<Map<String, dynamic>> userCredits = []; // ДОБАВЛЕНО: Кредиты

  Map<String, Map<String, String>> texts = {
    'ru': {
      'appTitle': 'JanaQ Банк', 'login': 'Логин', 'pin': 'PIN (4 цифры)', 
      'loginBtn': 'Войти', 'registerBtn': 'Зарегистрироваться', 'balance': 'Ваш баланс',
      'transfer': 'Перевод', 'payments': 'Платежи', 'history': 'История',
      'deposits': 'Депозиты', 'invest': 'Инвестиции', 'credits': 'Кредиты',
      'profile': 'Профиль', 'logout': 'Выйти', 'send': 'Отправить', 'ai': 'AI Помощник',
    },
    'en': {
      'appTitle': 'JanaQ Bank', 'login': 'Login', 'pin': 'PIN (4 digits)',
      'loginBtn': 'Login', 'registerBtn': 'Register', 'balance': 'Your balance',
      'transfer': 'Transfer', 'payments': 'Payments', 'history': 'History',
      'deposits': 'Deposits', 'invest': 'Investments', 'credits': 'Credits',
      'profile': 'Profile', 'logout': 'Log out', 'send': 'Send', 'ai': 'AI Assistant',
    }
  };

  String t(String key) => texts[_lang]?[key] ?? key;

  void changeLang(String newLang) => setState(() => _lang = newLang);
  void toggleBalance() => setState(() => _balanceVisible = !_balanceVisible);

  // ДОБАВЛЕНО: Загрузка данных при инициализации
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // УЛУЧШЕНО: Загрузка данных из SharedPreferences
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    
    setState(() {
      userLogin = prefs.getString('userLogin');
      userPassword = prefs.getString('userPassword');
      userFullName = prefs.getString('userFullName');
      userPhone = prefs.getString('userPhone');
      balance = prefs.getDouble('balance') ?? 125400.0;
      deposit = prefs.getDouble('deposit') ?? 50000.0;
      _balanceVisible = prefs.getBool('balanceVisible') ?? false;
      _lang = prefs.getString('language') ?? 'ru';
      
      // Загрузка истории
      final historyList = prefs.getStringList('history');
      history = historyList ?? ['Пополнение: +3000 ₸', 'Магазин: -540 ₸', 'Перевод маме: -2000 ₸'];
      
      // Загрузка истории переводов
      final transferHistoryJson = prefs.getString('transferHistory');
      if (transferHistoryJson != null && transferHistoryJson.isNotEmpty) {
        try {
          final List<dynamic> transferList = transferHistoryJson.split('|||').map((item) {
            if (item.isEmpty) return {};
            final Map<String, dynamic> transfer = {};
            final pairs = item.split(';;;');
            for (final pair in pairs) {
              final keyValue = pair.split(':::');
              if (keyValue.length == 2) {
                String key = keyValue[0];
                String value = keyValue[1];
                
                // Парсим специальные типы данных
                if (key == 'amount' && double.tryParse(value) != null) {
                  transfer[key] = double.parse(value);
                } else if (key == 'date' && value != 'null') {
                  try {
                    transfer[key] = DateTime.parse(value);
                  } catch (e) {
                    transfer[key] = DateTime.now();
                  }
                } else {
                  transfer[key] = value;
                }
              }
            }
            return transfer;
          }).toList();
          transferHistory = List<Map<String, dynamic>>.from(transferList.where((item) => item.isNotEmpty));
        } catch (e) {
          print('Error loading transfer history: $e');
          transferHistory = [];
        }
      } else {
        transferHistory = [];
      }
      
      // Загрузка депозитов
      final depositsJson = prefs.getString('userDeposits');
      if (depositsJson != null && depositsJson.isNotEmpty) {
        try {
          final List<dynamic> depositsList = depositsJson.split('|||').map((item) {
            if (item.isEmpty) return {};
            final Map<String, dynamic> deposit = {};
            final pairs = item.split(';;;');
            for (final pair in pairs) {
              final keyValue = pair.split(':::');
              if (keyValue.length == 2) {
                String key = keyValue[0];
                String value = keyValue[1];
                
                // Парсим числовые значения
                if ((key == 'currentAmount' || key == 'profit') && double.tryParse(value) != null) {
                  deposit[key] = double.parse(value);
                } else {
                  deposit[key] = value;
                }
              }
            }
            return deposit;
          }).toList();
          userDeposits = List<Map<String, dynamic>>.from(depositsList.where((item) => item.isNotEmpty));
        } catch (e) {
          print('Error loading deposits: $e');
          userDeposits = _getDefaultDeposits();
        }
      } else {
        userDeposits = _getDefaultDeposits();
      }
      
      // Загрузка инвестиций
      final investmentsJson = prefs.getString('userInvestments');
      if (investmentsJson != null && investmentsJson.isNotEmpty) {
        try {
          final List<dynamic> investmentsList = investmentsJson.split('|||').map((item) {
            if (item.isEmpty) return {};
            final Map<String, dynamic> investment = {};
            final pairs = item.split(';;;');
            for (final pair in pairs) {
              final keyValue = pair.split(':::');
              if (keyValue.length == 2) {
                String key = keyValue[0];
                String value = keyValue[1];
                
                // Парсим числовые значения
                if ((key == 'currentAmount' || key == 'growth' || key == 'minAmount') && double.tryParse(value) != null) {
                  investment[key] = double.parse(value);
                } else if (key == 'icon') {
                  // Парсим иконки
                  switch (value) {
                    case 'Icons.diamond': investment[key] = Icons.diamond;
                    case 'Icons.phone_iphone': investment[key] = Icons.phone_iphone;
                    default: investment[key] = Icons.trending_up;
                  }
                } else if (key == 'color') {
                  // Парсим цвета
                  investment[key] = _parseColorFromString(value);
                } else {
                  investment[key] = value;
                }
              }
            }
            return investment;
          }).toList();
          userInvestments = List<Map<String, dynamic>>.from(investmentsList.where((item) => item.isNotEmpty));
        } catch (e) {
          print('Error loading investments: $e');
          userInvestments = _getDefaultInvestments();
        }
      } else {
        userInvestments = _getDefaultInvestments();
      }

      // Загрузка кредитов
      final creditsJson = prefs.getString('userCredits');
      if (creditsJson != null && creditsJson.isNotEmpty) {
        try {
          final List<dynamic> creditsList = creditsJson.split('|||').map((item) {
            if (item.isEmpty) return {};
            final Map<String, dynamic> credit = {};
            final pairs = item.split(';;;');
            for (final pair in pairs) {
              final keyValue = pair.split(':::');
              if (keyValue.length == 2) {
                String key = keyValue[0];
                String value = keyValue[1];
                
                // Парсим числовые значения
                if ((key == 'amount' || key == 'remaining' || key == 'nextPayment') && double.tryParse(value) != null) {
                  credit[key] = double.parse(value);
                } else {
                  credit[key] = value;
                }
              }
            }
            return credit;
          }).toList();
          userCredits = List<Map<String, dynamic>>.from(creditsList.where((item) => item.isNotEmpty));
        } catch (e) {
          print('Error loading credits: $e');
          userCredits = _getDefaultCredits();
        }
      } else {
        userCredits = _getDefaultCredits();
      }
    });
  }

  // ДОБАВЛЕНО: Метод для парсинга цвета из строки
  Color _parseColorFromString(String colorString) {
    switch (colorString) {
      case 'Colors.blue.shade700': return Colors.blue.shade700;
      case 'Colors.green.shade700': return Colors.green.shade700;
      case 'Colors.orange.shade700': return Colors.orange.shade700;
      case 'Colors.purple.shade700': return Colors.purple.shade700;
      default: return Colors.blue.shade700;
    }
  }

  // ДОБАВЛЕНО: Метод для преобразования цвета в строку
  String _colorToString(Color color) {
    if (color == Colors.blue.shade700) return 'Colors.blue.shade700';
    if (color == Colors.green.shade700) return 'Colors.green.shade700';
    if (color == Colors.orange.shade700) return 'Colors.orange.shade700';
    if (color == Colors.purple.shade700) return 'Colors.purple.shade700';
    return 'Colors.blue.shade700';
  }

  // УЛУЧШЕНО: Сохранение данных в SharedPreferences
  Future<void> _saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    
    if (userPassword != null) {
      await prefs.setString('userLogin', userLogin ?? '');
      await prefs.setString('userPassword', userPassword!);
      await prefs.setString('userFullName', userFullName ?? '');
      await prefs.setString('userPhone', userPhone ?? '');
      await prefs.setDouble('balance', balance);
      await prefs.setDouble('deposit', deposit);
      await prefs.setBool('balanceVisible', _balanceVisible);
      await prefs.setString('language', _lang);
      await prefs.setStringList('history', history);
      
      // Сохранение истории переводов
      final transferHistoryJson = transferHistory.map((transfer) {
        return transfer.entries.map((entry) {
          if (entry.value is DateTime) {
            return '${entry.key}:::${(entry.value as DateTime).toIso8601String()}';
          }
          return '${entry.key}:::${entry.value}';
        }).join(';;;');
      }).join('|||');
      await prefs.setString('transferHistory', transferHistoryJson);
      
      // Сохранение депозитов
      final depositsJson = userDeposits.map((deposit) {
        return deposit.entries.map((entry) => '${entry.key}:::${entry.value}').join(';;;');
      }).join('|||');
      await prefs.setString('userDeposits', depositsJson);
      
      // Сохранение инвестиций
      final investmentsJson = userInvestments.map((investment) {
        return investment.entries.map((entry) {
          if (entry.value is IconData) {
            return '${entry.key}:::${entry.value == Icons.diamond ? 'Icons.diamond' : 'Icons.phone_iphone'}';
          } else if (entry.value is Color) {
            return '${entry.key}:::${_colorToString(entry.value as Color)}';
          }
          return '${entry.key}:::${entry.value}';
        }).join(';;;');
      }).join('|||');
      await prefs.setString('userInvestments', investmentsJson);

      // Сохранение кредитов
      final creditsJson = userCredits.map((credit) {
        return credit.entries.map((entry) => '${entry.key}:::${entry.value}').join(';;;');
      }).join('|||');
      await prefs.setString('userCredits', creditsJson);
    } else {
      // Если пользователь вышел, очищаем данные
      await prefs.remove('userLogin');
      await prefs.remove('userPassword');
      await prefs.remove('userFullName');
      await prefs.remove('userPhone');
      await prefs.remove('balance');
      await prefs.remove('deposit');
      await prefs.remove('balanceVisible');
      await prefs.remove('history');
      await prefs.remove('transferHistory');
      await prefs.remove('userDeposits');
      await prefs.remove('userInvestments');
      await prefs.remove('userCredits');
    }
  }

  // ДОБАВЛЕНО: Дефолтные депозиты
  List<Map<String, dynamic>> _getDefaultDeposits() {
    return [
      {
        'title': 'Сберегательный вклад',
        'description': 'Базовый депозит с начислением процентов ежемесячно',
        'interest': '8.5%',
        'term': '12 месяцев',
        'minAmount': '50 000 ₸',
        'details': 'Проценты начисляются ежемесячно. Возможность пополнения. Досрочное снятие с потерей процентов. Гарантированная доходность. Страхование вклада.',
        'currentAmount': 125400.0,
        'profit': 5400.0,
        'openingDate': '15.01.2024',
        'endDate': '15.01.2025',
        'type': 'existing',
      },
    ];
  }

  // ИСПРАВЛЕНО: Дефолтные инвестиции с правильными цветами
  List<Map<String, dynamic>> _getDefaultInvestments() {
    return [
      {
        'title': 'Kimex',
        'description': 'Инвестиции в горнодобывающую промышленность',
        'icon': Icons.diamond,
        'color': Colors.blue.shade700,
        'minAmount': 50000.0,
        'expectedReturn': '15-18% годовых',
        'risk': 'Средний',
        'currentAmount': 75000.0,
        'growth': 8250.0,
        'details': 'Kimex - лидер в добыче полезных ископаемых в Казахстане.',
        'type': 'Инвестиция',
      },
      {
        'title': 'Svyaznoi.kz',
        'description': 'Инвестиции в телекоммуникации и связь',
        'icon': Icons.phone_iphone,
        'color': Colors.green.shade700,
        'minAmount': 45000.0,
        'expectedReturn': '12-15% годовых',
        'risk': 'Низкий',
        'currentAmount': 45000.0,
        'growth': 6750.0,
        'details': 'Svyaznoi.kz - крупнейший оператор связи в регионе.',
        'type': 'Инвестиция',
      },
    ];
  }

  // ДОБАВЛЕНО: Дефолтные кредиты
  List<Map<String, dynamic>> _getDefaultCredits() {
    return [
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
  }

  // ОБНОВЛЕНО: Регистрация с правильной логикой
  bool registerUser(String login, String password, String fullName, String phone) {
    if (login.isEmpty || 
        password.length != 4 || 
        !RegExp(r'^[0-9]+$').hasMatch(password) || 
        fullName.isEmpty || 
        phone.length != 10 || 
        !RegExp(r'^[0-9]+$').hasMatch(phone)) {
      return false;
    }
    
    setState(() {
      userLogin = login;
      userPassword = password; // Сохраняем пароль
      userFullName = fullName;
      userPhone = phone;
      balance = 125400.0;
      deposit = 50000.0;
      history = ['Пополнение: +3000 ₸', 'Магазин: -540 ₸', 'Перевод маме: -2000 ₸'];
      transferHistory = [];
      userDeposits = _getDefaultDeposits();
      userInvestments = _getDefaultInvestments();
      userCredits = _getDefaultCredits(); // ДОБАВЛЕНО: Инициализация кредитов
    });
    
    _saveUserData(); // Сохраняем данные после регистрации
    return true; // ВСЕГДА возвращаем true для новой регистрации
  }

  // ОБНОВЛЕНО: Вход с правильной логикой
  bool loginUser(String password) {
    // Если пользователь уже зарегистрирован, проверяем пароль
    if (userPassword != null) {
      return userPassword == password;
    }
    
    // Автоматическая регистрация при первом входе с паролем 9393
    if (password == '9393') {
      setState(() {
        userLogin = 'bakablak99@gmail.com';
        userPassword = '9393';
        userFullName = 'Дуйсеенбек Багдаулет Русланулы';
        userPhone = '7051982282';
        balance = 125400.0;
        deposit = 50000.0;
        history = ['Пополнение: +3000 ₸', 'Магазин: -540 ₸', 'Перевод маме: -2000 ₸'];
        transferHistory = [];
        userDeposits = _getDefaultDeposits();
        userInvestments = _getDefaultInvestments();
        userCredits = _getDefaultCredits(); // ДОБАВЛЕНО: Инициализация кредитов
      });
      
      _saveUserData();
      return true;
    }
    
    return false;
  }
  
  // ОБНОВЛЕНО: Перевод с сохранением данных
  bool doTransfer(String to, double amount) {
    if (amount <= 0 || balance < amount) return false;
    setState(() {
      balance -= amount;
      history.insert(0, 'Перевод $to: -${amount.toStringAsFixed(0)} ₸');
      
      transferHistory.insert(0, {
        'type': 'Перевод',
        'recipient': to,
        'amount': amount,
        'date': DateTime.now(),
        'description': 'Перевод $to',
      });
    });
    _saveUserData(); // Сохраняем данные после перевода
    return true;
  }

  // ОБНОВЛЕНО: Метод для добавления в историю с сохранением
  void addToTransferHistory(Map<String, dynamic> transaction) {
    setState(() {
      transferHistory.insert(0, transaction);
      
      if (transaction['amount'] != null) {
        balance -= transaction['amount'];
      }
    });
    _saveUserData(); // Сохраняем данные
  }

  // ОБНОВЛЕНО: Метод для добавления депозита с сохранением
  void addDeposit(Map<String, dynamic> newDeposit) {
    setState(() {
      userDeposits.add(newDeposit);
    });
    _saveUserData(); // Сохраняем данные
  }

  // ОБНОВЛЕНО: Метод для добавления инвестиции с сохранением
  void addInvestment(Map<String, dynamic> investment, double amount) {
    setState(() {
      final investmentIndex = userInvestments.indexWhere((item) => item['title'] == investment['title']);
      if (investmentIndex != -1) {
        final currentAmount = userInvestments[investmentIndex]['currentAmount'];
        final newAmount = currentAmount + amount;
        userInvestments[investmentIndex]['currentAmount'] = newAmount;
        
        final growth = amount * 0.11;
        final currentGrowth = userInvestments[investmentIndex]['growth'];
        final newGrowth = currentGrowth + growth;
        userInvestments[investmentIndex]['growth'] = newGrowth;
      }
    });
    _saveUserData(); // Сохраняем данные
  }

  // ОБНОВЛЕНО: Выход с сохранением данных
  void logout() {
    setState(() {
      userLogin = null;
      userPassword = null;
      userFullName = null;
      userPhone = null;
      history = [];
      _balanceVisible = false;
      transferHistory = [];
      // НЕ очищаем депозиты, инвестиции и кредиты - они сохраняются для следующего пользователя
    });
    _saveUserData(); // Сохраняем состояние выхода
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: t('appTitle'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.green.shade800,
        scaffoldBackgroundColor: Colors.green.shade50,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green.shade700),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.green.shade800,
          foregroundColor: Colors.white,
        ),
      ),
      home: userPassword == null 
          ? LoginPage(
              t: t, 
              onRegister: registerUser,
              onLogin: loginUser,
            )
          : MainApp(
              t: t, 
              lang: _lang, 
              changeLang: (newLang) {
                setState(() => _lang = newLang);
                _saveUserData(); // Сохраняем язык
              }, 
              balance: balance,
              deposit: deposit, 
              history: history, 
              doTransfer: doTransfer,
              logout: logout, 
              balanceVisible: _balanceVisible, 
              toggleBalance: () {
                setState(() => _balanceVisible = !_balanceVisible);
                _saveUserData(); // Сохраняем видимость баланса
              },
              transferHistory: transferHistory,
              onAddToHistory: addToTransferHistory,
              userDeposits: userDeposits,
              userInvestments: userInvestments,
              userCredits: userCredits, // ДОБАВЛЕНО: Передаем кредиты
              onAddDeposit: addDeposit,
              onAddInvestment: addInvestment,
              userFullName: userFullName,
              userPhone: userPhone,
              userLogin: userLogin,
            ),
    );
  }
}
