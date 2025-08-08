import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:splitexpenses_app/Models/Expense_Model/expense_model.dart';
import 'package:splitexpenses_app/Split_Controller/split_controller.dart';
import 'package:splitexpenses_app/Screens/Add_Expense/add_expense.dart';
import '../Multiple_People_Pay/multiple_people_pay.dart';

class WhoPaid extends StatelessWidget {
  // final int groupId;
  // final int userId;
  // final List userIds;
  // DateTime dateTime;
  final ExpenseModel expenseModel;

  WhoPaid({super.key, required this.expenseModel});

  final controller = Get.find<SplitController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Who Paid?')),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView(
                children:
                    controller.userList.map((user) {
                      return CheckboxListTile(
                        title: Text(user.name),
                        value: controller.paidUserId.value == user.id,
                        onChanged: (val) {
                          controller.paidUserId.value = val! ? user.id! : -1;
                        },
                      );
                    }).toList(),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              List<int> userIds =
                  controller.userList.map((u) => u.id!).toList();

              final paidUser = controller.userList.firstWhereOrNull(
                (u) => u.id == controller.paidUserId.value,
              );

              final paidByName =
                  paidUser?.name ?? controller.userList.first.name;

              Get.off(
                AddExpense(
                  expenseModel: ExpenseModel(
                    groupId: expenseModel.groupId,
                    paidBy: paidByName,
                    userId: expenseModel.userId,
                    userIds: expenseModel.userIds,
                  ),

                  // groupId: groupId,
                  // paidBy: paidByName,
                  // groupName: '',
                  // userId: userId,
                  // userIds: userIds,
                ),
              );
            },
            child: Text("Confirm"),
          ),
          TextButton(
            onPressed: () {
              Get.to(
                // final int groupId;
                // final int userId;
                // final List userIds;
                // DateTime dateTime;
                MultiplePeoplePay(
                  expenseModel: ExpenseModel(
                    groupId: expenseModel.groupId,
                    userId: expenseModel.userId,
                    userIds: expenseModel.userIds,
                    datetime: expenseModel.datetime
                  ),
                ),
              );
            },
            child: Text("Multiple people"),
          ),
        ],
      ),
    );
  }
}
