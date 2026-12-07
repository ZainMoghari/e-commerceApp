import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../controllers/order_controller.dart';
import '../../services/api_client.dart';
import '../../widgets/feedback.dart';
import '../../widgets/my_text_field.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final nameController = TextEditingController();
  final cardController = TextEditingController();
  final expiryController = TextEditingController();
  final cvvController = TextEditingController();
  final CartController cart = Get.find<CartController>();
  final orders = Get.find<OrderController>();
  bool isProcessing = false;
  @override
  void dispose() {
    nameController.dispose();
    cardController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  Future<void> payNow() async {
    if (isProcessing) return;
    setState(() => isProcessing = true);
    try {
      // Pass a payment-provider token here once the provider is integrated.
      await orders.checkout();
      if (!cart.isClosed) unawaited(cart.refreshAfterCheckout());
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 65),

                const SizedBox(height: 15),
                const Text(
                  'Order Placed Successfully!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),
                const Text(
                  'We will contact you soon.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text('Continue Shopping'),
                ),
              ],
            ),
          );
        },
      );
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.grey),
    );
    final selectedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.black),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FF),
      appBar: AppBar(
        title: const Text('Payment Details'),
        backgroundColor: const Color(0xFFFFF7FF),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter Your Card Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 25),
              MyTextField(
                hint: 'Cardholder Name',
                controller: nameController,
                prefixIcon: Icons.person,
                readOnly: true,
                filled: true,
                fillColor: Colors.white,
                border: normalBorder,
                enabledBorder: normalBorder,
                focusedBorder: selectedBorder,
                contentPadding: const EdgeInsets.all(16),
              ),

              const SizedBox(height: 20),
              MyTextField(
                hint: 'Card Number',
                controller: cardController,
                prefixIcon: Icons.credit_card,
                keyboardType: TextInputType.number,
                maxLength: 16,
                readOnly: true,
                filled: true,
                fillColor: Colors.white,
                border: normalBorder,
                enabledBorder: normalBorder,
                focusedBorder: selectedBorder,
                contentPadding: const EdgeInsets.all(16),
              ),

              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: MyTextField(
                      hint: 'MM/YY',
                      controller: expiryController,
                      prefixIcon: Icons.calendar_month,
                      keyboardType: TextInputType.number,
                      maxLength: 5,
                      readOnly: true,
                      filled: true,
                      fillColor: Colors.white,
                      border: normalBorder,
                      enabledBorder: normalBorder,
                      focusedBorder: selectedBorder,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),

                  const SizedBox(width: 15),
                  Expanded(
                    child: MyTextField(
                      hint: 'CVV',
                      controller: cvvController,
                      prefixIcon: Icons.lock,
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      obscureText: true,
                      readOnly: true,
                      filled: true,
                      fillColor: Colors.white,
                      border: normalBorder,
                      enabledBorder: normalBorder,
                      focusedBorder: selectedBorder,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isProcessing ? null : payNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: isProcessing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Pay Now', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
