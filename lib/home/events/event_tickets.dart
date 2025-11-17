import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../models/ticket_model.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_colors.dart';
import 'event_payment_preview.dart';
import 'events_home.dart';



class EventTickets extends StatefulWidget {
  final Event event;
  const EventTickets({super.key, required this.event});

  @override
  State<EventTickets> createState() => _EventTicketsState();
}

class _EventTicketsState extends State<EventTickets> {
  List<Ticket> tickets = [];
  int GST_AMOUNT=0;

  @override
  void initState() {
    super.initState();
    //fetchTickets();
    callEventTicketsAPI();
  }

  void fetchTickets() async {
    // Simulated API response
    /*final response = [
      Ticket(name: "Early Bird", price: 1480),
      Ticket(name: "Audience pass", price: 480),
      Ticket(name: "Performer pass", price: 480),
    ];

    setState(() {
      tickets = response;
    });*/
  }


  Future<void> callEventTicketsAPI() async {
    var url = Uri.parse('${ApiUrls.eventTicketDetailsURL}?event_id=${widget.event.id}');
    print('EVENT TICKET DETAILS URL $url');

    var response = await http.get(url);
    print("EVENT TICKET DETAILS RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        GST_AMOUNT = int.parse(map['gst']);
        List<dynamic> dataList = map['eventticketdetails'];
        if (dataList.isNotEmpty) {
          for(int i=0; i<dataList.length; i++){
            tickets.add(Ticket(id: dataList[i]['id'],name: dataList[i]['title'], price: double.parse(dataList[i]['amount']).round()));
          }
        }

      }

      setState(() {

      });

    }
  }

  int calculateTotal() {
    return tickets.fold(0, (total, item) => total + (item.price * item.quantity));
  }

  List<Ticket> getSelectedTickets() {
    return tickets.where((ticket) => ticket.quantity > 0).toList();
  }

  Widget quantitySelector(Ticket ticket) {
    if (ticket.quantity == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration:  BoxDecoration(
          //color: Color(0xFF6799FB),
          color: Colors.blue[50],
          border: Border.all(
            color: appColor, // border color
            width: 1.5,         // border width
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
            bottomRight: Radius.circular(6),
            bottomLeft: Radius.circular(6),
          ),
        ),
        child: GestureDetector(
          onTap: () {
            setState(() {
              ticket.quantity = 1;
            });
          },
          child: const Text("ADD", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      decoration:  BoxDecoration(
        //color: Color(0xFF6799FB),
        color: Colors.blue[50],
        border: Border.all(
          color: appColor, // border color
          width: 1.5,         // border width
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(6),
          bottomRight: Radius.circular(6),
          bottomLeft: Radius.circular(6),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 20,),
            onPressed: () {
              setState(() {
                ticket.quantity = ticket.quantity > 1 ? ticket.quantity - 1 : 0;
              });
            },
          ),
          Text(
            '${ticket.quantity}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 20,),
            onPressed: () {
              setState(() {
                ticket.quantity++;
              });
            },
          ),
        ],
      ),
    );
  }

  void handleProceed() {
    final selected = getSelectedTickets();

    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one ticket.")),
      );
      return;
    }

    // Example: Print selected ticket details to console
    for (var ticket in selected) {
      print("Selected: ${ticket.name} x ${ticket.quantity} = ₹${ticket.price * ticket.quantity}");
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventPaymentPreview(selectedTickets: selected, event: widget.event, gst: GST_AMOUNT),
      ),
    );


  }

  @override
  Widget build(BuildContext context) {
    final total = calculateTotal();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ticket"),
        leading: const BackButton(),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Card(
            margin: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ticket.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('₹${ticket.price}'),
                        ],
                      ),
                      quantitySelector(ticket),
                    ],
                  ),
                );
              },
              separatorBuilder: (_, __) => const Divider(),
            ),
          ),
          const Spacer(),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: ElevatedButton(
                onPressed: total > 0 ? handleProceed : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total\n₹$total', style: const TextStyle(fontSize: 16, color: Colors.white)),
                    const Text('Proceed', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
