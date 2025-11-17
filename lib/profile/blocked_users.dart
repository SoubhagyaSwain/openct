import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:openct/utils/api_urls.dart';
import 'package:openct/utils/app_colors.dart';
import 'package:openct/utils/global_constants.dart';

class BlockedAccountsScreen extends StatefulWidget {
  const BlockedAccountsScreen({super.key});

  @override
  State<BlockedAccountsScreen> createState() => _BlockedAccountsScreenState();
}

class _BlockedAccountsScreenState extends State<BlockedAccountsScreen> {
  List<dynamic> blockedUsers = [];
  bool isLoading = true;



  @override
  void initState() {
    super.initState();
    fetchBlockedUsers();
  }

  Future<void> fetchBlockedUsers() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(Uri.parse('${ApiUrls.blockedUsersListURL}?user_id=${GlobalConstants.userId}'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == '1') {
          setState(() {
            blockedUsers = data['blocked_account'];
          });
        } else {
          setState(() {
            blockedUsers = [];
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching blocked users: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> unblockUser(int userId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unblock User'),
        content: const Text('Are you sure you want to unblock this user?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Unblock')),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      String url = '${ApiUrls.unblockUserURL}?user_id=${GlobalConstants.userId}&blocked_user_id=$userId';
      debugPrint('Unblocking user URL: $url');
      final response = await http.get(Uri.parse(url));
      debugPrint('Unblocking user Response: ${response.body}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == '2') {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User unblocked')));
          fetchBlockedUsers(); // Refresh list
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Unblock failed')));
        }
      }
    } catch (e) {
      debugPrint('Error unblocking user: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Blocked Accounts')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : blockedUsers.isEmpty
          ? const Center(child: Text('No blocked accounts yet'))
          : ListView.builder(
        itemCount: blockedUsers.length,
        itemBuilder: (context, index) {
          final user = blockedUsers[index];
          return ListTile(
            contentPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
            leading: CircleAvatar(
              backgroundImage: NetworkImage(user['avatar']),
            ),
            title: Text(user['user_name']),
            trailing: ElevatedButton(
              onPressed: () => unblockUser(user['id']),
              style: ElevatedButton.styleFrom(
                backgroundColor: appColor,
              ),
              child: const Text('Unblock', style: TextStyle(color: Colors.white),),
            ),
          );
        },
      ),
    );
  }
}