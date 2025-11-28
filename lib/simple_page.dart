import 'package:flutter/material.dart';

class SimplePage extends StatelessWidget {
  final String title;
  final String Function(String) t;
  final String lang;
  
  const SimplePage({
    super.key, 
    required this.title,
    required this.t,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    // Цветовая схема как в main_app.dart
    final Color primaryColor = const Color(0xFF00C6FF);
    final Color secondaryColor = const Color(0xFF0072FF);
    final Color backgroundColor = const Color(0xFFF5F7FA);
    final Color textColor = const Color(0xFF2D3748);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getTranslatedTitle(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: secondaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          if (title == 'Безопасность' || title == 'Security' || title == 'Қауіпсіздік') 
            IconButton(
              icon: const Icon(Icons.security),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t('security_updated'))),
                );
              },
            ),
        ],
      ),
      backgroundColor: backgroundColor,
      body: _buildContent(context, primaryColor, secondaryColor, backgroundColor, textColor),
    );
  }

  String _getTranslatedTitle() {
    if (title == 'Безопасность') {
      if (lang == 'en') return 'Security';
      if (lang == 'kk') return 'Қауіпсіздік';
    }
    return title;
  }

  Widget _buildContent(BuildContext context, Color primaryColor, Color secondaryColor, Color backgroundColor, Color textColor) {
    if (title == 'Безопасность' || title == 'Security' || title == 'Қауіпсіздік') {
      return _buildSecurityPage(context, primaryColor, secondaryColor, backgroundColor, textColor);
    }
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(Icons.construction, size: 64, color: secondaryColor),
          ),
          const SizedBox(height: 24),
          Text(
            _getInDevelopmentText(),
            style: TextStyle(
              fontSize: 20, 
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            t('in_development'),
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${t('feature')} "$title" ${t('coming_soon')}')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: secondaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(t('notify_launch')),
          ),
        ],
      ),
    );
  }

  String _getInDevelopmentText() {
    if (lang == 'en') return '$title (in development)';
    if (lang == 'kk') return '$title (әзірленуде)';
    return '$title (в разработке)';
  }

  Widget _buildSecurityPage(BuildContext context, Color primaryColor, Color secondaryColor, Color backgroundColor, Color textColor) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Статус безопасности
        _buildSecurityStatusCard(context, primaryColor, secondaryColor),
        
        const SizedBox(height: 20),
        
        // Двухфакторная аутентификация
        _buildTwoFactorAuthSection(context, primaryColor, secondaryColor, textColor),
        
        const SizedBox(height: 20),
        
        // Основные настройки безопасности
        _buildSecuritySection(
          context,
          t('account_security'),
          Icons.security,
          secondaryColor,
          [
            _buildSecuritySwitchItem(
              t('biometric_auth'),
              t('biometric_auth_desc'),
              Icons.fingerprint,
              true, // Изначально включено
              primaryColor,
              (value) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${t('biometric_auth')} ${value ? t('enabled') : t('disabled')}')),
                );
              },
            ),
            _buildSecuritySwitchItem(
              t('login_notifications'),
              t('login_notifications_desc'),
              Icons.notifications_active,
              true,
              primaryColor,
              (value) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${t('login_notifications')} ${value ? t('enabled') : t('disabled')}')),
                );
              },
            ),
          ],
          secondaryColor,
          textColor,
        ),
        
        const SizedBox(height: 20),
        
        // Безопасность карт
        _buildSecuritySection(
          context,
          t('card_security'),
          Icons.credit_card,
          secondaryColor,
          [
            _buildSecurityActionItem(
              t('block_unblock_cards'),
              t('block_unblock_cards_desc'),
              Icons.credit_card_off,
              primaryColor,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t('navigate_card_management'))),
                );
              },
            ),
            _buildSecurityActionItem(
              t('set_limits'),
              t('set_limits_desc'),
              Icons.speed,
              primaryColor,
              () {
                _showLimitSettings(context, primaryColor, secondaryColor);
              },
            ),
            _buildSecurityActionItem(
              t('payment_geolocation'),
              t('payment_geolocation_desc'),
              Icons.location_on,
              primaryColor,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t('geolocation_settings'))),
                );
              },
            ),
          ],
          secondaryColor,
          textColor,
        ),
        
        const SizedBox(height: 20),
        
        // Конфиденциальность
        _buildSecuritySection(
          context,
          t('privacy'),
          Icons.privacy_tip,
          secondaryColor,
          [
            _buildSecurityActionItem(
              t('privacy_settings'),
              t('privacy_settings_desc'),
              Icons.visibility,
              primaryColor,
              () {
                _showPrivacySettings(context, primaryColor, secondaryColor);
              },
            ),
            _buildSecurityActionItem(
              t('data_management'),
              t('data_management_desc'),
              Icons.data_usage,
              primaryColor,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t('data_management'))),
                );
              },
            ),
            _buildSecurityActionItem(
              t('consent_history'),
              t('consent_history_desc'),
              Icons.history,
              primaryColor,
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t('consent_history'))),
                );
              },
            ),
          ],
          secondaryColor,
          textColor,
        ),
        
        const SizedBox(height: 20),
        
        // Экстренные меры
        _buildSecuritySection(
          context,
          t('emergency_measures'),
          Icons.warning,
          Colors.orange,
          [
            _buildEmergencyActionItem(
              context,
              t('emergency_card_block'),
              t('emergency_card_block_desc'),
              Icons.emergency,
              Colors.red,
              () {
                _showEmergencyBlockDialog(context, primaryColor, secondaryColor);
              },
            ),
            _buildEmergencyActionItem(
              context,
              t('password_change'),
              t('password_change_desc'),
              Icons.password,
              Colors.orange,
              () {
                _showPasswordChangeDialog(context, primaryColor, secondaryColor);
              },
            ),
            _buildEmergencyActionItem(
              context,
              t('fraud_report'),
              t('fraud_report_desc'),
              Icons.report,
              Colors.red,
              () {
                _showFraudReportDialog(context, primaryColor, secondaryColor);
              },
            ),
          ],
          Colors.orange,
          textColor,
        ),
        
        const SizedBox(height: 30),
        
        // Контакты службы безопасности
        _buildEmergencyContactCard(context, primaryColor, secondaryColor),
        
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildTwoFactorAuthSection(BuildContext context, Color primaryColor, Color secondaryColor, Color textColor) {
    bool twoFactorEnabled = true;
    String twoFactorMethod = 'sms'; // 'sms', 'email', 'authenticator'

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
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.verified_user, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Text(
                  t('two_factor_auth'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Статус двухфакторной аутентификации
            StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t('two_factor_status'),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Switch(
                          value: twoFactorEnabled,
                          onChanged: (value) {
                            setState(() {
                              twoFactorEnabled = value;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${t('two_factor_auth')} ${value ? t('enabled') : t('disabled')}')),
                            );
                          },
                          activeColor: Colors.green,
                        ),
                      ],
                    ),
                    
                    if (twoFactorEnabled) ...[
                      const SizedBox(height: 16),
                      Text(
                        t('select_auth_method'),
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 12),
                      
                      // Методы аутентификации
                      _buildAuthMethodOption(
                        context,
                        t('sms_auth'),
                        t('sms_auth_desc'),
                        Icons.sms,
                        twoFactorMethod == 'sms',
                        () {
                          setState(() {
                            twoFactorMethod = 'sms';
                          });
                          _showTwoFactorSetupDialog(context, 'sms', primaryColor, secondaryColor);
                        },
                      ),
                      
                      _buildAuthMethodOption(
                        context,
                        t('email_auth'),
                        t('email_auth_desc'),
                        Icons.email,
                        twoFactorMethod == 'email',
                        () {
                          setState(() {
                            twoFactorMethod = 'email';
                          });
                          _showTwoFactorSetupDialog(context, 'email', primaryColor, secondaryColor);
                        },
                      ),
                      
                      _buildAuthMethodOption(
                        context,
                        t('app_auth'),
                        t('app_auth_desc'),
                        Icons.security,
                        twoFactorMethod == 'authenticator',
                        () {
                          setState(() {
                            twoFactorMethod = 'authenticator';
                          });
                          _showTwoFactorSetupDialog(context, 'authenticator', primaryColor, secondaryColor);
                        },
                      ),
                      
                      const SizedBox(height: 12),
                      Text(
                        t('current_method') + ': ${_getAuthMethodName(twoFactorMethod)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthMethodOption(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? Colors.green : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? Colors.green.withOpacity(0.05) : Colors.transparent,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: isSelected ? Colors.green : Colors.grey, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.green : Colors.black,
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
              if (isSelected)
                Icon(Icons.check_circle, color: Colors.green, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _getAuthMethodName(String method) {
    switch (method) {
      case 'sms':
        return t('sms_auth');
      case 'email':
        return t('email_auth');
      case 'authenticator':
        return t('app_auth');
      default:
        return t('sms_auth');
    }
  }

  void _showTwoFactorSetupDialog(BuildContext context, String method, Color primaryColor, Color secondaryColor) {
    String methodName = _getAuthMethodName(method);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${t('setup')} $methodName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (method == 'sms') ...[
              Text(t('sms_setup_desc')),
              const SizedBox(height: 16),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Номер телефона',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
            ],
            if (method == 'email') ...[
              Text(t('email_setup_desc')),
              const SizedBox(height: 16),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Email адрес',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
            if (method == 'authenticator') ...[
              Text(t('app_setup_desc')),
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
                      t('scan_qr_code'),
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
            child: Text(t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$methodName ${t('setup_success')}')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text(t('confirm'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityStatusCard(BuildContext context, Color primaryColor, Color secondaryColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryColor,
            secondaryColor,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.security, color: secondaryColor, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('protection_active'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t('protection_active_desc'),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: Colors.white, size: 30),
        ],
      ),
    );
  }

  Widget _buildSecuritySection(
    BuildContext context,
    String title, 
    IconData icon, 
    Color color, 
    List<Widget> items, 
    Color secondaryColor,
    Color textColor,
  ) {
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
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySwitchItem(
    String title, 
    String subtitle, 
    IconData icon, 
    bool value, 
    Color primaryColor,
    ValueChanged<bool> onChanged,
  ) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: primaryColor, size: 20),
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
                  Switch(
                    value: value,
                    onChanged: (newValue) {
                      setState(() {
                        onChanged(newValue);
                      });
                    },
                    activeColor: primaryColor,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSecurityActionItem(
    String title, 
    String subtitle, 
    IconData icon, 
    Color color, 
    VoidCallback onTap,
  ) {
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
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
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

  Widget _buildEmergencyActionItem(
    BuildContext context,
    String title, 
    String subtitle, 
    IconData icon, 
    Color color, 
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: color.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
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
                        color: color,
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
              Icon(Icons.arrow_forward_ios, size: 16, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyContactCard(BuildContext context, Color primaryColor, Color secondaryColor) {
    return Card(
      elevation: 4,
      color: Colors.red.shade50,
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
                    color: Colors.red.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.phone, color: Colors.red),
                ),
                const SizedBox(width: 12),
                Text(
                  t('emergency_security_service'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '+7 777 123 4567',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              t('support_24_7'),
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('calling_security'))),
                  );
                },
                icon: const Icon(Icons.phone, size: 20),
                label: Text(t('emergency_call')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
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

  // Диалоговые окна для функционала
  void _showLimitSettings(BuildContext context, Color primaryColor, Color secondaryColor) {
    double dailyLimit = 100000.0;
    double operationLimit = 50000.0;
    double monthlyLimit = 300000.0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(t('set_limits')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLimitSlider(
                  t('daily_limit'),
                  dailyLimit,
                  50000,
                  500000,
                  primaryColor,
                  (value) => setState(() => dailyLimit = value),
                ),
                _buildLimitSlider(
                  t('operation_limit'),
                  operationLimit,
                  5000,
                  100000,
                  secondaryColor,
                  (value) => setState(() => operationLimit = value),
                ),
                _buildLimitSlider(
                  t('monthly_limit'),
                  monthlyLimit,
                  100000,
                  1000000,
                  primaryColor,
                  (value) => setState(() => monthlyLimit = value),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t('cancel')),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('limits_saved'))),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: secondaryColor),
                child: Text(t('save'), style: const TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLimitSlider(
    String title, 
    double value, 
    int min, 
    int max, 
    Color color,
    ValueChanged<double> onChanged,
  ) {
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
            activeColor: color,
          ),
          Text('${min} ₸ - ${max} ₸', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showPrivacySettings(BuildContext context, Color primaryColor, Color secondaryColor) {
    Map<String, bool> privacySettings = {
      t('public_profile'): false,
      t('show_balance'): true,
      t('ads_offers'): true,
      t('transaction_history'): false,
      t('geolocation'): true,
    };

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(t('privacy_settings')),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: privacySettings.entries.map((entry) {
                  return SwitchListTile(
                    title: Text(entry.key, style: const TextStyle(fontSize: 14)),
                    value: entry.value,
                    onChanged: (newValue) {
                      setState(() {
                        privacySettings[entry.key] = newValue;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t('cancel')),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('privacy_settings_saved'))),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: secondaryColor),
                child: Text(t('save'), style: const TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEmergencyBlockDialog(BuildContext context, Color primaryColor, Color secondaryColor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('emergency_block')),
        content: Text(t('emergency_block_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t('all_cards_blocked'))),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(t('block'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPasswordChangeDialog(BuildContext context, Color primaryColor, Color secondaryColor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('password_change')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: t('current_password'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: t('new_password'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: t('confirm_password'),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t('password_changed'))),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: secondaryColor),
            child: Text(t('change'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showFraudReportDialog(BuildContext context, Color primaryColor, Color secondaryColor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('fraud_report')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t('fraud_report_desc')),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: t('description'),
                border: const OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t('fraud_report_sent'))),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(t('send'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}