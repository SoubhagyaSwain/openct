import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';
import 'package:get/get.dart';
import 'package:validation_pro/validate.dart';
import 'package:http/http.dart' as http;
import 'package:openct/utils/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../dashboard.dart';
import '../../models/ticket_model.dart';
import '../../test.dart';
import '../../utils/api_urls.dart';
import '../../utils/app_colors.dart';
import '../../utils/global_constants.dart';
import '../../utils/loading_dialog.dart';
import 'cashfree_payment.dart';
import 'events_home.dart';



class EventPaymentPreview extends StatefulWidget {
  final List<Ticket> selectedTickets;
  final Event event;
  final int gst;
  const EventPaymentPreview({super.key, required this.selectedTickets, required this.event, required this.gst});

  @override
  State<EventPaymentPreview> createState() => _EventPaymentPreviewState();
}

class _EventPaymentPreviewState extends State<EventPaymentPreview> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();

  Map<String, String> stateMap = {};

  String selectedState = "Andhra Pradesh";
  String selectedStateCode = "";

   List<String> states = [
  ];

   List<String> stateCodes = [
  ];
  
  
  int subtotalAmount=0;
  int grandTotalAmount=0;

  // Replace these with actual values from your backend
  final cfPaymentGatewayService = CFPaymentGatewayService();
  CFEnvironment environment = CFEnvironment.PRODUCTION;
  String orderId = "";
  String customOrderId = "";
  String paymentSessionId = "";
  bool isLoaded = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cfPaymentGatewayService.setCallback(verifyPayment, onError);
    getStateCodes();
  }

  void verifyPayment(String orderId) {
    //print("Payment success for Order: $orderId");
    // Call your backend to verify transaction or show success screen
    callPaymentStatusAPI(orderId);
  }

  void onError(CFErrorResponse errorResponse, String orderId) {
   // print("Payment failed for Order: $orderId");
   // print("Error: ${errorResponse.getMessage()}");
    // Show error UI
   // callBookingAPI();
    //callPaymentStatusAPI(orderId);
  }

  @override
  Widget build(BuildContext context) {
    int subtotal = widget.selectedTickets.fold(0, (sum, t) => sum + (t.price * t.quantity));
    int grandTotal = subtotal + widget.gst;
    subtotalAmount = subtotal;
    grandTotalAmount = grandTotal;

    return Scaffold(
      
      appBar: AppBar(
        title: const Text("Booking"),
        leading: const BackButton(),
      ),
      body: isLoaded ? SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Event Info Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(widget.event.title, style: TextStyle(fontWeight: FontWeight.bold)),
                        Text("₹$subtotal", style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                   /* const SizedBox(height: 8),
                    const Text("5 Tickets", style: TextStyle(color: Colors.grey)),*/
                    const SizedBox(height: 8),
                    Row(
                      children: [
                         Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.event.date),
                              SizedBox(height: 6),
                              Text(
                                "Venue\n${widget.event.location}",
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            widget.event.image,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...widget.selectedTickets.map((ticket) => Text(
                      "${ticket.name} ( ₹${ticket.price} ) : ${ticket.quantity} tickets",
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    )),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Promo code card
           /* Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.percent, color: Colors.deepPurple),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration.collapsed(hintText: "Enter promo code"),
                          ),
                        ),
                        TextButton(onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Invalid Promo Code")),
                          );
                        }, child: const Text("Apply")),
                      ],
                    ),
                   *//* const Divider(),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text("View more coupons"),
                      ),
                    )*//*
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),*/

            // Fee breakdown
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _feeRow("Sub - Total", "₹$subtotal"),
                    const SizedBox(height: 10),
                    _feeRow("GST", "₹${widget.gst}"),
                 /*   const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Base fee ₹$baseFee\nGST on base fee ₹$gstFee",
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                    ),*/
                    const Divider(height: 24),
                    _feeRow("Grand Total", "₹${grandTotal.toStringAsFixed(0)}",
                        bold: true),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // User info form
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("For sending booking details", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),

            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(controller: _nameController, decoration: const InputDecoration(hintText: "Name")),
                    const SizedBox(height: 10),
                    TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: "Mail")),
                    const SizedBox(height: 10),
                    TextField(controller: _mobileController, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: "Mobile Number")),
                    const SizedBox(height: 10),
                 /*   DropdownButtonFormField<String>(
                      value: selectedState,
                      items: states.map((state) {
                        return DropdownMenuItem(
                          value: state,
                          child: Text(state),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedState = value!;
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: "Select State",
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),*/

                    DropdownButtonFormField<String>(
                      value: selectedState,
                      items: stateMap.keys.map((state) {
                        return DropdownMenuItem(
                          value: state,
                          child: Text(state),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedState = value!;
                          selectedStateCode = stateMap[selectedState]!;
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: "Select State",
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    )

                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ) : Center(child: CircularProgressIndicator()),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
          ),
          child: ElevatedButton(
            onPressed: () {
             if(_nameController.text.toString().isEmpty){
               Get.snackbar(
                   "INVALID!!",
                   "Please Enter Name",
                   snackPosition: SnackPosition.BOTTOM,
                   backgroundColor: Colors.red,
                   colorText: Colors.white
               );
               return;
             }

             if(!Validate.isEmail(_emailController.text)){
               Get.snackbar(
                   "INVALID!!",
                   "Please Enter Valid E-Mail",
                   snackPosition: SnackPosition.BOTTOM,
                   backgroundColor: Colors.red,
                   colorText: Colors.white
               );
               return;
             }

             if(!Validate.isMobile(_mobileController.text)){
               Get.snackbar(
                   "INVALID!!",
                   "Please Enter Valid Mobile Number",
                   snackPosition: SnackPosition.BOTTOM,
                   backgroundColor: Colors.red,
                   colorText: Colors.white
               );
               return;
             }

             //callBookingAPI();
             // webCheckout();
             getOrderIDForPayment();

            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total\n₹${grandTotal.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, color: Colors.white)),
                  const Text('Make Payment', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _feeRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }



  Future<void> callBookingAPI() async{

    LoadingDialog.newDialog(context);
    var url = Uri.parse(ApiUrls.bookEventURL);
   // print('bookEventURL URL $url');


    Map requestData = {
      'user_id': GlobalConstants.userId,
      "event_id":widget.event.id,
      "name":_nameController.text.toString().trim(),
      "email":_emailController.text.toString().trim(),
      "mobile":_mobileController.text.toString().trim(),
      "state_id":selectedStateCode,
      "total_amount":subtotalAmount,
      "gst":widget.gst,
      "grand_total":grandTotalAmount,
      "event_tickets":widget.selectedTickets.map((ticket) => ticket.toJson()).toList(),
    };

    String requestBody = json.encode(requestData);
    print('bookEventURL requestBody $requestBody');
    var response = await http.post(url, body: requestBody, headers: {"Content-Type": "application/json"},);
    LoadingDialog.closeLoader(context);
    if (response.statusCode == 200) {
        print('bookEventURL Response ${response.body}');
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        String bookingId = map['booking_id'];
        openSuccessDialog();
      } else {
        Get.snackbar(
            "ERROR!!",
            map['message'],
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white
        );
      }

    }else{
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }
  }


  void openSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,

        title: Text(
          'BOOKED !!!',
          textAlign: TextAlign.center,
          style:  TextStyle(
            fontWeight: FontWeight.bold, color: appColor, fontSize: 22,),
        ),
        content: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Image.asset(
                  'assets/images/done.gif',
                  height: 100,
                ),
              ),
              const SizedBox(height: 1,),
              Center(
                child: Text(
                  'Ticket Booked Successfully!!',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.normal,
                      color: Colors.black),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 5,),



            ],
          ),
        ),
        actions: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                width: MediaQuery.of(context).size.width,
                decoration:  BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(10),
                        topRight: Radius.circular(10),
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10)),
                    color: Colors.indigo),
                child: Center(
                  child: InkWell(
                    onTap: () {
                      Get.back();
                      Get.offAll(() => const Dashboard());
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(35, 7, 35, 5),
                      child: Text(
                        'OKAY',
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12,),
            ],
          ),
        ],
      ),
    );

  }

  void webCheckout() async {
    try {
      CFSession? session = createSession();
      if (session != null) {
        var cfWebCheckout = CFWebCheckoutPaymentBuilder()
            .setSession(session)
            .build();
        cfPaymentGatewayService.doPayment(cfWebCheckout);
      }
    } on CFException catch (e) {
      print("Exception during checkout: ${e.message}");
    }
  }

  CFSession? createSession() {
    try {
      return CFSessionBuilder()
          .setEnvironment(environment)
          .setOrderId(orderId)
          .setPaymentSessionId(paymentSessionId)
          .build();
    } on CFException catch (e) {
      print("Session creation failed: ${e.message}");
    }
    return null;
  }

  Future<void> getOrderIDForPayment() async{

    LoadingDialog.newDialog(context);
    var url = Uri.parse(ApiUrls.orderIdForPaymentURL);
    print('orderIdForPaymentURL URL $url');

    /*{
  "order_id": "order_12345678",
  "order_amount": 100.50,
  "customer_id": "USER123",
  "customer_name": "John Doe",
  "customer_email": "john@example.com",
  "customer_phone": "+919999999999"
}*/

    final Random random = Random();
    int randomNumber = random.nextInt(1000);
    customOrderId = 'order_${GlobalConstants.userId}$randomNumber';

    Map requestData = {
      'customer_id': GlobalConstants.userId,
      'order_id': customOrderId,
      "order_amount":grandTotalAmount,
      "customer_name":_nameController.text.toString().trim(),
      "customer_email":_emailController.text.toString().trim(),
      "customer_phone":_mobileController.text.toString().trim(),
    };

    String requestBody = json.encode(requestData);
    print('orderIdForPaymentURL requestBody $requestBody');
    var response = await http.post(url, body: requestBody, headers: {"Content-Type": "application/json"},);
    LoadingDialog.closeLoader(context);
    if (response.statusCode == 200) {
      print('orderIdForPaymentURL Response ${response.body}');
      Map<String, dynamic> map = jsonDecode(response.body);
      orderId = map['cf_order_id'];
     // orderId = customOrderId;
      paymentSessionId = map['payment_session_id'];
      webCheckout();

    }else{
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }
  }

  Future<void> callPaymentStatusAPI(String orderIds) async{

    LoadingDialog.newDialog(context);
    var url = Uri.parse(ApiUrls.paymentStatusURL);
    print('paymentStatusURL URL $url');


    Map requestData = {
      'order_id': customOrderId,
    };

    String requestBody = json.encode(requestData);
    print('paymentStatusURL requestBody $requestBody');
    var response = await http.post(url, body: requestBody, headers: {"Content-Type": "application/json"},);
    LoadingDialog.closeLoader(context);
    if (response.statusCode == 200) {
      print('paymentStatusURL Response ${response.body}');
      Map<String, dynamic> map = jsonDecode(response.body);
     // orderId = map['cf_order_id'];
      if(map['order_status'] == 'PAID'){
        callBookingAPI();
      }else{
        Get.snackbar(
            map['order_status'],
            'Your Booking is '+map['order_status'],
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white
        );
      }


    }else{
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }
  }

  Future<void> getStateCodes() async{
    var url = Uri.parse(ApiUrls.stateCodesURL);
    print('stateCodesURL URL $url');
    var response = await http.get(url, headers: {"Content-Type": "application/json"},);
    if (response.statusCode == 200) {
      print('stateCodesURL Response ${response.body}');
      Map<String, dynamic> map = jsonDecode(response.body);
      if (map['status'] == '1') {
        List<dynamic> dataList = map['states'];
        if (dataList.isNotEmpty) {
          for (var state in dataList) {
            stateMap[state['name']] = state['id'].toString();
          }

          // Optional: reverse list order
          stateMap = Map.fromEntries(stateMap.entries.toList().reversed);

          setState(() {
            isLoaded = true;
          });


        /*  for (int i = 0; i < dataList.length; i++) {
            stateCodes.add(dataList[i]['id'].toString());
            states.add(dataList[i]['name']);
            states = states.reversed.toList();
            setState(() {
              isLoaded = true;
            });
          }*/
        }
      }


    }else{
      Get.snackbar(
          "ERROR!!",
          'SERVER ERROR, TRY AGAIN',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    }
  }








}
