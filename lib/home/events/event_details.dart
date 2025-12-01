import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:openct/home/events/event_tickets.dart';
import 'package:openct/home/events/video_player_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../profile/web_views.dart';
import 'events_home.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_colors.dart';

class EventDetails extends StatefulWidget {
  final Event event;
  const EventDetails({super.key, required this.event});

  @override
  State<EventDetails> createState() => _EventDetailsState();
}

class _EventDetailsState extends State<EventDetails> {

  bool dataLoaded = false;
  String age = '';
  String thumbnail_image = '';
  String video_link = '';
  String languages = '';
  String about = '';
  String terms_conditions = '';
  String map_location = '';



  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callLoadEventDetailsAPI();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("DETAILS"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.share, color: appColor,),
            onPressed: () {
              shareEvent();
            },
          ),
        ],
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: dataLoaded ? SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Video/Image
            Stack(
              children: [
                Image.network(
                  thumbnail_image,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
                /*Positioned.fill(
                  child: Center(
                    child: IconButton(icon: Icon(Icons.play_circle_fill, size: 64, color: Colors.white), onPressed: (){
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => YouTubePlayerScreen(videoUrl: video_link.isEmpty ? 'https://www.youtube.com/watch?v=JWLdmc9NOwE' : video_link),
                        ),
                      );
                    },),
                  ),
                )*/
              ],
            ),

            // Event Details
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.event.title,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Row(children: [
                    Icon(Icons.calendar_today, size: 18),
                    SizedBox(width: 6),
                    Text(widget.event.date)
                  ]),
                  SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.people, size: 18),
                    SizedBox(width: 6),
                    Text(age)
                  ]),
                  SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.language, size: 18),
                    SizedBox(width: 6),
                    Text(languages)
                  ]),
                  SizedBox(height: 8),
                  GestureDetector(
                    onTap: ()async{
                      final Uri url = Uri.parse(map_location);

                      if (await canLaunchUrl(url)) {
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                      } else {
                      throw 'Could not launch $url';
                      }
                    },
                    child: Row(children: [
                      Icon(Icons.location_on, color: Colors.red, size: 20),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          widget.event.location,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold
                          ),
                        ),
                      ),


                    ]),
                  ),

                  SizedBox(height: 24),

                  // About Section
                  Text("About", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Html(
                    data: about,
                    style: {
                      "body": Style(fontSize: FontSize(14)),
                    },
                  ),
                  /*ListView.builder(
                    itemCount: aboutList.length,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Icon(Icons.circle, size: 6),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                aboutList[index],
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),*/
                  SizedBox(height: 16),

                  // What's Included
              /*    Text("What’s Included", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  ...whatsIncludedList.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Icon(Icons.circle, size: 6),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
                  SizedBox(height: 16),
*/
                  // Terms & Conditions
                  Text("Terms & Conditions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Html(
                    data: terms_conditions,
                    style: {
                      "body": Style(fontSize: FontSize(14)),
                    },
                  ),
                /*ListView.builder(
                  itemCount: termsList.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Icon(Icons.circle, size: 6),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              termsList[index],
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),*/

                SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ) : _buildEventShimmer(),

      // Book Now Bottom Bar
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey.shade300)),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("₹${widget.event.price}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton(
                onPressed: () {
                  /*Get.to(()=>AppWebViews(
                      url: "https://openct.co/events.php",
                      title:'OpenCT'
                  ));*/

                  Get.to(()=>EventTickets(event : widget.event));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text("Book Now", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void shareEvent(){
     String title = widget.event.title; // Replace with your actual app link
     String message = '\non  ${widget.event.date} at ${widget.event.location}\nLocation : $map_location';
     String book = '\nBook Tickets Now : https://play.google.com/store/apps/details?id=com.open.ct.openct';
    Share.share(title+message+book);
  }

  Future<void> callLoadEventDetailsAPI() async {
    var url = Uri.parse('${ApiUrls.eventDetailsURL}?id=${widget.event.id}');
    //print('BANNERS URL $url');

    var response = await http.get(url);
    print("EVENT DETAILS RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['events'];
        if (dataList.isNotEmpty) {
          age = dataList[0]['age'].toString();
          thumbnail_image = dataList[0]['thumbnail_image'].toString();
          video_link = dataList[0]['video_link'].toString();
          languages = dataList[0]['languages'].toString();
          about = dataList[0]['about'].toString();
          terms_conditions = dataList[0]['terms_conditions'].toString();
          map_location = dataList[0]['map_location'].toString();
        }
        setState(() {
          dataLoaded = true;
        });
      }


    }
  }

  Widget _buildEventShimmer(){
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Stack(
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.grey,
                ),
                Positioned.fill(
                  child: Center(
                    child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white),
                  ),
                )
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  shimmerBox(height: 18, width: 220),
                  SizedBox(height: 10),
                  Row(children: [
                    Icon(Icons.calendar_today, size: 18, color: Colors.grey[400]),
                    SizedBox(width: 6),
                    shimmerBox(width: 120)
                  ]),
                  SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.people, size: 18, color: Colors.grey[400]),
                    SizedBox(width: 6),
                    shimmerBox(width: 40)
                  ]),
                  SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.language, size: 18, color: Colors.grey[400]),
                    SizedBox(width: 6),
                    shimmerBox(width: 160)
                  ]),
                  SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.location_on, size: 18, color: Colors.grey[400]),
                    SizedBox(width: 6),
                    Expanded(child: shimmerBox(width: double.infinity))
                  ]),
                  SizedBox(height: 24),

                  shimmerBox(height: 18, width: 160),
                  SizedBox(height: 5),
                  ...List.generate(3, (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: bulletLine(),
                  )),

                  SizedBox(height: 16),
                  shimmerBox(height: 18, width: 160),
                  SizedBox(height: 5),
                  ...List.generate(3, (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: bulletLine(width: 220),
                  )),

                  SizedBox(height: 16),
                  shimmerBox(height: 18, width: 160),
                  SizedBox(height: 5),
                  ...List.generate(3, (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: bulletLine(width: 200),
                  )),

                  SizedBox(height: 100),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget shimmerBox({double height = 16, double width = 100}) {
    return Container(
      height: height,
      width: width,
      color: Colors.grey[300],
    );
  }

  Widget bulletLine({double width = 250}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Icon(Icons.circle, size: 6, color: Colors.grey[400]),
        ),
        SizedBox(width: 8),
        Expanded(child: shimmerBox(height: 14, width: width)),
      ],
    );
  }
}

/*

i am getting html text in about
it is showing html tags in
Text(
                    about,
                    softWrap: true,
                    style: TextStyle(fontSize: 14),
                  ),
how to resolve it

*/
