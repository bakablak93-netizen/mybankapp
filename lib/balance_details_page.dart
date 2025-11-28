import 'package:flutter/material.dart';
import 'investments_page.dart';
import 'credits_page.dart';
import 'bank_deposits_screen.dart';
import 'cards_creation_screen.dart';

class BalanceDetailsPage extends StatelessWidget {
  final String Function(String) t;
  final double balance;
  final double deposit;
  final Function(Map<String, dynamic>) onAddToHistory;
  final List<Map<String, dynamic>> userDeposits;
  final List<Map<String, dynamic>> userInvestments;
  final List<Map<String, dynamic>> userCredits;
  final Function(Map<String, dynamic>) onAddDeposit;
  final List<Map<String, dynamic>> userCards;
  final Function(Map<String, dynamic>) onAddCard;

  const BalanceDetailsPage({
    super.key,
    required this.t,
    required this.balance,
    required this.deposit,
    required this.onAddToHistory,
    required this.userDeposits,
    required this.userInvestments,
    required this.userCredits,
    required this.onAddDeposit,
    required this.userCards,
    required this.onAddCard,
  });

  final Color _primaryColor = const Color(0xFF00C6FF);
  final Color _secondaryColor = const Color(0xFF0072FF);
  final Color _backgroundColor = const Color(0xFFF5F7FA);
  final Color _textColor = const Color(0xFF2D3748);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали баланса'),
        backgroundColor: _secondaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: _backgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBalanceCard(
                      'Общий баланс',
                      '${balance.toStringAsFixed(0)} ₸',
                      Icons.account_balance_wallet,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    _buildSectionTitle('Карты'),
                    const SizedBox(height: 6),
                    
                    // Отображение всех карт пользователя
                    if (userCards.isEmpty)
                      _buildEmptyItem(context, 'Нет активных карт', Icons.credit_card, _navigateToCardsCreation)
                    else
                      ...userCards.map((card) => 
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildCardItem(
                            context,
                            '${card['title']} •••• ${_getLastFourDigits(card['cardNumber'])}',
                            '${(card['balance'] ?? 0).toStringAsFixed(0)} ₸',
                            Icons.credit_card,
                            _getCardGradient(card['type']),
                            card['title'],
                          ),
                        )
                      ).toList(),
                    
                    const SizedBox(height: 20),
                    
                    _buildSectionTitle('Депозиты'),
                    const SizedBox(height: 6),
                    if (userDeposits.isEmpty)
                      _buildEmptyItem(context, 'Нет активных депозитов', Icons.savings, _navigateToDeposits)
                    else
                      ...userDeposits.map((deposit) => 
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildDepositItem(
                            context,
                            deposit['title'] ?? 'Депозит',
                            '${(deposit['currentAmount'] ?? 0).toStringAsFixed(0)} ₸',
                            '+${((deposit['currentAmount'] ?? 0) - (deposit['initialAmount'] ?? 0)).toStringAsFixed(0)} ₸ доход',
                            Icons.savings,
                          ),
                        )
                      ).toList(),
                    
                    const SizedBox(height: 20),
                    
                    _buildSectionTitle('Инвестиции'),
                    const SizedBox(height: 6),
                    if (userInvestments.isEmpty)
                      _buildEmptyItem(context, 'Нет активных инвестиций', Icons.trending_up, _navigateToInvestments)
                    else
                      ...userInvestments.where((investment) => (investment['currentAmount'] ?? 0) > 0).map((investment) => 
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildInvestmentItem(
                            context,
                            investment['title'] ?? 'Инвестиция',
                            '${(investment['currentAmount'] ?? 0).toStringAsFixed(0)} ₸',
                            '+${(investment['growth'] ?? 0).toStringAsFixed(0)} ₸ рост',
                            Icons.trending_up,
                          ),
                        )
                      ).toList(),

                    const SizedBox(height: 20),
                    
                    _buildSectionTitle('Кредиты'),
                    const SizedBox(height: 6),
                    if (userCredits.isEmpty)
                      _buildEmptyItem(context, 'Нет активных кредитов', Icons.credit_card, _navigateToCredits)
                    else
                      ...userCredits.map((credit) => 
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildCreditItem(
                            context,
                            credit['title'] ?? 'Кредит',
                            '${(credit['remaining'] ?? 0).toStringAsFixed(0)} ₸',
                            '${(credit['nextPayment'] ?? 0).toStringAsFixed(0)} ₸ платеж',
                            Icons.credit_card,
                          ),
                        )
                      ).toList(),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _getLastFourDigits(String cardNumber) {
    if (cardNumber.length >= 4) {
      return cardNumber.substring(cardNumber.length - 4);
    }
    return cardNumber;
  }

  List<Color> _getCardGradient(String type) {
    switch (type) {
      case 'iron':
        return [Color(0xFF808080), Color(0xFFA9A9A9), Color(0xFFC0C0C0)];
      case 'travel':
        return [Color(0xFFFFD700), Color(0xFFFFEC8B), Color(0xFFFFFF00)];
      case 'dragon':
        return [Color(0xFF000000), Color(0xFF2F4F4F), Color(0xFF696969)];
      case 'classical':
        return [Color(0xFF2196F3), Color(0xFF03A9F4), Color(0xFF00BCD4)];
      default:
        return [Color(0xFFFFD700), Color(0xFFFFEC8B)];
    }
  }

  void _navigateToCardsCreation(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => CardsCreationScreen(
        t: t,
        onAddToHistory: onAddToHistory,
        onAddCard: onAddCard,
      )
    ));
  }

  void _navigateToDeposits(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => BankDepositsScreen(
        t: t,
        onAddToHistory: onAddToHistory,
        userDeposits: userDeposits,
        onAddDeposit: onAddDeposit,
      ),
    ));
  }

  void _navigateToInvestments(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => InvestmentsPage(
        t: t,
        onAddToHistory: onAddToHistory,
        balance: balance,
        userInvestments: userInvestments,
        onAddInvestment: (investment, amount) {},
      ),
    ));
  }

  void _navigateToCredits(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => CreditsPage(
        t: t,
        onAddToHistory: onAddToHistory,
      ),
    ));
  }

  void _navigateToCards(BuildContext context) {
    // Можно оставить заглушку или сделать навигацию к деталям карты
    Navigator.push(context, MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: const Text('Мои карты'),
          backgroundColor: _secondaryColor,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Детали карты', style: TextStyle(fontSize: 20)),
        ),
      ),
    ));
  }

  Widget _buildEmptyItem(BuildContext context, String text, IconData icon, Function(BuildContext) onTap) {
    return GestureDetector(
      onTap: () => onTap(context),
      child: Container(
        width: double.infinity,
        height: 80,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.grey, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: const TextStyle(
                      color: Colors.grey, 
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Нажмите чтобы открыть',
                    style: TextStyle(
                      color: _secondaryColor, 
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(String title, String amount, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _primaryColor,
            _secondaryColor,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  amount,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: _textColor,
        ),
      ),
    );
  }

  Widget _buildCardItem(BuildContext context, String title, String amount, IconData icon, List<Color> gradientColors, String cardType) {
    return GestureDetector(
      onTap: () => _navigateToCards(context),
      child: Container(
        width: double.infinity,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    amount,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cardType,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 11,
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

  Widget _buildDepositItem(BuildContext context, String title, String amount, String profit, IconData icon) {
    return GestureDetector(
      onTap: () => _navigateToDeposits(context),
      child: Container(
        width: double.infinity,
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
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
              child: Icon(icon, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    profit,
                    style: const TextStyle(
                      color: Colors.green, 
                      fontSize: 12,
                      fontWeight: FontWeight.w500
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvestmentItem(BuildContext context, String title, String amount, String growth, IconData icon) {
    return GestureDetector(
      onTap: () => _navigateToInvestments(context),
      child: Container(
        width: double.infinity,
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.orange.shade600,
                    Colors.orange.shade400,
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    growth,
                    style: const TextStyle(
                      color: Colors.green, 
                      fontSize: 12,
                      fontWeight: FontWeight.w500
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditItem(BuildContext context, String title, String amount, String payment, IconData icon) {
    return GestureDetector(
      onTap: () => _navigateToCredits(context),
      child: Container(
        width: double.infinity,
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.red.shade600,
                    Colors.red.shade400,
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    payment,
                    style: const TextStyle(
                      color: Colors.red, 
                      fontSize: 12,
                      fontWeight: FontWeight.w500
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
          ],
        ),
      ),
    );
  }
}