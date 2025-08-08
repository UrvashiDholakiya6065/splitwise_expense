import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:splitexpenses_app/Split_Controller/split_controller.dart';

import '../../Db_Service/db_service.dart';
import '../../Models/Expense_Model/expense_model.dart';
import '../Settle_Up/settle_up.dart';

class EquallySplit extends StatelessWidget {
  // final int groupId;
  // final String description;
  // final double amount;
  // final String paidBy;
  // final DateTime date;
  // final int userId;
  // final List userIds;
  final ExpenseModel expenseModel;
   EquallySplit({super.key, required this.expenseModel});
final controller=Get.find<SplitController>();
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text('Equally Split'),
        actions: [
          IconButton(onPressed: () async {

            final expense = ExpenseModel(
              groupId: expenseModel.groupId,
              title: expenseModel.title,
              amount: expenseModel.amount,
              paidBy: controller.selectedUserList.first.name,
              datetime: expenseModel.datetime,
              groupName: "", userId: expenseModel.userId, userIds: controller.selectedUserList.map((e)=>e.id).toList()
            );

            await DbService.instance.insertExpenses(expense.toMap());
            print("Selected Map :::::::::::${controller.selectedUsersMap}");
            // Get.off(SettleUp(groupId: groupId, userId: userId));
            Get.off(SettleUp(expenseModel: ExpenseModel(groupId: expenseModel.groupId,userId: expenseModel.userId)));
            controller.isChecked.value=false;

          }, icon: Icon(Icons.done)),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          Expanded(
            child: Obx(() {
              if (controller.userList.isEmpty) {
                return const Center(child: Text('No members in this group'));
              }

             return ListView.builder(
                itemCount: controller.userList.length,
                itemBuilder: (context, index) {
                  final user = controller.userList[index];

                  return CheckboxListTile(
                    title: Text(user.name),
                    value: user.isChecked,
                    onChanged: (value) {
                      user.isChecked = value ?? false;
                      controller.userList[index] = user;
                      controller.selectedUserList.removeWhere((u) => u.id == user.id);
                      if (user.isChecked) {
                        controller.selectedUserList.add(user);
                      }
                      print("Selected users: ${controller.selectedUserList.map((e) => e.name).toList()}");
                    },
                  );
                },
              );

            }),
          ),
        ],
      ),
    );
  }
}
