import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:openct/home/events/event_booking_details.dart';
import 'package:http/http.dart' as http;
import 'package:openct/utils/api_urls.dart';
import 'package:openct/utils/global_constants.dart';



class EventBookingResponse {
  final String status;
  final List<EventBooking> eventBookingList;

  EventBookingResponse({required this.status, required this.eventBookingList});

  factory EventBookingResponse.fromJson(Map<String, dynamic> json) {
    return EventBookingResponse(
      status: json['status'],
      eventBookingList: List<EventBooking>.from(
        json['event_booking_list'].map((x) => EventBooking.fromJson(x)),
      ),
    );
  }
}

class EventBooking {
  final int id;
  final int eventId;
  final String eventName;
  final String boockedOn;
  final String eventDate;
  final String venue;
  final String image;
  final List<String> eventTicketType;
  final List<int> noOfTickets;
  final int totalTickets;
  final String status;

  EventBooking({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.boockedOn,
    required this.eventDate,
    required this.venue,
    required this.image,
    required this.eventTicketType,
    required this.noOfTickets,
    required this.totalTickets,
    required this.status,
  });

  factory EventBooking.fromJson(Map<String, dynamic> json) {
    return EventBooking(
      id: json['id'],
      eventId: json['event_id'],
      eventName: json['event_name'],
      boockedOn: json['boocked_on'],
      eventDate: json['event_date'],
      venue: json['venue'],
      image: json['image'],
      eventTicketType: List<String>.from(json['event_ticket_type']),
      noOfTickets: List<int>.from(json['no_of_tickets']),
      totalTickets: json['total_tickets'],
      status: json['status'],
    );
  }
}


class MyEventBookings extends StatefulWidget {
  const MyEventBookings({super.key});

  @override
  State<MyEventBookings> createState() => _MyEventBookingsState();
}

class _MyEventBookingsState extends State<MyEventBookings> with SingleTickerProviderStateMixin{
  late TabController _tabController;
  List<EventBooking> bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    // Simulate API
    await Future.delayed(const Duration(seconds: 2));

    final response = await http.get(Uri.parse('${ApiUrls.bookedEventsListURL}?user_id=${GlobalConstants.userId}'));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      print('RSPONSE DEC');
      print(decoded['status']);
      if(decoded['status']=='1'){
        final data = EventBookingResponse.fromJson(decoded);
        bookings = data.eventBookingList;
      }

      setState(() {
        isLoading = false;
      });

    } else {
      throw Exception('Failed to load event bookings');
    }


  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget buildBookingCard(EventBooking booking) {

    return GestureDetector(
      onTap: (){
        /*Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EventBookingDetails(bookingId: booking.title),
          ),
        );*/

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EventBookingDetails(
               id: booking.id.toString(),
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booked on: ${booking.boockedOn.toString()}',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.eventName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                Text('${booking.totalTickets} Tickets', style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.eventDate.toString(),
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Venue",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Text(
                        booking.venue,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: booking.image,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey.shade200,
                    ),
                    errorWidget: (_, __, ___) => const Icon(Icons.error),
                  ),
                )
              ],
            ),
            const SizedBox(height: 12),

            Column(
              children: List.generate(booking.eventTicketType.length, (index) {
                final type = booking.eventTicketType[index];
                final tickets = booking.noOfTickets[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 1.0),
                  child: Row(
                    children: [
                      Text("$type : $tickets tickets"),
                      const Spacer(),
                      if (index == 0) // Show status only once (optional)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            booking.status,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),


           /* Row(
              children: [
                Text("${booking.ticketType} : ${booking.tickets} tickets"),
                const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:  Text(
                      booking.status,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),*/
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text("My Bookings"),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.black,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.blue,
              tabs: const [
                Tab(text: "Events"),
                Tab(text: "Experts"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                isLoading ? const Center(child: CircularProgressIndicator()) :
                bookings.isEmpty ? const Center(child: Text("No Events Bookings Yet")) : ListView.builder(
                  itemCount: bookings.length,
                  itemBuilder: (_, index) {
                    return buildBookingCard(bookings[index]);
                  },
                ),
                const Center(child: Text("No Bookings Yet")),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
