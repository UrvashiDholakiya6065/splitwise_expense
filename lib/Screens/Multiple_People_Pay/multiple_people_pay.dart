
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:splitexpenses_app/Screens/Settle_Up/settle_up.dart';
import 'package:splitexpenses_app/Split_Controller/split_controller.dart';

import '../../Db_Service/db_service.dart';
import '../../Models/Expense_Model/expense_model.dart';
import '../../Models/Expense_Split_Model/expense_split_model.dart';

class MultiplePeoplePay extends StatelessWidget {
  // final int groupId;
  // final int userId;
  // final List userIds;
  // DateTime dateTime;
  final ExpenseModel expenseModel;

  MultiplePeoplePay({super.key, required this.expenseModel,});
  final controller = Get.find<SplitController>();
  final List<TextEditingController> controllers = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Enter paid amounts'),
        actions: [
          IconButton(
            icon: Icon(Icons.check, color: Color(0xff24bda5)),
            onPressed: () async {
              double totalAmount = double.tryParse(controller.expenseController.text.trim()) ?? 0;
              if (totalAmount <= 0) {
                Get.snackbar("Error", "Please enter a valid expense amount.");
                return;
              }

              Map<int, double> paidMap = {};
              double totalPaid = 0;

              for (int i = 0; i < controller.userList.length; i++) {
                final user = controller.userList[i];
                double paid = double.tryParse(controllers[i].text.trim()) ?? 0;
                paidMap[user.id!] = paid;
                totalPaid = paid;
              }

              // if (totalPaid != totalAmount) {
              //   Get.snackbar("Mismatch", "Paid total ₹$totalPaid doesn't match total expense ₹$totalAmount");
              //   return;
              // }

              final expenseData = ExpenseModel(
                groupId: expenseModel.groupId,
                title: "Shared Expense",
                amount: totalAmount,
                paidBy: "Multiple",
                datetime: expenseModel.datetime,
                groupName: "",
                userId: expenseModel.userId,
                userIds: expenseModel.userIds,
              );

              await DbService.instance.insertExpenses(expenseData.toMap());

              final expenses = await DbService.instance.getExpensesByGroup(expenseModel.groupId);
              final lastExpense = expenses.isNotEmpty ? expenses.last : null;
              if (lastExpense == null || lastExpense.id == null) {
                Get.snackbar("Error", "Failed to save expense");
                return;
              }
              final expenseId = lastExpense.id!;
              double perUserShare = totalAmount / controller.userList.length;

              Map<int, double> balances = {};
              for (var user in controller.userList) {
                double paid = paidMap[user.id!] ?? 0;
                double balance = paid - perUserShare;

                balances[user.id!] = balance;

                await DbService.instance.insertExpenseSplit(
                  ExpenseSplitModel(
                    userId: user.id!,
                    amount: paid,
                    userIds: expenseModel.userIds,
                    expenseId: expenseId,
                  ).toMap(),
                );
              }


              Map<int, double> highPayUser = {};
              Map<int, double> lawPayUser = {};

              balances.forEach((userId, balance) {
                if (balance > 0) highPayUser[userId] = balance;
                if (balance < 0) lawPayUser[userId] = -balance;
              });
              List<String> settlements = [];

              for (int lawPayUserId in lawPayUser.keys) {
                double owe = lawPayUser[lawPayUserId]!;

                for (int highPayUserId in highPayUser.keys) {
                  double getBack = highPayUser[highPayUserId]!;
                  if (owe == 0) break;
                  if (getBack == 0) continue;

                  double transfer = owe < getBack ? owe : getBack;

                  String debtorName = controller.userList.firstWhere((u) => u.id == lawPayUserId).name;
                  String creditorName = controller.userList.firstWhere((u) => u.id == highPayUserId).name;

                  settlements.add("$debtorName owes $creditorName ₹${transfer.toStringAsFixed(2)}");

                  highPayUser[highPayUserId] = getBack - transfer;
                  lawPayUser[lawPayUserId] = owe - transfer;
                  owe = transfer;
                }
              }

              controller.settlementResults.value = settlements;
              Get.off(SettleUp(expenseModel: ExpenseModel(groupId: expenseModel.groupId),));
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.userList.isEmpty) {
          return const Center(child: Text('No members in this group'));
        }
        if (controllers.length != controller.userList.length) {
          controllers.clear();
          for (int i = 0; i < controller.userList.length; i++) {
            controllers.add(TextEditingController());
          }
        }

        return ListView.builder(
          itemCount: controller.userList.length,
          itemBuilder: (context, index) {
            final user = controller.userList[index];
            return ListTile(
              title: Text(user.name),
              trailing: SizedBox(
                width: 100,
                child: TextFormField(
                  controller: controllers[index],
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Amount',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}