class GroupMembers {
  final String group_id;
  final String user_id;
  final String status;
  final String username;
  final String avatar;

  GroupMembers({required this.group_id, required this.user_id, required this.status, required this.username, required this.avatar});

  factory GroupMembers.fromJson(Map<String, dynamic> json) {
    return GroupMembers(
      group_id: json['group_id'].toString(),
      user_id: json['user_id'],
      status: json['status'],
      username: json['username'],
      avatar: json['avatar'],
    );
  }
}