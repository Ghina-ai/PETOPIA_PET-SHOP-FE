import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api.dart';

class PaymentTestPage extends StatefulWidget {
  const PaymentTestPage({super.key});

  @override
  State<PaymentTestPage> createState() => _PaymentTestPageState();
}

class _PaymentTestPageState extends State<PaymentTestPage> {
  final TextEditingController bookingIdController =
      TextEditingController();

  bool isLoading = false;

  Future<void> bayarDP() async {
    final bookingId = int.tryParse(bookingIdController.text);

    if (bookingId == null || bookingId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan ID booking yang valid')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await ApiServices.createPaymentDP(bookingId);

      final data = response['data'];

      if (data == null || data['paymentUrl'] == null) {
        throw Exception('Payment URL tidak ditemukan');
      }

      final paymentUrl = Uri.parse(data['paymentUrl']);

      if (!mounted) return;

      final opened = await launchUrl(
        paymentUrl,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        throw Exception('Halaman pembayaran gagal dibuka');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    bookingIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Testing Pembayaran'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Pembayaran Grooming Petopia',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: bookingIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'ID Booking',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : bayarDP,
              child: isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Bayar DP 50%'),
            ),
          ],
        ),
      ),
    );
  }
}
