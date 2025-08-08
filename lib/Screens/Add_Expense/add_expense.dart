import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:splitexpenses_app/Models/Expense_Model/expense_model.dart';
import 'package:splitexpenses_app/Models/Expense_Split_Model/expense_split_model.dart';
import 'package:splitexpenses_app/Screens/Equally_Split/equally_split.dart';
import 'package:splitexpenses_app/Screens/Who_Paid/who_paid.dart';
import 'package:splitexpenses_app/Split_Controller/split_controller.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../Db_Service/db_service.dart';
import '../Settle_Up/settle_up.dart';

class AddExpense extends StatelessWidget {
  // final int groupId;
  // final String paidBy;
  // final int userId;
  // final List<int> userIds;
  final ExpenseModel expenseModel;

  AddExpense({
    super.key,
    required this.expenseModel
  });

  final controller = Get.find<SplitController>();


  @override
  Widget build(BuildContext context) {
    final paidUser = controller.userList.firstWhereOrNull(
          (u) => u.id == controller.paidUserId.value,
    );

    final paidByName = paidUser?.name ?? controller.userList.first.name;
    final paidByUserId = paidUser?.id?? controller.userList.first.id;

    final date = controller.selectedDate.value;
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Expenses'),
        actions: [
          Row(
            children: [
              // IconButton(onPressed: (){
              //
              // }, icon: Icon(Icons.calendar_month)),
              IconButton(
                onPressed: () async {
                  print("User Ids:::::::::${expenseModel.userIds}");
                  print(
                    "Group name  2 :--${controller.groupNameController.text}",
                  );
                  print("Description: ${controller.disController.text}");
                  print("Expense: ${controller.expenseController.text}");
                  // print("Selected Date: ${controller.selectedDate.value}");
                  final description = controller.disController.text.trim();
                  final expenseText = controller.expenseController.text.trim();
                  final grop = controller.groupNameController.text.trim();
                  // final paidBy =paidBy
                  final date = controller.selectedDate.value;
                  final amount = double.tryParse(expenseText);
                  // final expenseText = controller.expenseController.text.trim();

                  final expenseAmount = double.tryParse(expenseText);
                  final formattedDate = DateFormat('d MMM yyyy').format(date);
                  // final splitDate = formattedDate.split(' ');
                  final expense = ExpenseModel(
                    id: expenseModel.id,
                    groupId: expenseModel.groupId,
                    title: description,
                    amount: amount!.toDouble(),
                    paidBy: paidByName,
                    datetime: date,
                    groupName: grop,
                    userId: paidByUserId??0,
                    userIds: expenseModel.userIds,
                  );

                  final expenseId = await DbService.instance.insertExpenses(
                      expense.toMap());

                  final expenseSplit = ExpenseSplitModel(expenseId: expenseId,
                      userId: paidByUserId??0,
                      amount: amount,
                      userIds: expenseModel.userIds);
                  await DbService.instance.insertExpenseSplit(
                      expenseSplit.toMap());

                  Fluttertoast.showToast(
                    msg: "Expense added successfully!",);
                  controller.disController.clear();
                  controller.expenseController.clear();
                  controller.paidBy.value = "You";
                  // Get.to(SettleUp(groupId: expenseModel.groupId, userId: expenseModel.userId));
                  Get.to(SettleUp(expenseModel: ExpenseModel(
                      groupId: expenseModel.groupId,
                      userId: expenseModel.userId),));
                  },
                icon: Icon(Icons.check, color: Color(0xff24bda5)),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Obx(
                    () =>
                    TableCalendar(
                      firstDay: DateTime.utc(2000, 1, 1),
                      lastDay: DateTime.now(),
                      focusedDay: controller.selectedDate.value,
                      selectedDayPredicate:
                          (day) =>
                          isSameDay(controller.selectedDate.value, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        controller.selectedDate.value = selectedDay;
                      },
                      calendarStyle: CalendarStyle(
                        selectedDecoration: BoxDecoration(
                          color: Color(0xff24bda5),
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      border: Border.all(color: Color(0xff24bda5)),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(Icons.notes_sharp),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Enter Description'),
                          TextFormField(
                            controller: controller.disController,
                            decoration: InputDecoration(
                              hintText: "Enter Description",
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      border: Border.all(color: Color(0xff24bda5)),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(Icons.currency_rupee),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Enter Expense'),
                          TextFormField(
                            controller: controller.expenseController,
                            keyboardType: TextInputType.numberWithOptions(),
                            decoration: InputDecoration(
                              hintText: "Enter Expense",
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Paid by'),
                SizedBox(width: 10),

                // InkWell(
                //   onTap: () {
                //     Get.to(WhoPaid(groupId: groupId,));
                //   },
                //   child: Container(
                //     height: 30,
                //     width: 50,
                //     decoration: BoxDecoration(
                //       color: Colors.white,
                //       borderRadius: BorderRadius.circular(5),
                //       border: Border.all(),
                //     ),
                //     child: Center(child:Text(paidBy)
                //     ),
                //   ),
                // ),
                InkWell(
                  onTap: () {
                    Get.to(
                          () =>
                      // final int groupId;
                      // final int userId;
                      // final List userIds;
                      // DateTime dateTime;
                      // WhoPaid(
                      //   groupId: expenseModel.groupId,
                      //   userId: expenseModel.userId,
                      //   userIds: expenseModel.userIds, dateTime: date,
                      // ),
                      WhoPaid(
                        expenseModel: ExpenseModel(
                            groupId: expenseModel.groupId,
                            userId: expenseModel.userId,
                            userIds: expenseModel.userIds,
                          datetime: expenseModel.datetime
                        ),
                      ),
                    );
                  },
                  child: Container(

                    height: 30,
                    // width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8.0, right: 8),
                        child: Text(paidByName),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 10),
                Text('and split'),
                SizedBox(width: 10),
                InkWell(
                  onTap: () {
                    final expenseText = controller.expenseController.text
                        .trim();
                    final amount = double.tryParse(expenseText);
                    Get.to(
                      EquallySplit(
                        expenseModel: ExpenseModel(
                          groupId: expenseModel.groupId,
                          title: expenseModel.title,
                          amount: amount!.toDouble(),
                          paidBy: paidByName,
                          datetime: expenseModel.datetime,
                          userId: expenseModel.userId,
                          userIds: expenseModel.userIds
                        ),
                        // groupId: expenseModel.groupId,
                        // description: controller.disController.text.trim(),
                        // amount: amount!.toDouble(),
                        // paidBy: paidByName,
                        // date: date,
                        // userId: expenseModel.userId,
                        // userIds: expenseModel.userIds,
                      ),
                    );
                  },
                  child: Container(
                    height: 30,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(),
                    ),
                    child: Center(child: Text('equally')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
