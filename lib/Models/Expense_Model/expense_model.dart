class ExpenseModel {
  final int? id;
  final int groupId;
  final int userId;
  final String title;
  final double amount;
  final String paidBy;
    DateTime datetime;
  final String groupName;
  final List userIds;

  ExpenseModel({
    this.id,
     this.groupId=0,
     this.title="",
     this.amount=0,
     this.paidBy="",
     DateTime? datetime,
     this.groupName="",
     this.userId=0,
     this.userIds=const []
  }): datetime = datetime ?? DateTime.now();

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id']??0,
      groupId: map['group_id']??0,
      title: map['title']??"",
      amount: map['amount']??0,
      paidBy: map['paid_by']??"",
      datetime: map['datetime'] != null ? DateTime.parse(map['datetime']) : DateTime.now(),

      groupName: map['groupName']??"",
      userId: map['userId']??0,
      userIds: map['usersId'].toString().split(',').map((e) => int.parse(e)).toList(),
    );
  }



  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'group_id': groupId,
      'title': title,
      'amount': amount,
      'paid_by': paidBy,
      'datetime': datetime.toIso8601String(),
      'groupName': groupName,
      'userId': userId,
      'usersId': userIds.join(','),
    };
  }

}