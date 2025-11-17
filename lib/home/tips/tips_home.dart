
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:story_view/story_view.dart';
import 'package:flutter/material.dart';

import '../../utils/api_urls.dart';

class TipsHome extends StatefulWidget {
  const TipsHome({super.key});

  @override
  State<TipsHome> createState() => _TipsHomeState();
}

class _TipsHomeState extends State<TipsHome> {
  final StoryController _storyController = StoryController();
  List<StoryItem> storyItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchStories();
  }

  Future<void> fetchStories() async {
    var url = Uri.parse('${ApiUrls.tipsListURL}?cat_id=2');
  //  print('Tips List URL $url');

    var response = await http.get(url);
   // print("Tips List Response : ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == "1") {
        final stories = data['stories'] as List;
        storyItems = stories.map((story) {
          return StoryItem.pageImage(
            url: story['image'],
            controller: _storyController,
            duration: Duration(seconds: 6),
            caption: Text("Story ID: ${story['id']}"),
          );
        }).toList();
      }
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : StoryView(
        storyItems: storyItems,
        controller: _storyController,
        onComplete: () => Navigator.of(context).pop(),
        onVerticalSwipeComplete: (direction) {
          if (direction == Direction.down) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }
}
