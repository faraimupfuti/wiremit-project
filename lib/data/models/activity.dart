/// A single mock account activity item.
class Activity {
  const Activity({required this.id, required this.merchant, required this.date, required this.amount, required this.status});
  final int id;
  final String merchant;
  final DateTime date;
  final double amount;
  final String status;
}
