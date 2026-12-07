import 'package:flutter/material.dart';

class PaymentSuccessPage extends StatelessWidget {
  final int bookingId;
  final String serviceName;
  final String petName;
  final int totalPrice;
  final int amountPaid;
  final String paymentType;

  const PaymentSuccessPage({
    super.key,
    required this.bookingId,
    required this.serviceName,
    required this.petName,
    required this.totalPrice,
    required this.amountPaid,
    required this.paymentType,
  });

  static const Color orange = Color(0xFFF28C52);
  static const Color cream = Color(0xFFFFFAF6);
  static const Color brown = Color(0xFF754326);
  static const Color green = Color(0xFF35A66F);

  bool get isDP => paymentType == 'dp';

  int get remainingPayment =>
      (totalPrice - amountPaid).clamp(0, totalPrice);

  String formatRupiah(int amount) {
    return 'Rp ${amount.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: cream,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 35),

                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: green.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: green,
                    size: 78,
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  isDP
                      ? 'DP Payment Successful!'
                      : 'Payment Successful!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  isDP
                      ? 'Your down payment has been received.'
                      : 'Your payment has been completed successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: brown.withOpacity(0.65),
                  ),
                ),

                const SizedBox(height: 28),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Amount Paid',
                        style: TextStyle(
                          color: brown.withOpacity(0.65),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatRupiah(amountPaid),
                        style: const TextStyle(
                          color: orange,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: green.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          isDP ? 'DP PAID' : 'FULLY PAID',
                          style: const TextStyle(
                            color: green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Booking Details',
                        style: TextStyle(
                          color: brown,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),

                      detailRow('Booking ID', '#$bookingId'),
                      detailRow('Pet Name', petName),
                      detailRow('Grooming Service', serviceName),
                      detailRow(
                        'Total Price',
                        formatRupiah(totalPrice),
                      ),

                      const Divider(height: 26),

                      detailRow(
                        'Payment Type',
                        isDP ? 'DP 50%' : 'Full Payment',
                      ),

                      detailRow(
                        'Remaining Payment',
                        formatRupiah(remainingPayment),
                        valueColor:
                            isDP ? orange : green,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).popUntil(
                        (route) => route.isFirst,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget detailRow(
    String title,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: brown.withOpacity(0.65),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? brown,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
