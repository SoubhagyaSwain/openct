
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:openct/utils/app_colors.dart';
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
        json['event_booking_details'].map((x) => EventBooking.fromJson(x)),
      ),
    );
  }
}

class EventBooking {
  final int id;
  final String eventName;
  final String eventDate;
  final String venue;
  final String image;
  final String booking_id;
  final List<String> eventTicketType;
  final List<int> noOfTickets;
  final int totalTickets;
  final String qr;
  final String total_amount;
  final String gst;
  final String grand_total;

  EventBooking({
    required this.id,
    required this.eventName,
    required this.eventDate,
    required this.venue,
    required this.image,
    required this.booking_id,
    required this.eventTicketType,
    required this.noOfTickets,
    required this.totalTickets,
    required this.qr,
    required this.total_amount,
    required this.gst,
    required this.grand_total,
  });

  factory EventBooking.fromJson(Map<String, dynamic> json) {
    return EventBooking(
      id: json['id'],
      eventName: json['event_name'],
      eventDate: json['event_date'],
      venue: json['venue'],
      image: json['image'],
      booking_id: json['booking_id'],
      eventTicketType: List<String>.from(json['event_ticket_type']),
      noOfTickets: List<int>.from(json['no_of_tickets']),
      totalTickets: json['total_tickets'],
      qr: json['qr'],
      total_amount: json['total_amount'].toString(),
      gst: json['gst'].toString(),
      grand_total: json['grand_total'].toString(),
    );
  }
}

class EventBookingDetails extends StatefulWidget {
  final String id;
  const EventBookingDetails({super.key, required this.id});

  @override
  State<EventBookingDetails> createState() => _EventBookingDetailsState();
}

class _EventBookingDetailsState extends State<EventBookingDetails> {

  List<EventBooking> bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    // Simulate API
    await Future.delayed(const Duration(seconds: 2));

    final response = await http.get(Uri.parse('${ApiUrls.bookedTicketDetailsURL}?id=${widget.id}'));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final data = EventBookingResponse.fromJson(decoded);

      setState(() {
        bookings = data.eventBookingList;
        isLoading = false;
      });

    } else {
      throw Exception('Failed to load event bookings');
    }


  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        leading: const BackButton(),
        title: const Text("Booking Details"),
      ),
      body: isLoading ? const Center(child: CircularProgressIndicator()) :ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Ticket Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: Text(bookings[0].eventName, overflow: TextOverflow.ellipsis,
                        maxLines: 2,style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                    Text("${bookings[0].totalTickets} Tickets", style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),

                // Date + Venue
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(bookings[0].eventDate.toString()),
                          const SizedBox(height: 8),
                          const Text("Venue", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                          Text(bookings[0].venue),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: bookings[0].image,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: Colors.grey.shade300),
                        errorWidget: (_, __, ___) => const Icon(Icons.error),
                      ),
                    )
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 32),
                Column(
                  children: List.generate(bookings[0].eventTicketType.length, (index) {
                    final type = bookings[0].eventTicketType[index];
                    final tickets = bookings[0].noOfTickets[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 1.0),
                      child: Center(child: Text("$type : $tickets tickets")),
                    );
                  }),
                ),
               // Center(child: Text("${widget.ticketData['ticketType']} : ${widget.ticketData['tickets']} tickets")),

                const SizedBox(height: 20),

                // QR Code from API image
                Center(
                  child: CachedNetworkImage(
                    imageUrl: bookings[0].qr,
                    width: 120,
                    height: 120,
                    placeholder: (context, url) => const CircularProgressIndicator(),
                    errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50),
                  ),
                ),

                const SizedBox(height: 12),
                Center(
                  child: Text(
                    "Booking Id: ${bookings[0].booking_id}",
                    style: const TextStyle(fontSize: 14),
                  ),
                ),

                const SizedBox(height: 12),
                Center(
                  child: Column(
                    children: const [
                      Icon(Icons.phone, size: 18, color: Colors.grey),
                      SizedBox(height: 2),
                      Text("Contact Support", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Payment Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                summaryRow("Sub - Total", bookings[0].total_amount.toString()),
                const SizedBox(height: 8),

                // Booking Fee & Breakdown
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("GST", style: TextStyle(fontSize: 14)),
                    Text(bookings[0].gst.toString(), style: const TextStyle(fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 4),


                const Divider(height: 32),

                summaryRow("Grand Total", bookings[0].grand_total.toString(), isBold: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}
