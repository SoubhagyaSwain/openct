
import 'package:flutter/material.dart';
import 'package:openct/utils/app_colors.dart';

class BookingDetails extends StatefulWidget {
  const BookingDetails({super.key});

  @override
  State<BookingDetails> createState() => _BookingDetailsState();
}

class _BookingDetailsState extends State<BookingDetails> {
  final TextEditingController promoCodeController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  double sessionPrice = 1500;
  double discount = 20;
  double get grandTotal => sessionPrice - discount;

  void applyPromoCode() {
    final code = promoCodeController.text.trim();
    if (code == "SAVE20") {
      setState(() {
        discount = 20;
      });
    } else {
      setState(() {
        discount = 0;
      });
    }
  }

  @override
  void dispose() {
    promoCodeController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Booking'),
        leading: const BackButton(),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Session Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundImage: NetworkImage('https://randomuser.me/api/portraits/women/44.jpg'), // Replace with actual image
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text("Session with", style: TextStyle(fontSize: 14)),
                        SizedBox(height: 4),
                        Text("Sandy George", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.videocam, size: 16),
                            SizedBox(width: 4),
                            Text("27 Aug 2024", style: TextStyle(fontSize: 14)),
                            SizedBox(width: 8),
                            Text("5:30 PM", style: TextStyle(fontSize: 14)),
                          ],
                        )
                      ],
                    ),
                  ),
                  TextButton(onPressed: () {}, child: const Text("Edit")),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Promo Code
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.percent, color: Colors.purple),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: promoCodeController,
                          decoration: const InputDecoration(
                            hintText: "Enter promo code",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      TextButton(onPressed: applyPromoCode, child: const Text("Apply"))
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text("View more coupons"),
                      Icon(Icons.arrow_forward_ios, size: 14),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pricing
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  PriceRow(title: "Session Price", value: "₹${sessionPrice.toStringAsFixed(0)}"),
                  PriceRow(title: "Discount", value: "₹-${discount.toStringAsFixed(0)}"),
                  const Divider(),
                  PriceRow(title: "Grand Total", value: "₹${grandTotal.toStringAsFixed(0)}", isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      hintText: "Enter Mail",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      hintText: "Enter Phone Number",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),

            // Contact Fields

            const SizedBox(height: 12),

            GestureDetector(
              onTap: () {
                // Handle T&C navigation
              },
              child: const Text(
                "Terms & Cancellation",
                style: TextStyle(decoration: TextDecoration.underline, fontSize: 14),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        margin: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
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
               // Get.to(BookingDetails());
              },
              child: Text('Make Payment', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}
class PriceRow extends StatelessWidget {
  final String title;
  final String value;
  final bool isBold;

  const PriceRow({
    super.key,
    required this.title,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        : const TextStyle(fontSize: 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}