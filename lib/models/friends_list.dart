class FriendsList {
  final String id;
  final String user_id;
  final String status;
  final String sender_id;
  final String avatar;
  final String user_name;

  FriendsList({required this.id, required this.user_id, required this.status, required this.sender_id, required this.avatar, required this.user_name});

  factory FriendsList.fromJson(Map<String, dynamic> json) {
    return FriendsList(
      id: json['id'].toString(),
      user_id: json['user_id'],
      status: json['status'],
      sender_id: json['sender_id'],
      avatar: json['avatar'],
      user_name: json['user_name'],
    );
  }
}