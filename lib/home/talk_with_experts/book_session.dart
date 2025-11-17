import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'booking_details.dart';

class BookSessionScreen extends StatefulWidget {
  const BookSessionScreen({super.key});

  @override
  State<BookSessionScreen> createState() => _BookSessionScreenState();
}

class _BookSessionScreenState extends State<BookSessionScreen> {
  String sessionType = 'Virtual';
  int selectedDayIndex = 0;
  Map<String, List<String>> timeSlots = {
    'Morning': ['9:00 AM', '9:30 AM', '10:00 AM', '10:30 AM'],
    'Afternoon': ['12:00 PM', '12:30 PM', '10:00 AM', '10:30 AM', '9:00 AM'],
    'Evening': [],
  };
  Map<String, String> selectedSlot = {};

  final List<Map<String, String>> days = [
    {'label': 'Today\n10 available', 'date': 'TUE'},
    {'label': '27 Aug\nNot available', 'date': 'WED'},
    {'label': '27 Aug\nNot available', 'date': 'THU'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.arrow_back),
                              onPressed: () => Navigator.pop(context),
                            ),
                            Spacer(),
                            Text('Book Session',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Spacer(),
                            IconButton(
                              icon: Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildSessionTypeButton('Virtual', Icons.videocam),
                            SizedBox(width: 12),
                            _buildSessionTypeButton('In-Person', Icons.home),
                          ],
                        ),
                        SizedBox(height: 24),
                        Text('Available slots',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 12),
                        SizedBox(
                          height: 80,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: days.length,
                            itemBuilder: (context, index) {
                              return _buildDayChip(index);
                            },
                          ),
                        ),
                        SizedBox(height: 20),
                        ...timeSlots.entries.map((entry) => _buildTimeSection(entry.key, entry.value)).toList(),
                      ],
                    ),
                  ),
                ),

                // Bottom booking bar
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade400,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('₹1500', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            Text('for 45 mins consultation', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            Get.to(BookingDetails());
                          },
                          child: Text('Book Session', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ),
                )
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSessionTypeButton(String type, IconData icon) {
    final isSelected = sessionType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => sessionType = type),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? Colors.blue.shade50 : Colors.white,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: isSelected ? Colors.blue : Colors.grey),
                Text(type, style: TextStyle(color: isSelected ? Colors.blue : Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDayChip(int index) {
    final isSelected = index == selectedDayIndex;
    return GestureDetector(
      onTap: () => setState(() => selectedDayIndex = index),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 6),
        padding: EdgeInsets.all(10),
        width: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
          color: isSelected ? Colors.blue.shade50 : Colors.grey.shade100,
        ),
        child: Column(
          children: [
            Text(days[index]['date']!, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(
              days[index]['label']!,
              style: TextStyle(fontSize: 11, color: isSelected ? Colors.blue : Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSection(String title, List<String> slots) {
    if (slots.isEmpty) return SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: slots.map((slot) => _buildTimeSlotChip(section: title, time: slot)).toList(),
          )
        ],
      ),
    );
  }

  Widget _buildTimeSlotChip({required String section, required String time}) {
    final isSelected = selectedSlot['section'] == section && selectedSlot['time'] == time;

    return GestureDetector(
      onTap: () => setState(() => selectedSlot = {'section': section, 'time': time}),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.blue : Colors.blue.shade200),
          color: isSelected ? Colors.blue : Colors.white,
        ),
        child: Text(
          time,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.blue,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

}
