
class UserModel {
  final int? id;
  final String name;
  final int groupId;
  bool isChecked;

  UserModel({
    this.id,
     this.name='',
    this.groupId=0,
    this.isChecked=false
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ,
      name: map['name'] ?? '',
      groupId: map['groupId'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'groupId': groupId,
    };
  }
}
