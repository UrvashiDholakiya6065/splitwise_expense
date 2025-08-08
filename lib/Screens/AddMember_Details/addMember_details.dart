
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:splitexpenses_app/Models/Group_Model/group_model.dart';
import 'package:splitexpenses_app/Models/User_Model/user_model.dart';
import '../../Split_Controller/split_controller.dart';
import '../Add_Members/add_members.dart';

class AddMemberDetails extends StatelessWidget {
  final UserModel userModel;
  // final String groupName;

  AddMemberDetails({super.key,required this.userModel});

  final SplitController controller = Get.find();
  @override
  Widget build(BuildContext context) {
    controller.getUsersByGroup(userModel.groupId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Members'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Obx(() {
            if (controller.userList.isEmpty) {
              return const Center(child: Text('No members in this group'));
            }
            return SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: controller.userList.length,
                itemBuilder: (context, index) {
                  final user = controller.userList[index];

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(child: Text(user.name)),
                  );
                },
              ),
            );
          }),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(CupertinoIcons.person_2, size: 40, color: Color(0xff24bda5)),
              TextButton(
                onPressed: () {
                  Get.to(() => AddMembers(groupModel: GroupModel(name: "name",id: userModel.groupId),));
                },
                child: const Text(
                  'Add group members',
                  style: TextStyle(fontSize: 20, color: Color(0xff24bda5)),
                ),
              ),
            ],
          ),
        ],
      ),

      floatingActionButton: Obx(() {
        return controller.userList.isNotEmpty
            ? FloatingActionButton(
          onPressed: () {
            print("FAB tapped");
            List<int> userIds = controller.userList.map((user) => user.id!).toList();
            int userId = controller.userList.first.id??0;

            controller.addExpenseBox(
              context,
              controller.userList.length,
              userModel.groupId,
              userId,
              userIds,
            );

            // controller.addExpenseBox(
            //   context,
            //   controller.userList.length,
            //   groupId,
            //   groupName,
            //    0,
            // );
          },
          backgroundColor: const Color(0xff24bda5),
          child: const Icon(CupertinoIcons.line_horizontal_3),
        )
            : const SizedBox();
      }),

    );
  }
}

