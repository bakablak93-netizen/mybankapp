import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class LoginPage extends StatefulWidget {
  final String Function(String) t;
  final bool Function(String, String, String, String) onRegister;
  final bool Function(String) onLogin;

  const LoginPage({
    super.key, 
    required this.t, 
    required this.onRegister,
    required this.onLogin
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  final TextEditingController _loginCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();
  final TextEditingController _fullNameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final LocalAuthentication _localAuth = LocalAuthentication();
  
  bool _isProcessing = false;
  bool _isLoginMode = true;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  int _failedAttempts = 0;
  DateTime? _lastFailedAttempt;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  // Константы
  static const int MAX_FAILED_ATTEMPTS = 5;
  static const int LOCKOUT_DURATION_MINUTES = 5;
  static const String SPECIAL_PASSWORD = '9393';

  // Цветовая схема
  final Color _primaryColor = Color(0xFF00C6FF);
  final Color _secondaryColor = Color(0xFF0072FF);
  final Color _backgroundColor = Color(0xFFF5F7FA);
  final Color _textColor = Color(0xFF2D3748);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  // Валидация пароля (4 цифры)
  bool _isValidPassword(String password) => password.length == 4 && RegExp(r'^[0-9]+$').hasMatch(password);
  
  // Валидация телефона (11 цифр с учетом +7)
  bool _isValidPhone(String phone) => phone.length == 11 && RegExp(r'^[0-9]+$').hasMatch(phone);
  
  // Валидация логина (минимум 3 символа)
  bool _isValidLogin(String login) => login.length >= 3;

  // Проверка сложности пароля
  String _getPasswordStrength(String password) {
    if (password.isEmpty) return '';
    if (password.length < 4) return 'Слишком короткий';
    
    final digits = password.split('');
    final uniqueDigits = digits.toSet();
    
    if (uniqueDigits.length == 1) return 'Очень слабый';
    if (uniqueDigits.length == 2) return 'Слабый';
    if (uniqueDigits.length == 3) return 'Средний';
    return 'Сильный';
  }

  Color _getPasswordStrengthColor(String strength) {
    switch (strength) {
      case 'Очень слабый': return Colors.red;
      case 'Слабый': return Colors.orange;
      case 'Средний': return Colors.yellow.shade700;
      case 'Сильный': return Colors.green;
      default: return Colors.grey;
    }
  }

  // Проверка блокировки из-за неудачных попыток
  bool get _isLockedOut {
    if (_lastFailedAttempt == null) return false;
    
    final lockoutEnd = _lastFailedAttempt!.add(Duration(minutes: LOCKOUT_DURATION_MINUTES));
    return _failedAttempts >= MAX_FAILED_ATTEMPTS && DateTime.now().isBefore(lockoutEnd);
  }

  String get _lockoutTimeRemaining {
    if (_lastFailedAttempt == null) return '';
    
    final lockoutEnd = _lastFailedAttempt!.add(Duration(minutes: LOCKOUT_DURATION_MINUTES));
    final remaining = lockoutEnd.difference(DateTime.now());
    
    if (remaining.inSeconds <= 0) {
      _failedAttempts = 0;
      _lastFailedAttempt = null;
      return '';
    }
    
    return '${remaining.inMinutes}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  void _toggleMode() {
    setState(() {
      _isLoginMode = !_isLoginMode;
      _passwordCtrl.clear();
      _confirmPasswordCtrl.clear();
      _failedAttempts = 0;
      _lastFailedAttempt = null;
      if (!_isLoginMode) {
        _loginCtrl.clear();
        _fullNameCtrl.clear();
        _phoneCtrl.clear();
      }
    });
    _animationController.reset();
    _animationController.forward();
  }

  Future<void> _authenticateWithBiometrics() async {
    if (_isProcessing || _isLockedOut) return;
    
    try {
      final canAuthenticate = await _localAuth.canCheckBiometrics;
      if (!canAuthenticate) {
        _openBankDirectly();
        return;
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Аутентификация для входа в Bcc Bank',
      );

      if (authenticated) {
        _openBankDirectly();
      } else {
        print('Биометрическая аутентификация отменена пользователем');
      }
    } catch (e) {
      print('Ошибка биометрической аутентификации: $e');
      _openBankDirectly();
    }
  }

  void _openBankDirectly() {
    print('Открытие банка через биометрию...');
    final success = widget.onLogin(SPECIAL_PASSWORD);
    
    if (success) {
      _failedAttempts = 0;
      _lastFailedAttempt = null;
      _showSnackBar('Добро пожаловать в Bcc Bank!', isError: false);
    } else {
      _handleFailedAttempt();
      _showSnackBar('Ошибка входа', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _handleFailedAttempt() {
    setState(() {
      _failedAttempts++;
      _lastFailedAttempt = DateTime.now();
    });
  }

  void _resetFailedAttempts() {
    setState(() {
      _failedAttempts = 0;
      _lastFailedAttempt = null;
    });
  }

  void _checkPasswordAndLogin() {
    if (_isProcessing || _isLockedOut) return;
    
    final password = _passwordCtrl.text.trim();
    
    // Автоматический вход при правильном пароле
    if (password.length == 4 && _isValidPassword(password)) {
      _loginWithPassword(password);
    }
  }

  void _loginWithPassword(String password) async {
    setState(() => _isProcessing = true);
    
    // Специальный пароль 9393
    if (password == SPECIAL_PASSWORD) {
      await Future.delayed(const Duration(milliseconds: 500));
      final success = widget.onLogin(SPECIAL_PASSWORD);
      setState(() => _isProcessing = false);
      
      if (success) {
        _resetFailedAttempts();
        _showSnackBar('Добро пожаловать в Bcc Bank!', isError: false);
      } else {
        _handleFailedAttempt();
        _showSnackBar('Ошибка входа', isError: true);
      }
      return;
    }

    await Future.delayed(const Duration(milliseconds: 500));
    final success = widget.onLogin(password);
    setState(() => _isProcessing = false);
    
    if (!success) {
      _handleFailedAttempt();
      _showSnackBar('Неверный пароль', isError: true);
    } else {
      _resetFailedAttempts();
    }
  }

  void _register() async {
    if (_isProcessing) return;
    
    final login = _loginCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final confirmPassword = _confirmPasswordCtrl.text.trim();
    final fullName = _fullNameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    
    // Проверка логина
    if (login.isEmpty) {
      _showSnackBar('Введите логин', isError: true);
      return;
    }
    
    if (!_isValidLogin(login)) {
      _showSnackBar('Логин должен содержать минимум 3 символа', isError: true);
      return;
    }
    
    // Проверка пароля
    if (!_isValidPassword(password)) {
      _showSnackBar('Пароль должен содержать 4 цифры', isError: true);
      return;
    }
    
    // Проверка подтверждения пароля
    if (password != confirmPassword) {
      _showSnackBar('Пароли не совпадают', isError: true);
      return;
    }
    
    // Проверка ФИО
    if (fullName.isEmpty) {
      _showSnackBar('Введите ФИО', isError: true);
      return;
    }
    
    // Проверка телефона (11 цифр с учетом +7)
    if (!_isValidPhone(phone)) {
      _showSnackBar('Номер телефона должен содержать 11 цифр', isError: true);
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 500));
    
    final success = widget.onRegister(login, password, fullName, phone);
    setState(() => _isProcessing = false);
    
    if (!success) {
      _showSnackBar('Ошибка регистрации. Возможно, логин уже занят.', isError: true);
    } else {
      _showSnackBar('Регистрация успешна! Теперь войдите в аккаунт.', isError: false);
      _toggleMode();
    }
  }

  void _onNumberPressed(String number) {
    if (_isLockedOut) return;
    
    if (_passwordCtrl.text.length < 4) {
      setState(() {
        _passwordCtrl.text += number;
      });
      // Автоматически проверяем пароль после ввода
      if (_passwordCtrl.text.length == 4) {
        _checkPasswordAndLogin();
      }
    }
  }

  void _onDeletePressed() {
    if (_isLockedOut) return;
    
    if (_passwordCtrl.text.isNotEmpty) {
      setState(() {
        _passwordCtrl.text = _passwordCtrl.text.substring(0, _passwordCtrl.text.length - 1);
      });
    }
  }

  void _forgotPassword() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Восстановление пароля'),
        content: const Text('Функция восстановления пароля будет реализована в будущем обновлении.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Виджет для отображения кружков пароля
  Widget _buildPasswordDots() {
    final password = _passwordCtrl.text;
    final length = password.length;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 24,
          height: 24,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index < length ? _secondaryColor : Colors.grey.shade300,
            border: Border.all(
              color: index < length ? _secondaryColor : Colors.grey.shade400,
              width: 2,
            ),
          ),
        );
      }),
    );
  }

  // Круглые кнопки с эффектом при наведении
  Widget _buildNumberButton(String number) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLockedOut ? null : () => _onNumberPressed(number),
            borderRadius: BorderRadius.circular(50),
            highlightColor: Colors.grey.withOpacity(0.3),
            splashColor: _primaryColor.withOpacity(0.3),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _backgroundColor,
              ),
              child: Center(
                child: Text(
                  number,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: _isLockedOut ? Colors.grey : _textColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Кнопка отпечатка
  Widget _buildBiometricButton() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLockedOut ? null : _authenticateWithBiometrics,
            borderRadius: BorderRadius.circular(50),
            highlightColor: Colors.grey.withOpacity(0.3),
            splashColor: _primaryColor.withOpacity(0.3),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _backgroundColor,
              ),
              child: Center(
                child: Icon(
                  Icons.fingerprint,
                  size: 32,
                  color: _secondaryColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Кнопка удаления
  Widget _buildDeleteButton() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLockedOut ? null : _onDeletePressed,
            borderRadius: BorderRadius.circular(50),
            highlightColor: Colors.grey.withOpacity(0.3),
            splashColor: Colors.red.withOpacity(0.3),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _backgroundColor,
              ),
              child: Center(
                child: Icon(
                  Icons.backspace,
                  size: 28,
                  color: Colors.red.shade600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Виджет индикатора сложности пароля
  Widget _buildPasswordStrengthIndicator() {
    final strength = _getPasswordStrength(_passwordCtrl.text);
    final color = _getPasswordStrengthColor(strength);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('Сложность пароля: '),
            Text(
              strength,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: _getPasswordStrengthValue(strength),
          backgroundColor: Colors.grey.shade300,
          color: color,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
      ],
    );
  }

  double _getPasswordStrengthValue(String strength) {
    switch (strength) {
      case 'Очень слабый': return 0.25;
      case 'Слабый': return 0.5;
      case 'Средний': return 0.75;
      case 'Сильный': return 1.0;
      default: return 0.0;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLockedOut = _isLockedOut;
    final lockoutTime = _lockoutTimeRemaining;

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          'Bcc Bank',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: _textColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  // Иконка человека
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [_primaryColor, _secondaryColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryColor.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Заголовок
                  Text(
                    _isLoginMode ? 'Вход в Bcc Bank' : 'Регистрация в Bcc Bank',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: _textColor,
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    _isLoginMode 
                        ? 'Введите пароль для входа' 
                        : 'Заполните данные для регистрации',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  
                  const SizedBox(height: 32),

                  // Форма регистрации
                  if (!_isLoginMode) ...[
                    _buildTextField(
                      controller: _fullNameCtrl,
                      label: 'ФИО',
                      hintText: 'Иванов Иван Иванович',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 16),
                    
                    _buildTextField(
                      controller: _phoneCtrl,
                      label: 'Номер телефона',
                      hintText: '+7',
                      icon: Icons.phone_iphone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    
                    _buildTextField(
                      controller: _loginCtrl,
                      label: 'Логин',
                      hintText: 'Придумайте логин',
                      icon: Icons.alternate_email_outlined,
                    ),
                    const SizedBox(height: 16),
                    
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField(
                          controller: _passwordCtrl,
                          label: 'Придумайте пароль',
                          hintText: 'Введите 4 цифры',
                          icon: Icons.lock_outline,
                          obscureText: !_showPassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _showPassword ? Icons.visibility : Icons.visibility_off,
                              color: Colors.grey.shade600,
                            ),
                            onPressed: () => setState(() => _showPassword = !_showPassword),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        if (_passwordCtrl.text.isNotEmpty) 
                          _buildPasswordStrengthIndicator(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    _buildTextField(
                      controller: _confirmPasswordCtrl,
                      label: 'Подтвердите пароль',
                      hintText: 'Повторите 4 цифры',
                      icon: Icons.lock_outline,
                      obscureText: !_showConfirmPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _showConfirmPassword ? Icons.visibility : Icons.visibility_off,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Кнопка регистрации
                    _buildRegisterButton(isLockedOut),
                  ],

                  // Поле ввода пароля для входа
                  if (_isLoginMode) ...[
                    const Text(
                      'Введите пароль',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildPasswordDots(),
                    const SizedBox(height: 32),
                  ],

                  // Блокировка при слишком многих неудачных попытках
                  if (isLockedOut) ...[
                    _buildLockoutAlert(lockoutTime),
                    const SizedBox(height: 20),
                  ],

                  // Цифровая клавиатура (только для входа)
                  if (_isLoginMode) ...[
                    _buildNumpad(),
                    const SizedBox(height: 24),
                  ],

                  // Кнопка "Забыли пароль?" для входа
                  if (_isLoginMode) ...[
                    TextButton(
                      onPressed: _forgotPassword,
                      child: Text(
                        'Забыли пароль?',
                        style: TextStyle(
                          color: _secondaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Переключение между входом и регистрацией
                  _buildModeSwitchButton(isLockedOut),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    return Material(
      color: _backgroundColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {},
        highlightColor: Colors.grey.withOpacity(0.1),
        splashColor: _primaryColor.withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              labelText: label,
              hintText: hintText,
              prefixIcon: Icon(icon, color: _primaryColor),
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              labelStyle: TextStyle(color: _textColor),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLockoutAlert(String lockoutTime) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Слишком много неудачных попыток',
                  style: TextStyle(
                    color: Colors.red.shade800,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Повторите попытку через $lockoutTime',
                  style: TextStyle(color: Colors.red.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumpad() {
    return Column(
      children: [
        // Ряд 1: 1, 2, 3
        Row(children: ['1','2','3'].map(_buildNumberButton).toList()),
        const SizedBox(height: 8),
        // Ряд 2: 4, 5, 6
        Row(children: ['4','5','6'].map(_buildNumberButton).toList()),
        const SizedBox(height: 8),
        // Ряд 3: 7, 8, 9
        Row(children: ['7','8','9'].map(_buildNumberButton).toList()),
        const SizedBox(height: 8),
        // Ряд 4: Отпечаток, 0, Удаление
        Row(children: [
          _buildBiometricButton(),
          _buildNumberButton('0'),
          _buildDeleteButton(),
        ]),
      ],
    );
  }

  Widget _buildRegisterButton(bool isLockedOut) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: (isLockedOut || _isProcessing) ? null : _register,
          borderRadius: BorderRadius.circular(12),
          highlightColor: _primaryColor.withOpacity(0.2),
          splashColor: _secondaryColor.withOpacity(0.3),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: _backgroundColor,
              border: Border.all(
                color: _primaryColor,
                width: 2,
              ),
            ),
            child: Center(
              child: _isProcessing 
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _primaryColor,
                      ),
                    )
                  : Text(
                      'Зарегистрироваться',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _primaryColor,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeSwitchButton(bool isLockedOut) {
    return TextButton(
      onPressed: isLockedOut ? null : _toggleMode,
      child: RichText(
        text: TextSpan(
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 16,
          ),
          children: [
            TextSpan(
              text: _isLoginMode 
                  ? 'Нет аккаунта? '
                  : 'Уже есть аккаунт? ',
            ),
            TextSpan(
              text: _isLoginMode ? 'Зарегистрироваться' : 'Войти',
              style: TextStyle(
                color: isLockedOut ? Colors.grey : _secondaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}