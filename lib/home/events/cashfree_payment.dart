

import 'package:flutter/material.dart';
import 'package:flutter_cashfree_pg_sdk/api/cferrorresponse/cferrorresponse.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpayment/cfwebcheckoutpayment.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfpaymentgateway/cfpaymentgatewayservice.dart';
import 'package:flutter_cashfree_pg_sdk/api/cfsession/cfsession.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfenums.dart';
import 'package:flutter_cashfree_pg_sdk/utils/cfexceptions.dart';





class CashfreePayment extends StatefulWidget {
  const CashfreePayment({super.key});
  @override
  State<CashfreePayment> createState() => _CashfreePaymentState();
}

class _CashfreePaymentState extends State<CashfreePayment> {
  final cfPaymentGatewayService = CFPaymentGatewayService();

  // Replace these with actual values from your backend
  String paymentSessionId = 'session_Box0WGk2C4RgEItAmk0mOhYAikmLzkdJ3k8rjQ74dy4AIoFu-WHDmLZ8BxJOaK3KC3GmnMX31KJ98Ei_y51EEG-w7CKJxOKB9Cm6-M58CQIFGliIZnSAHWEHtX8payment';
  String orderId = 'devstudio_7353735872386483514';
  CFEnvironment environment = CFEnvironment.SANDBOX;

  @override
  void initState() {
    super.initState();
    cfPaymentGatewayService.setCallback(verifyPayment, onError);
  }

  void verifyPayment(String orderId) {
    print("Payment success for Order: $orderId");
    // Call your backend to verify transaction or show success screen
  }

  void onError(CFErrorResponse errorResponse, String orderId) {
    print("Payment failed for Order: $orderId");
    print("Error: ${errorResponse.getMessage()}");
    // Show error UI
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Cashfree Payment')),
        body: Center(
          child: ElevatedButton(
            onPressed: webCheckout,
            child: const Text('Pay with Cashfree'),
          ),
        ),
      ),
    );
  }
}



/*class CashfreePayment extends StatefulWidget {
  const CashfreePayment({super.key});

  @override
  State<CashfreePayment> createState() => _CashfreePaymentState();
}

class _CashfreePaymentState extends State<CashfreePayment> {
  String orderId = "devstudio_7353735872386483514";
  String paymentSessionId =
      "session_Box0WGk2C4RgEItAmk0mOhYAikmLzkdJ3k8rjQ74dy4AIoFu-WHDmLZ8BxJOaK3KC3GmnMX31KJ98Ei_y51EEG-w7CKJxOKB9Cm6-M58CQIFGliIZnSAHWEHtX8payment";
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }

  var cfPaymentGatewayService = CFPaymentGatewayService();

  @override
  void initState() {
    super.initState();
    cfPaymentGatewayService.setCallback(verifyPayment, onError);
  }

  void verifyPayment(String orderId) {
    print("Verify Payment");
  }

  void onError(CFErrorResponse errorResponse, String orderId) {
    print(errorResponse.getMessage());
    print("Error while making payment");
  }

  webCheckout() async {
    try {
      var session = createSession();
      var cfWebCheckout = CFWebCheckoutPaymentBuilder().setSession(session!).build();
      cfPaymentGatewayService.doPayment(cfWebCheckout);
    } on CFException catch (e) {
      print(e.message);
    }

  }

  CFSession? createSession() {
    try {
      CFEnvironment environment = CFEnvironment.SANDBOX;
      var session = CFSessionBuilder().setEnvironment(environment).setOrderId(orderId).setPaymentSessionId(paymentSessionId).build();
      return session;
    } on CFException catch (e) {
      print(e.message);
    }
    return null;
  }
}*/
