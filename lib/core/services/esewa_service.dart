import 'package:esewa_flutter/esewa_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class EsewaService {
  // Test Credentials

  static Future<void> initiatePayment({
    required BuildContext context,
    required String productId,
    required String productName,
    required String amount,
    required Function(dynamic) onSuccess,
    required Function(String) onFailure,
  }) async {
    debugPrint("EsewaService.initiatePayment called");
    debugPrint("ProductID: $productId, Amount: $amount");
    // ---------------------------------------------------------
    // WEB CHECK: eSewa SDK does not support Web.
    // We show a dialog to simulate payment for testing.
    // ---------------------------------------------------------
    if (kIsWeb) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("eSewa Simulation (Web)"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                "eSewa Mobile SDK is not supported on Web.\n\n"
                "For testing purposes, you can simulate a successful payment of NPR $amount.",
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                onFailure("Payment Cancelled by User");
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                // Return a mock success response
                onSuccess({
                  "productId": productId,
                  "productName": productName,
                  "totalAmount": amount,
                  "transactionUuid":
                      "WEB-TEST-${DateTime.now().millisecondsSinceEpoch}",
                  "message": "Payment successful (Simulated)",
                  "status": "COMPLETE",
                });
              },
              child: const Text("Simulate Success"),
            ),
          ],
        ),
      );
      return;
    }

    // ---------------------------------------------------------
    // MOBILE IMPLEMENTATION
    // ---------------------------------------------------------
    try {
      debugPrint(":::Initiating eSewa Payment:::");
      debugPrint("Amount: $amount");
      debugPrint("Transaction ID: $productId");

      final result = await Esewa.i.init(
        context: context,
        eSewaConfig: ESewaConfig.dev(
          amount: double.tryParse(amount) ?? 0.0,
          // usage of 'EPAYTEST' is mandatory for UAT environment usually
          productCode: "EPAYTEST",
          productServiceCharge: 0,
          productDeliveryCharge: 0,
          taxAmount: 0,
          totalAmount: double.tryParse(amount) ?? 0.0,
          successUrl: "https://example.com/success",
          failureUrl: "https://example.com/failure",
          // Pass the unique generated ID as transactionUuid
          transactionUuid: productId,
          secretKey: "8gBm/:&EnhH.1/q", // New UAT Secret Key
        ),
      );

      debugPrint(":::eSewa Raw Result::: $result");
      onSuccess(result);
    } catch (e) {
      debugPrint(":::eSewa Exception::: $e");
      onFailure(e.toString());
    }
  }
}
