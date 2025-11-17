import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

import '../../utils/api_urls.dart';
import '../music/audio_players_screen.dart';

class MindSpaceHome extends StatefulWidget {
  const MindSpaceHome({super.key});

  @override
  State<MindSpaceHome> createState() => _MindSpaceHomeState();
}

class _MindSpaceHomeState extends State<MindSpaceHome> {
  bool isLoading = true;
  List musicList = [];

  @override
  void initState() {
    super.initState();
    fetchMusicData();
  }

  Future<void> fetchMusicData() async {
    var url = Uri.parse('${ApiUrls.musicListURL}?cat_id=4');
   // print('Music List URL $url');

    var response = await http.get(url);
  //  print("Music List Response : ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == "1") {
        setState(() {
          musicList = data['music_list'];
          isLoading = false;
        });
      }
    } else {
      // Handle error
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(),
        title: Text("Mind Space"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: isLoading ? buildShimmer() : buildMusicGrid(),
      ),
    );
  }

  Widget buildMusicGrid() {
    return GridView.builder(
      itemCount: musicList.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        final item = musicList[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AudioPlayerScreen(
                  title: item['music_title'],
                  imageUrl: item['screen_image'],
                  audioUrl: item['audio'],
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.bottomLeft,
              children: [
                CachedNetworkImage(
                  imageUrl: item['thumbnail_image'],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: (_, __) => Container(color: Colors.grey[300]),
                  errorWidget: (_, __, ___) => Icon(Icons.error),
                ),
                /*Container(
                  width: double.infinity,
                  color: Colors.black.withOpacity(0.4),
                  padding: EdgeInsets.all(8),
                  child: Text(
                    item['music_title'],
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )*/
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildShimmer() {
    return GridView.builder(
      itemCount: 6,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
