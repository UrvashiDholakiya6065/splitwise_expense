
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:splitexpenses_app/Models/Group_Model/group_model.dart';
import 'package:splitexpenses_app/Models/User_Model/user_model.dart';
import 'package:splitexpenses_app/Screens/AddMember_Details/addMember_details.dart';
import 'package:splitexpenses_app/Screens/Settle_Up/settle_up.dart';

import '../../Db_Service/db_service.dart';
import '../../Split_Controller/split_controller.dart';
import '../Add_Members/add_members.dart';
import '../Create_Group/create_group.dart';

class GroupList extends StatelessWidget {
  GroupList({super.key});
  final controller = Get.put(SplitController());
  @override

  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getData();
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('SplitWise'),
       ),
      body: Column(
        children: [
          Obx(() {
            return controller.groupList.isEmpty
                ? Expanded(child: Center(child: Text('No groups found')))
                : Expanded(
              child: ListView.builder(
                itemCount: controller.groupList.length,
                itemBuilder: (context, index) {
                  final groupName = controller.groupList[index];
                  return InkWell(
                    onTap: () async {
                        Get.to(() => AddMemberDetails(userModel: UserModel(groupId: controller.groupList[index].id??0,  ),));
                        // Get.to(() => Settleup2(groupModel: GroupModel(name: "name",id: controller.groupList[index].id)));
                    },
                    child: Card(
                      child: ListTile(
                        leading: Container(
                          height: 60,
                          width: 90,
                          child: Image.network(
                            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRDk1LSphct7YSUUw7VahpGGHlxVDMgJC8zFQ&s',
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(groupName.name),
                        subtitle: Text('Expenses'),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
          Center(
            child: ElevatedButton(
              onPressed: () {
                Get.to(() => CreateGroup());
              },
              child: Text('Start a new group', style: TextStyle(color: Color(0xff24bda5))),
            ),
          ),
        ],
      ),
    );
  }
}
