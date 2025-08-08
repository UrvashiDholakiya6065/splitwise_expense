class ExpenseSplitModel {
  final int? id;
  final int? expenseId;
  final int userId;
  final double amount;
  final List userIds;

  ExpenseSplitModel({
    this.id,
     required this.expenseId,
    required this.userId,
    required this.amount,
    required this.userIds
  });

  factory ExpenseSplitModel.fromMap(Map<String, dynamic> map) {
    return ExpenseSplitModel(
      id: map['id'],
      expenseId: map['expense_id'],
      userId: map['user_id'],
      amount: map['amount'], userIds: map['userIds'].toString().split(',').map((e) => int.parse(e)).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'expense_id': expenseId,
      'user_id': userId,
      'amount': amount,
      'userIds':userIds.join(','),
    };
  }
}

