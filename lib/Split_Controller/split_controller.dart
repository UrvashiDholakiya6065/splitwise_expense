import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:splitexpenses_app/Models/Expense_Model/expense_model.dart';
import 'package:splitexpenses_app/Models/Group_Model/group_model.dart';
import 'package:splitexpenses_app/Models/User_Model/user_model.dart';
import 'package:splitexpenses_app/Screens/Add_Expense/add_expense.dart';
import 'package:splitexpenses_app/Screens/Settle_Up/settle_up.dart';

import '../Db_Service/db_service.dart';

import '../Models/Expense_Split_Model/expense_split_model.dart';
import '../Screens/Add_Members/add_members.dart';

class SplitController extends GetxController {
  final formKey = GlobalKey<FormState>();
  RxInt selectedIndex = 0.obs;
  final groupNameController = TextEditingController();
  final disController = TextEditingController();
  final expenseController = TextEditingController();
  RxList<GroupModel> groupList = <GroupModel>[].obs;
  RxList<UserModel> userList = <UserModel>[].obs;
  RxList<UserModel> selectedUserList = <UserModel>[].obs;
  RxList<ExpenseModel> expensesList = <ExpenseModel>[].obs;
  RxList<TextEditingController> text = <TextEditingController>[].obs;
  RxBool isChecked = false.obs;
  RxString paidBy = "You".obs;
  var paidUserId = (-1).obs;
  RxList<String> settlementResults = <String>[].obs;
  RxInt selectedExpenseId = 0.obs;
  var focusNodes = <FocusNode>[].obs;
  RxList<ExpenseSplitModel> expenseSplits = <ExpenseSplitModel>[].obs;

  Future<void> loadExpenseSplits(int expenseId) async {
    final splits = await DbService.instance.getExpenseSplitsByExpenseId(
      expenseId,
    );
    expenseSplits.value = splits;
  }

  List<int> selectedUserIds = [];

  Rx<DateTime> selectedDate = DateTime.now().obs;

  //This is my init....................................
  @override
  onInit() async {
    super.onInit();
    await getData();
    await getUserData();
    await getExpenses();
  }

  @override
  void onClose() {
    for (var controller in text) {
      controller.dispose();
    }
    super.onClose();
  }

  void add() {
    text.add(TextEditingController());
    focusNodes.add(FocusNode());

    Future.delayed(Duration(milliseconds: 100), () {
      focusNodes.last.requestFocus();
    });
    update();
  }

  // Bottom Nav tap................................................................
  void onItemTapped(int index) {
    selectedIndex.value = index;
    update();
  }

  //Get Group List...............................................................
  Future<void> getData() async {
    var l = await DbService.instance.getSplit();
    groupList.value = l.map((e) => GroupModel.fromMap(e)).toList();

    print("Group list::::${l.length}--${groupList.length}");
    update();
  }

  //Get User List........................................................................................
  Future<void> getUserData() async {
    var l = await DbService.instance.getUser();
    userList.value = l.map((e) => UserModel.fromMap(e)).toList();

    print("User list::::${l.length}--${userList.length}");
    update();
  }

  Future<void> getExpenses() async {
    var l = await DbService.instance.getExpenses();
    expensesList.value = l.map((e) => ExpenseModel.fromMap(e)).toList();

    print("Expenses list::::${l.length}--${expensesList.length}");
    print(expensesList.length);
    update();
  }

  Future<void> getUsersByGroup(int groupId) async {
    var l = await DbService.instance.getUsersByGroupId(groupId);
    userList.value = l.map((e) => UserModel.fromMap(e)).toList();
    update();
  }

  RxMap<int, bool> selectedUsersMap = <int, bool>{}.obs;

  // // ui maa user select deselect kare tiyare map update kre chhe...................
  // void Selection(int userId, bool isSelected) {
  //   selectedUsersMap[userId] = isSelected;
  // }
  // // Particular user selected chhe ke nthi, te return kre...........................
  // bool isSelected(int userId) {
  //   return selectedUsersMap[userId] ?? false;
  // }

  // bool isSelected(int userId) => selectedUsersMap[userId] ?? false;

  void Selection(int userId, bool selected) {
    selectedUsersMap[userId] = selected;
  }

  void getExpensesByGroup(int groupId) async {
    expensesList.value = await DbService.instance.getExpensesByGroup(groupId);
  }

  addExpenseBox(
    BuildContext context,
    int selectedMemberLength,
    int groupId,
    int userId,
    List<int> userIds,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        print("User IDs for this group: $userIds");
        return AlertDialog(
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This expense will be',
                  style: TextStyle(fontSize: 20),
                ),
                Row(
                  children: [
                    const Text('split with ', style: TextStyle(fontSize: 20)),
                    Text(
                      '$selectedMemberLength people.',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Do you need to add or remove\nanyone from your group before\nyou start adding expenses?',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),

                InkWell(
                  onTap: () {
                    print("User Id ::::::::::::::$userId");
                    Get.back();
                    Get.to(
                      AddExpense(
                        expenseModel: ExpenseModel(
                          groupId: groupId,
                          paidBy: userId.toString(),
                          userId: userId,
                          userIds: userIds,
                        ),
                        // groupId: groupId,
                        // paidBy: userId.toString(),
                        // userId: userId, userIds:userIds,
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xff24bda5),
                    ),
                    child: const Center(
                      child: Text(
                        'Start adding expenses',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                InkWell(
                  onTap: () {
                    Get.back();
                    // Get.to(() => SettleUp(groupId: groupId, userId: userId,));
                    Get.to(
                      () => SettleUp(
                        expenseModel: ExpenseModel(
                          groupId: groupId,
                          userId: userId,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xff24bda5),
                    ),
                    child: const Center(
                      child: Text(
                        'SettleUp Details',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextButton(
                  onPressed: () {
                    Get.back();
                    // Get.to(() => AddMembers(groupId: groupId,));
                    Get.to(
                      () => AddMembers(
                        groupModel: GroupModel(name: "name", id: groupId),
                      ),
                    );
                  },
                  child: const Text(
                    'Edit group members',
                    style: TextStyle(fontSize: 18, color: Color(0xff24bda5)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
