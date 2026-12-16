class DashboardData {
  const DashboardData({required this.customerName, required this.balance, required this.cardName, required this.lastFour, required this.expiry, required this.identityStatus});
  final String customerName;
  final double balance;
  final String cardName;
  final String lastFour;
  final String expiry;
  final String identityStatus;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final card = json['card'] as Map<String, dynamic>;
    return DashboardData(
      customerName: (json['customer'] as Map<String, dynamic>)['name'] as String,
      balance: (json['balance'] as num).toDouble(),
      cardName: card['name'] as String,
      lastFour: card['lastFour'] as String,
      expiry: card['expiry'] as String,
      identityStatus: json['identityStatus'] as String,
    );
  }
}
