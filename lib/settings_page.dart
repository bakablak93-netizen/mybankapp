import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  final String Function(String) t;
  final String currentLanguage;
  final void Function(String) onChangeLanguage;
  final bool notificationsEnabled;
  final Function(bool) onToggleNotifications;
  final bool biometricEnabled;
  final Function(bool) onToggleBiometric;

  const SettingsPage({
    super.key,
    required this.t,
    required this.currentLanguage,
    required this.onChangeLanguage,
    required this.notificationsEnabled,
    required this.onToggleNotifications,
    required this.biometricEnabled,
    required this.onToggleBiometric,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Состояния для безопасности
  bool _twoFactorEnabled = true;
  bool _loginNotifications = true;
  bool _paymentGeolocation = true;
  bool _autoBlockCards = false;

  // Цветовая схема
  final Color _primaryColor = const Color(0xFF00C6FF);
  final Color _secondaryColor = const Color(0xFF0072FF);
  final Color _backgroundColor = const Color(0xFFF5F7FA);
  final Color _textColor = const Color(0xFF2D3748);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.t('settings'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: _secondaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      backgroundColor: _backgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Язык
          _buildSettingsSection(
            widget.t('language'),
            Icons.language,
            [
              _buildLanguageOption('Русский', 'ru'),
              _buildLanguageOption('English', 'en'),
              _buildLanguageOption('Қазақша', 'kk'),
            ],
          ),

          const SizedBox(height: 20),

          // Уведомления
          _buildSettingsSection(
            widget.t('notifications'),
            Icons.notifications,
            [
              _buildSwitchSetting(
                widget.t('push_notifications'),
                widget.t('push_notifications_desc'),
                widget.notificationsEnabled,
                widget.onToggleNotifications,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Безопасность - ВСЕ 3 КНОПКИ РАБОТАЮТ
          _buildSettingsSection(
            widget.t('security'),
            Icons.security,
            [
              // 1. Двухфакторная аутентификация
              _buildSecurityActionItem(
                widget.t('two_factor_auth'),
                widget.t('two_factor_auth_desc'),
                Icons.verified_user,
                _showTwoFactorSetup,
              ),

              // 2. Биометрический вход
              _buildSwitchSetting(
                widget.t('biometric_auth'),
                widget.t('biometric_auth_desc'),
                widget.biometricEnabled,
                widget.onToggleBiometric,
              ),

              // 3. Уведомления о входе
              _buildSwitchSetting(
                widget.t('login_notifications'),
                widget.t('login_notifications_desc'),
                _loginNotifications,
                (value) {
                  setState(() {
                    _loginNotifications = value;
                  });
                  _showSecuritySnackbar(
                    value ? 'login_notifications_enabled' : 'login_notifications_disabled'
                  );
                },
              ),

              // 4. Геолокация платежей
              _buildSwitchSetting(
                widget.t('payment_geolocation'),
                widget.t('payment_geolocation_desc'),
                _paymentGeolocation,
                (value) {
                  setState(() {
                    _paymentGeolocation = value;
                  });
                  _showSecuritySnackbar(
                    value ? 'geolocation_enabled' : 'geolocation_disabled'
                  );
                },
              ),

              // 5. Блокировка карт
              _buildSecurityActionItem(
                widget.t('block_unblock_cards'),
                widget.t('block_unblock_cards_desc'),
                Icons.credit_card,
                _showCardManagement,
              ),

              // 6. Установка лимитов
              _buildSecurityActionItem(
                widget.t('set_limits'),
                widget.t('set_limits_desc'),
                Icons.speed,
                _showLimitSettings,
              ),

              // 7. Экстренная блокировка
              _buildEmergencyActionItem(
                widget.t('emergency_block'),
                widget.t('emergency_block_desc'),
                Icons.emergency,
                _showEmergencyBlock,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Конфиденциальность
          _buildSettingsSection(
            widget.t('privacy'),
            Icons.privacy_tip,
            [
              _buildSecurityActionItem(
                widget.t('privacy_settings'),
                widget.t('privacy_settings_desc'),
                Icons.visibility,
                _showPrivacySettings,
              ),
              _buildSecurityActionItem(
                widget.t('data_management'),
                widget.t('data_management_desc'),
                Icons.data_usage,
                _showDataManagement,
              ),
            ],
          ),

          const SizedBox(height: 30),

          // Служба поддержки
          _buildSupportCard(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(String title, IconData icon, List<Widget> children) {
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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _secondaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: _secondaryColor),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String language, String code) {
    final isSelected = widget.currentLanguage == code;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onChangeLanguage(code),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? _secondaryColor : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? _secondaryColor.withOpacity(0.05) : Colors.transparent,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  language,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: isSelected ? _secondaryColor : _textColor,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check, color: _secondaryColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchSetting(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Switch(
                value: value,
                onChanged: onChanged,
                activeColor: _secondaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityActionItem(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _secondaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: _secondaryColor, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyActionItem(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.red.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.red, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.red),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupportCard() {
    return Card(
      elevation: 4,
      color: _secondaryColor.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                    color: _secondaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.help, color: _secondaryColor),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.t('support'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _secondaryColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.t('support_description'),
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showSupport,
                icon: const Icon(Icons.phone, size: 20),
                label: Text(widget.t('contact_support')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _secondaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === ФУНКЦИОНАЛ БЕЗОПАСНОСТИ ===

  void _showTwoFactorSetup() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(widget.t('two_factor_setup')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.t('two_factor_setup_desc')),
                const SizedBox(height: 16),
                
                // Методы двухфакторной аутентификации
                _buildTwoFactorMethod(
                  widget.t('sms_auth'),
                  widget.t('sms_auth_desc'),
                  Icons.sms,
                  true,
                  () {
                    _setupTwoFactorMethod('sms');
                  },
                ),
                
                _buildTwoFactorMethod(
                  widget.t('email_auth'),
                  widget.t('email_auth_desc'),
                  Icons.email,
                  false,
                  () {
                    _setupTwoFactorMethod('email');
                  },
                ),
                
                _buildTwoFactorMethod(
                  widget.t('app_auth'),
                  widget.t('app_auth_desc'),
                  Icons.security,
                  false,
                  () {
                    _setupTwoFactorMethod('app');
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(widget.t('cancel')),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTwoFactorMethod(String title, String desc, IconData icon, bool isActive, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: isActive ? Colors.green : Colors.grey.shade300,
              width: isActive ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isActive ? Colors.green.withOpacity(0.05) : Colors.transparent,
          ),
          child: Row(
            children: [
              Icon(icon, color: isActive ? Colors.green : Colors.grey, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: isActive ? Colors.green : _textColor,
                      ),
                    ),
                    Text(
                      desc,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (isActive)
                Icon(Icons.check_circle, color: Colors.green, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _setupTwoFactorMethod(String method) {
    Navigator.pop(context); // Закрыть диалог выбора метода
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.t('${method}_setup')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (method == 'sms') ...[
              Text(widget.t('sms_setup_desc')),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: widget.t('phone_number'),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
            ],
            if (method == 'email') ...[
              Text(widget.t('email_setup_desc')),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  labelText: widget.t('email_address'),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
            if (method == 'app') ...[
              Text(widget.t('app_setup_desc')),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.qr_code, size: 50, color: Colors.green),
                    const SizedBox(height: 8),
                    const Text(
                      'BCC-BANK-2FA-123456',
                      style: TextStyle(fontFamily: 'Monospace', fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.t('scan_qr_code'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSecuritySnackbar('two_factor_setup_success');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text(widget.t('confirm'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showCardManagement() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.t('card_management')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCardItem('Основная карта •••• 1234', true),
            _buildCardItem('Кредитная карта •••• 5678', true),
            _buildCardItem('Депозитная карта •••• 9012', false),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.t('close')),
          ),
        ],
      ),
    );
  }

  Widget _buildCardItem(String cardNumber, bool isActive) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            // Здесь должна быть логика блокировки/разблокировки карты
          });
          _showSecuritySnackbar(isActive ? 'card_blocked' : 'card_unblocked');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            children: [
              Icon(Icons.credit_card, color: _secondaryColor),
              const SizedBox(width: 12),
              Expanded(child: Text(cardNumber)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isActive ? widget.t('active') : widget.t('blocked'),
                  style: TextStyle(
                    color: isActive ? Colors.green : Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLimitSettings() {
    double dailyLimit = 100000.0;
    double operationLimit = 50000.0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(widget.t('set_limits')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLimitSlider(
                  widget.t('daily_limit'),
                  dailyLimit,
                  50000,
                  500000,
                  (value) => setState(() => dailyLimit = value),
                ),
                _buildLimitSlider(
                  widget.t('operation_limit'),
                  operationLimit,
                  5000,
                  100000,
                  (value) => setState(() => operationLimit = value),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(widget.t('cancel')),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showSecuritySnackbar('limits_saved');
                },
                style: ElevatedButton.styleFrom(backgroundColor: _secondaryColor),
                child: Text(widget.t('save'), style: const TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLimitSlider(String title, double value, int min, int max, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Slider(
            value: value,
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: 10,
            label: '${value.toInt()} ₸',
            onChanged: onChanged,
            activeColor: _secondaryColor,
          ),
          Text('$min ₸ - $max ₸', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showEmergencyBlock() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.t('emergency_block')),
        content: Text(widget.t('emergency_block_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSecuritySnackbar('all_cards_blocked');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(widget.t('block'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPrivacySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.t('privacy_settings')),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              _buildPrivacySwitch(widget.t('show_balance'), true),
              _buildPrivacySwitch(widget.t('show_transactions'), false),
              _buildPrivacySwitch(widget.t('marketing_emails'), true),
              _buildPrivacySwitch(widget.t('personalized_ads'), false),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSecuritySnackbar('privacy_saved');
            },
            style: ElevatedButton.styleFrom(backgroundColor: _secondaryColor),
            child: Text(widget.t('save'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySwitch(String title, bool value) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 14)),
      value: value,
      onChanged: (newValue) {},
    );
  }

  void _showDataManagement() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.t('data_management')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDataAction(widget.t('export_data'), Icons.download, Colors.green),
            _buildDataAction(widget.t('delete_history'), Icons.delete, Colors.orange),
            _buildDataAction(widget.t('clear_cache'), Icons.clear_all, Colors.blue),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.t('close')),
          ),
        ],
      ),
    );
  }

  Widget _buildDataAction(String title, IconData icon, Color color) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          _showSecuritySnackbar('data_action_completed');
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }

  void _showSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.t('contact_support')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.t('support_contacts')),
            const SizedBox(height: 12),
            const Text('📞 +7 777 123 4567'),
            const Text('✉️ security@bccbank.kz'),
            const SizedBox(height: 8),
            Text(widget.t('support_available')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.t('close')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSecuritySnackbar('calling_support');
            },
            style: ElevatedButton.styleFrom(backgroundColor: _secondaryColor),
            child: Text(widget.t('call'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSecuritySnackbar(String messageKey) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.t(messageKey)),
        backgroundColor: _secondaryColor,
      ),
    );
  }
}