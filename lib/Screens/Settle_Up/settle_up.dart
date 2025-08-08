import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';
import 'package:splitexpenses_app/Models/Expense_Model/expense_model.dart';
import 'package:splitexpenses_app/Screens/SplitExpense_Details/splitExpense_details.dart';

import '../../Split_Controller/split_controller.dart';

class SettleUp extends StatelessWidget {
  final ExpenseModel expenseModel;

  SettleUp({super.key, required this.expenseModel});

  final controller = Get.find<SplitController>();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getExpensesByGroup(expenseModel.groupId);
    });

    return Scaffold(
      appBar: AppBar(title: Text('Settle Up')),
      body: Obx(
        () => ListView.builder(
          itemCount: controller.expensesList.length,
          itemBuilder: (context, index) {
            final ex = controller.expensesList[index];

            final date = ex.datetime;

            final formattedDate = DateFormat('d MMM').format(date);

            final splitDate = formattedDate.split(' ');
            return InkWell(
              onTap: () async {
                await controller.loadExpenseSplits(ex.id ?? 0);

                // Get.to(
                //   SplitExpenseScreen(
                //     expenseId: ex.id ?? 0,
                //     totalAmount: ex.amount,
                //     paidBy: ex.paidBy,
                //     dateTime: ex.datetime.toIso8601String(),
                //     userId: userId,
                //     userIds: ex.userIds,
                //   ),
                // );
                Get.to(
                  SplitExpenseScreen(
                    expenseModel: ExpenseModel(
                      id: ex.id,
                      amount: ex.amount,
                      paidBy: ex.paidBy,
                      datetime: ex.datetime,
                      userId: ex.userId,
                      userIds: ex.userIds
                    ),
                  ),
                );
              },
              child: ListTile(
                leading: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Text(splitDate[0]), Text(splitDate[1])],
                ),
                title: Text(ex.title),
                subtitle: Text('${ex.paidBy} paid ₹${ex.amount}'),
                trailing: Text(ex.amount.toString()),
              ),
            );
          },
        ),
      ),
    );
  }
}
