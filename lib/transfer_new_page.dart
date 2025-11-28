import 'dart:async';
import 'package:flutter/material.dart';

class TransferNewPage extends StatefulWidget {
  final String Function(String) t;
  final bool Function(String, double) doTransfer;
  final double balance;
  final List<Map<String, dynamic>> transferHistory;
  final Function(Map<String, dynamic>) onAddToHistory;

  const TransferNewPage({
    super.key, 
    required this.t, 
    required this.doTransfer,
    required this.balance,
    required this.transferHistory,
    required this.onAddToHistory
  });

  @override
  State<TransferNewPage> createState() => _TransferNewPageState();
}

class _TransferNewPageState extends State<TransferNewPage> with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _cardCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();
  bool _isProcessing = false;
  String _selectedCard = 'Основная карта •••• 1234';
  int _selectedQrNfcTab = 0;
  String _currentInputField = 'amount'; // 'amount', 'phone', 'card'

  // Цветовая схема
  final Color _primaryColor = const Color(0xFF00C6FF);
  final Color _secondaryColor = const Color(0xFF0072FF);
  final Color _backgroundColor = const Color(0xFFF5F7FA);
  final Color _textColor = const Color(0xFF2D3748);

  // Сохраненные номера
  final List<Map<String, dynamic>> _savedContacts = [
    {'name': 'Гулмира.А', 'phone': '7057358595'},
    {'name': 'Серык.П', 'phone': '7015234154'},
    {'name': 'Едмира.К', 'phone': '7058629743'},
  ];

  // Цифровая клавиатура
  final List<List<String>> _keyboardLayout = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', '⌫'],
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Добавляем слушатель для обновления состояния при переключении табов
    _tabController.addListener(_handleTabSelection);
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      setState(() {
        // Сбрасываем активное поле ввода при переключении табов
        _currentInputField = 'amount';
      });
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    _phoneCtrl.dispose();
    _cardCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  bool _isValidPhone(String phone) {
    return phone.length == 10 && int.tryParse(phone) != null;
  }

  bool _isValidCard(String card) {
    return card.length == 16 && int.tryParse(card) != null;
  }

  void _onKeyPressed(String key) {
    TextEditingController currentController;
    
    switch (_currentInputField) {
      case 'phone':
        currentController = _phoneCtrl;
        break;
      case 'card':
        currentController = _cardCtrl;
        break;
      case 'amount':
      default:
        currentController = _amountCtrl;
        break;
    }

    if (key == '⌫') {
      if (currentController.text.isNotEmpty) {
        currentController.text = currentController.text.substring(0, currentController.text.length - 1);
      }
    } else if (key == '.' && !currentController.text.contains('.') && _currentInputField == 'amount') {
      currentController.text += key;
    } else if (key != '.') {
      // Для номера телефона - максимум 10 цифр
      if (_currentInputField == 'phone' && currentController.text.length >= 10) {
        return;
      }
      // Для номера карты - максимум 16 цифр
      if (_currentInputField == 'card' && currentController.text.length >= 16) {
        return;
      }
      currentController.text += key;
    }
  }

  Widget _buildKeyButton(String key) {
    final isDelete = key == '⌫';
    final isDecimal = key == '.';
    
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        child: Material(
          shape: const CircleBorder(),
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _onKeyPressed(key),
            borderRadius: BorderRadius.circular(50),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDelete ? Colors.red.shade50 : 
                       isDecimal ? Colors.grey.shade100 : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: isDelete 
                    ? const Icon(Icons.backspace, size: 24, color: Colors.red)
                    : Text(
                        key,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isDecimal ? Colors.grey : _textColor,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumericKeyboard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: _keyboardLayout.map((row) => 
          Row(
            children: row.map((key) => _buildKeyButton(key)).toList(),
          )
        ).toList(),
      ),
    );
  }

  void _selectSavedContact(String phone) {
    setState(() {
      _phoneCtrl.text = phone;
      _currentInputField = 'phone';
    });
  }

  void _showCardSelectionDialog() {
    final List<String> availableCards = [
      'Основная карта •••• 1234',
      'Кредитная карта •••• 5678',
    ];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Выберите карту для списания',
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 20),
              ...availableCards.map((card) => 
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCard = card;
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 120,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: card.contains('Основная') 
                            ? [Color(0xFFFFD700), Color(0xFFFFFF00)]
                            : [Color(0xFF2C2C2C), Color(0xFF5A5A5A)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 20,
                          right: 20,
                          child: Container(
                            width: 60,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.credit_card, color: Colors.white, size: 24),
                                  const SizedBox(width: 12),
                                  Text(
                                    card,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                card.contains('Основная') ? 'Премиальная карта' : 'Кредитная карта',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_selectedCard == card)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check, color: Colors.white, size: 16),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              ).toList(),
            ],
          ),
        ),
      ),
    );
  }

  void _showSavedContactsDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Сохраненные контакты',
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 20),
              ..._savedContacts.map((contact) => 
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _primaryColor,
                      child: const Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(contact['name']),
                    subtitle: Text('+7 ${contact['phone']}'),
                    trailing: IconButton(
                      icon: Icon(Icons.arrow_forward, color: _secondaryColor),
                      onPressed: () {
                        _selectSavedContact(contact['phone']);
                        Navigator.pop(context);
                      },
                    ),
                    onTap: () {
                      _selectSavedContact(contact['phone']);
                      Navigator.pop(context);
                    },
                  ),
                )).toList(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: _secondaryColor),
                  ),
                  child: Text(
                    'Закрыть',
                    style: TextStyle(color: _secondaryColor, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendTransfer(String type, String recipient) async {
    if (_isProcessing) return;

    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите корректную сумму')),
      );
      return;
    }

    if (amount > widget.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Недостаточно средств на балансе')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(seconds: 2));

    final transferRecord = {
      'type': 'Перевод',
      'recipient': recipient,
      'amount': amount,
      'date': DateTime.now(),
      'description': 'Перевод $type с $_selectedCard',
      'transferType': type,
      'card': _selectedCard,
    };
    
    widget.onAddToHistory(transferRecord);
    
    setState(() => _isProcessing = false);
    _showSuccessDialog(type, recipient, amount);
  }

  void _showSuccessDialog(String type, String recipient, double amount) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.green.shade600,
                      Colors.green.shade400,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              Text(
                'Перевод выполнен!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _textColor),
              ),
              const SizedBox(height: 16),
              Text('Тип: $type', style: TextStyle(color: _textColor)),
              Text('Получатель: $recipient', style: TextStyle(color: _textColor)),
              Text('Карта: $_selectedCard', style: TextStyle(color: _textColor)),
              Text('Сумма: ${amount.toStringAsFixed(0)} ₸', style: TextStyle(color: _textColor)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _phoneCtrl.clear();
                    _cardCtrl.clear();
                    _amountCtrl.clear();
                    _currentInputField = 'amount';
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _secondaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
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

  Widget _buildTabButton(String text, int index) {
    final isSelected = _tabController.index == index;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          border: Border.all(
            color: isSelected ? _secondaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              _tabController.animateTo(index);
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? _secondaryColor : _textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQrNfcTab(String text, int index) {
    final isSelected = _selectedQrNfcTab == index;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          border: Border.all(
            color: isSelected ? _secondaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedQrNfcTab = index;
                // Сбрасываем активное поле ввода при переключении на QR/NFC
                _currentInputField = 'amount';
              });
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? _secondaryColor : _textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String fieldType, {String? prefixText}) {
    final isFocused = _currentInputField == fieldType;
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: _textColor,
            fontWeight: FontWeight.w500,
          ),
          filled: true,
          fillColor: Colors.white,
          prefixText: prefixText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: _secondaryColor, width: 2),
          ),
          contentPadding: const EdgeInsets.all(20),
          suffixIcon: isFocused 
              ? Icon(Icons.keyboard, color: _secondaryColor, size: 20)
              : null,
        ),
        keyboardType: TextInputType.none,
        readOnly: true,
        onTap: () {
          setState(() {
            _currentInputField = fieldType;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.t('transfer'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: _secondaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showTransferHistory,
            tooltip: 'История переводов',
          ),
        ],
      ),
      body: Column(
        children: [
          // Верхние табы
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildTabButton('По номеру', 0),
                _buildTabButton('По карте', 1),
                _buildTabButton('QR/NFC', 2),
              ],
            ),
          ),
          
          // Блок выбора карты - теперь вся область кликабельна
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _showCardSelectionDialog, // Вся область кликабельна
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.credit_card, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Карта списания',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedCard,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: Colors.grey),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPhoneTransfer(),
                _buildCardTransfer(),
                _buildQrNfcTransfer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneTransfer() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Поле номера телефона
          _buildInputField(
            'Номер телефона', 
            _phoneCtrl, 
            'phone',
            prefixText: '+7 ',
          ),
          
          const SizedBox(height: 16),
          
          // Поле суммы перевода
          _buildInputField(
            'Сумма перевода', 
            _amountCtrl, 
            'amount',
            prefixText: '₸ ',
          ),

          const SizedBox(height: 24),
          
          // Кнопка "Сохраненные номера"
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _showSavedContactsDialog,
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.contacts, color: _secondaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Сохраненные номера',
                      style: TextStyle(
                        fontSize: 16,
                        color: _secondaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
          
          // Цифровая клавиатура
          _buildNumericKeyboard(),

          const SizedBox(height: 24),
          
          // Кнопка отправки
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_secondaryColor, _primaryColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: _secondaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isProcessing ? null : () {
                  if (!_isValidPhone(_phoneCtrl.text)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Номер должен содержать 10 цифр')),
                    );
                    return;
                  }
                  _sendTransfer('По номеру', _phoneCtrl.text);
                },
                borderRadius: BorderRadius.circular(16),
                child: Center(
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
                            Text('Обработка...', style: TextStyle(color: Colors.white, fontSize: 16)),
                          ],
                        )
                      : Text(
                          widget.t('send'),
                          style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardTransfer() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Поле номера карты
          _buildInputField(
            'Номер карты', 
            _cardCtrl, 
            'card',
          ),
          
          const SizedBox(height: 16),
          
          // Поле суммы перевода
          _buildInputField(
            'Сумма перевода', 
            _amountCtrl, 
            'amount',
            prefixText: '₸ ',
          ),
          
          const SizedBox(height: 24),
          
          // Цифровая клавиатура
          _buildNumericKeyboard(),
          
          const SizedBox(height: 24),
          
          // Кнопка отправки
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_secondaryColor, _primaryColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: _secondaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isProcessing ? null : () {
                  if (!_isValidCard(_cardCtrl.text)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Номер карты должен содержать 16 цифр')),
                    );
                    return;
                  }
                  _sendTransfer('По карте', _cardCtrl.text);
                },
                borderRadius: BorderRadius.circular(16),
                child: Center(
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
                            Text('Обработка...', style: TextStyle(color: Colors.white, fontSize: 16)),
                          ],
                        )
                      : Text(
                          widget.t('send'),
                          style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrNfcTransfer() {
    return Column(
      children: [
        // Табы QR/NFC
        Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildQrNfcTab('QR', 0),
              _buildQrNfcTab('NFC', 1),
            ],
          ),
        ),
        
        Expanded(
          child: _selectedQrNfcTab == 0 ? _buildQrContent() : _buildNfcContent(),
        ),
      ],
    );
  }

  Widget _buildQrContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Контур QR кода
          Container(
            width: 280,
            height: 280,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: _secondaryColor, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.qr_code, size: 120, color: _secondaryColor),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'QR-код для перевода',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textColor),
                ),
                const SizedBox(height: 10),
                Text(
                  'Наведите камеру на QR-код получателя',
                  style: TextStyle(color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_secondaryColor, _primaryColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: _secondaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Функция сканирования QR-кода в разработке')),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: const Center(
                  child: Text(
                    'Сканировать QR-код',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNfcContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Контур NFC
          Container(
            width: 280,
            height: 280,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: _secondaryColor, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.nfc, size: 120, color: _secondaryColor),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'NFC перевод',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textColor),
                ),
                const SizedBox(height: 10),
                Text(
                  'Поднесите телефон к устройству с NFC',
                  style: TextStyle(color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_secondaryColor, _primaryColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: _secondaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Функция NFC перевода в разработке')),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: const Center(
                  child: Text(
                    'Начать NFC перевод',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  void _showTransferHistory() {
  final allHistory = [...widget.transferHistory];
  
  showDialog(
    context: context,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'История переводов',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textColor),
            ),
            const SizedBox(height: 16),
            allHistory.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.history, size: 48, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('История переводов пуста'),
                      ],
                    ),
                  )
                : SizedBox(
                    height: 300,
                    child: ListView.builder(
                      itemCount: allHistory.length,
                      itemBuilder: (context, index) {
                        final transfer = allHistory[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: _getTransferIcon(transfer['transferType'] ?? transfer['type']),
                            title: Text(transfer['description']),
                            subtitle: Text('${_formatDate(transfer['date'])}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '-${transfer['amount'].toStringAsFixed(0)} ₸',
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  'Успешно',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: _secondaryColor,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(12),
                  child: const Center(
                    child: Text(
                      'Закрыть',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _getTransferIcon(String type) {
    switch (type) {
      case 'По номеру':
        return Icon(Icons.phone, color: _secondaryColor);
      case 'По карте':
        return Icon(Icons.credit_card, color: _secondaryColor);
      case 'QR':
        return Icon(Icons.qr_code, color: _secondaryColor);
      case 'NFC':
        return Icon(Icons.nfc, color: _secondaryColor);
      case 'Перевод':
        return Icon(Icons.send, color: _secondaryColor);
      default:
        return Icon(Icons.money, color: _secondaryColor);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}