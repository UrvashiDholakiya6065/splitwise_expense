//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:intl/intl.dart';
//
// import '../../Models/Expense_Split_Model/expense_split_model.dart';
// import '../../Split_Controller/split_controller.dart';
//
// class SplitExpenseScreen extends StatelessWidget {
//   final int expenseId;
//   final double totalAmount;
//   final String paidBy;
//   final String dateTime;
//   final int userId;
//   final List userIds;
//
//   SplitExpenseScreen({
//     required this.expenseId,
//     required this.totalAmount,
//     required this.paidBy,
//     required this.dateTime,
//     required this.userId,
//     required this.userIds,
//   });
//
//   final controller = Get.find<SplitController>();
//
//   @override
//   Widget build(BuildContext context) {
//     final perUserAmount = totalAmount / userIds.length;
//     final parsedDate = DateTime.tryParse(dateTime);
//     final formattedDate =
//     parsedDate != null ? DateFormat('d MMM yyyy').format(parsedDate) : 'Unknown date';
//
//     final involvedUsers = controller.userList
//         .where((user) => userIds.contains(user.id))
//         .toList();
//
//     final List<ExpenseSplitModel> splits = controller.expenseSplits
//         .where((e) => e.expenseId == expenseId)
//         .toList();
//
//     final Map<int, double> paidMap = {
//       for (var s in splits) s.userId: s.amount
//     };
//
//     return Scaffold(
//       appBar: AppBar(title: Text('Split Details')),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("Paid by: $paidBy", style: TextStyle(fontSize: 16)),
//             Text(
//               "Total Amount: ₹${totalAmount.toStringAsFixed(2)}",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             Text("Date: $formattedDate"),
//             SizedBox(height: 20),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: involvedUsers.length,
//                 itemBuilder: (context, index) {
//                   final user = involvedUsers[index];
//                   final paid = paidMap[user.id!] ?? 0.0;
//                   // final balance = paid - perUserAmount;
//                   final balance = paid - perUserAmount;
//
//
//                   String status;
//                   Color statusColor;
//
//                   if (balance > 0) {
//
//                     status = 'Gets back ₹${balance.toStringAsFixed(2)}';
//                     statusColor = Colors.green;
//                   } else if (balance < 0) {
//                     status = 'Owes ₹${(-balance).toStringAsFixed(2)}';
//                     statusColor = Colors.red;
//                   } else {
//                     status = 'Settled up';
//                     statusColor = Colors.black;
//                   }
//
//                   return Card(
//                     elevation: 3,
//                     margin: EdgeInsets.symmetric(vertical: 6),
//                     child: ListTile(
//                       leading: CircleAvatar(
//                         backgroundColor: Colors.teal,
//                         child: Text(
//                           user.name[0].toUpperCase(),
//                           style: TextStyle(color: Colors.white),
//                         ),
//                       ),
//                       title: Text(
//                         user.name,
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       subtitle: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Paid: ₹${paid.toStringAsFixed(2)}'),
//                           Text('Share: ₹${perUserAmount.toStringAsFixed(2)}'),
//                         ],
//                       ),
//                       trailing: Text(
//                         status,
//                         style: TextStyle(
//                           color: statusColor,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:splitexpenses_app/Models/Expense_Model/expense_model.dart';

import '../../Models/Expense_Split_Model/expense_split_model.dart';
import '../../Split_Controller/split_controller.dart';

class SplitExpenseScreen extends StatelessWidget {
  // final int expenseId;
  // final double totalAmount;
  // final String paidBy;
  // final String dateTime;
  // final int userId;
  // final List userIds;
  final ExpenseModel expenseModel;

  SplitExpenseScreen({
    required this.expenseModel
  });

  final controller = Get.find<SplitController>();

  @override
  Widget build(BuildContext context) {
    final perUserAmount = expenseModel.amount / expenseModel.userIds.length;
    final parsedDate = DateTime.tryParse(expenseModel.datetime.toString());
    final formattedDate =
    parsedDate != null ? DateFormat('d MMM yyyy').format(parsedDate) : 'Unknown date';

    final involvedUsers = controller.userList
        .where((user) => expenseModel.userIds.contains(user.id))
        .toList();

    final List<ExpenseSplitModel> splits = controller.expenseSplits
        .where((e) => e.expenseId == expenseModel.id)
        .toList();

    print("Expense Id::::::${expenseModel.id}");
    print("Split data:");
    for (var s in splits) {
      print("User: ${s.userId}, Amount: ${s.amount}");
    }

    final Map<int, double> paidMap = {};
    for (var s in splits) {
      paidMap[s.userId] = (paidMap[s.userId] ?? 0) + s.amount;
      print("PaidMaps ${paidMap[s.userId]}");
    }


    return Scaffold(
      appBar: AppBar(title: Text('Split Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Paid by: ${expenseModel.paidBy}", style: TextStyle(fontSize: 16)),
            Text(
              "Total Amount: ₹${expenseModel.amount.toStringAsFixed(2)}",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text("Date: $formattedDate"),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: involvedUsers.length,
                itemBuilder: (context, index) {
                  final user = involvedUsers[index];
                  final paid = paidMap[user.id!] ?? 0.0;
                  final balance = paid - perUserAmount;
                  print("Paid::::::::::::::::::::::&$paid");
                  print("Belence::::::::::::::::::::::&$balance");

                  String status;
                  Color statusColor;

                  if (balance > 0) {
                    status = 'Gets back ₹${balance.toStringAsFixed(2)}';
                    statusColor = Colors.green;
                  } else if (balance < 0) {
                    status = 'Owes ₹${(-balance).toStringAsFixed(2)}';
                    statusColor = Colors.red;
                  } else {
                    status = 'Settled up';
                    statusColor = Colors.black;
                  }

                  return Card(
                    elevation: 3,
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal,
                        child: Text(
                          user.name[0].toUpperCase(),
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(
                        user.name,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Paid: ₹${paid.toStringAsFixed(2)}'),
                          Text('Share: ₹${perUserAmount.toStringAsFixed(2)}'),
                        ],
                      ),
                      trailing: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
