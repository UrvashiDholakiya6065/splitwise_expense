import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:splitexpenses_app/Models/Group_Model/group_model.dart';
import 'package:splitexpenses_app/Models/User_Model/user_model.dart';
import 'package:splitexpenses_app/Screens/AddMember_Details/addMember_details.dart';


import '../../Db_Service/db_service.dart';
import '../../Split_Controller/split_controller.dart';

class AddMembers extends StatelessWidget {
  final GroupModel groupModel;

  AddMembers({super.key,required this.groupModel,});

  final controller = Get.find<SplitController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Members'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              onPressed: () async {
                if (controller.formKey.currentState!.validate()) {
                  for (var controllerField in controller.text) {
                    final name = controllerField.text.trim();
                    if (name.isNotEmpty) {
                      final user = UserModel(name: name, groupId: groupModel.id??0,);
                      await DbService.instance.insertUser(user.toMap());
                      Fluttertoast.showToast(
                        msg: "Members added successfully!",);
                    }
                  }
                  Get.off(AddMemberDetails(userModel: UserModel(groupId: groupModel.id??0),));
                  controller.text.clear();
                }
              },

              icon: Icon(Icons.check, color: Color(0xff24bda5)),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Form(
          key: controller.formKey,
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  // textList.clear();
                  controller.add();

                },
                child: Container(
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Color(0xff24bda5)),
                  ),
                  child: Center(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                        shape: BoxShape.circle,
                      ),
                      child: Center(child: Icon(Icons.add)),
                    ),
                  ),
                ),
              ),
              Obx(() {
                return ListView.builder(
                  itemCount: controller.text.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    print(controller.text);
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              focusNode: controller.focusNodes[index],
                              controller: controller.text[index],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your name';
                                }
                                if (value.length <3) {
                                  return 'Please enter more than two character.';
                                }else if(value.length>=17){
                                  return 'You can only add up to 17 members.';
                                }
                                return null;
                              },
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              controller.text.removeAt(index);
                            },
                            icon: Icon(Icons.cancel),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

