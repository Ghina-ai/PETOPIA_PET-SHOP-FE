import 'package:fe/pages/Users/payment_success.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:midtrans_sdk/midtrans_sdk.dart';
import '../../services/api.dart';

class PaymentPage extends StatefulWidget {
  final int bookingId;
  final String serviceName;
  final String petName;
  final int totalPrice;

  const PaymentPage({
    super.key,
    required this.bookingId,
    required this.serviceName,
    required this.petName,
    required this.totalPrice,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  MidtransSDK? _midtrans;

  bool isLoading = false;
  bool _isMidtransReady = false;
  bool _isCheckingPayment = false;
  bool _successNavigated = false;
  String selectedPayment = 'dp';

  static const Color orange = Color(0xFFF28C52);
  static const Color cream = Color(0xFFFFFAF6);
  static const Color brown = Color(0xFF754326);

  int get dpAmount => (widget.totalPrice * 0.5).round();
  int get selectedAmount => selectedPayment == 'dp' ? dpAmount : widget.totalPrice;


  Future<void> _checkPaymentStatus() async {
    if (_isCheckingPayment || _successNavigated) return;

    _isCheckingPayment = true;

    try {
      // Cek status maksimal 60 detik
      for (int i = 0; i < 30; i++) {
        if (!mounted || _successNavigated) return;

        final payments = await ApiServices.getPaymentStatus(
          widget.bookingId,
        );

        debugPrint('PAYMENT DATA: $payments');

        final expectedStage = selectedPayment;

        final matchingPayments = payments.where((payment) {
          return payment['paymentStage']?.toString() ==
              expectedStage;
        }).toList();

        if (matchingPayments.isNotEmpty) {
          final payment = matchingPayments.first;
          final status = payment['paymentStatus']?.toString();

          if (status == 'success') {
            final amountPaid = num.tryParse(
                  payment['jumlah'].toString(),
                )?.round() ?? 0;

            if (!mounted || _successNavigated) return;

            _successNavigated = true;

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => PaymentSuccessPage(
                  bookingId: widget.bookingId,
                  serviceName: widget.serviceName,
                  petName: widget.petName,
                  totalPrice: widget.totalPrice,
                  amountPaid: amountPaid,
                  paymentType: expectedStage,
                ),
              ),
            );

            return;
          }

          if (status == 'failed') {
            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Pembayaran gagal atau kedaluwarsa. Silakan coba lagi.',
                ),
                backgroundColor: Colors.red,
              ),
            );

            return;
          }
        }

        await Future.delayed(const Duration(seconds: 2));
      }

      if (!mounted || _successNavigated) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Status pembayaran belum diperbarui. Silakan cek kembali.',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Payment status error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal mengecek status pembayaran.',
          ),
        ),
      );
    } finally {
      _isCheckingPayment = false;
    }
  }


  String formatRupiah(int amount) {
    return 'Rp ${amount.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

 @override
  void initState() {
    super.initState();

    if (!kIsWeb) {
      initMidtrans();
    }
  }

  Future<void> initMidtrans() async {
    try {
      final sdk = await MidtransSDK.init(
        config: MidtransConfig(
          clientKey: 'SB-Mid-client-jh3EKohmrwCxJTQ7',
          merchantBaseUrl:
              'https://petopia-pet-shop-be-xl33.vercel.app/api/v1/',
          enableLog: true,
        ),
      );

      if (!mounted) {
        sdk.removeTransactionFinishedCallback();
        return;
      }

      sdk.setTransactionFinishedCallback((result) {
        if (!mounted) return;

        _checkPaymentStatus();
      });

      setState(() {
        _midtrans = sdk;
        _isMidtransReady = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isMidtransReady = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Midtrans gagal diinisialisasi.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> processPayment() async {
    if (isLoading) return;

    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Midtrans SDK hanya bisa dijalankan melalui Android atau iOS.',
          ),
        ),
      );
      return;
    }

    if (!_isMidtransReady || _midtrans == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Midtrans masih belum siap.'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = selectedPayment == 'dp'
          ? await ApiServices.createPaymentDP(widget.bookingId)
          : await ApiServices.createPaymentFull(widget.bookingId);

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Gagal membuat transaksi pembayaran.',
        );
      }

      final data = response['data'];

      if (data is! Map || data['snapToken'] == null) {
        throw Exception('Snap Token tidak ditemukan dari server.');
      }

      final snapToken = data['snapToken'].toString();

      if (snapToken.isEmpty) {
        throw Exception('Snap Token kosong.');
      }

      await _midtrans!.startPaymentUiFlow(
        token: snapToken,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _midtrans?.removeTransactionFinishedCallback();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        foregroundColor: brown,
        title: const Text(
          'Payment',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Complete Your Payment',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose your preferred payment method.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),

            // BOOKING DETAILS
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
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                  ),
                  const SizedBox(height: 20),
                  detailRow('Booking ID', '#${widget.bookingId}'),
                  detailRow('Grooming Service', widget.serviceName),
                  detailRow('Pet Name', widget.petName),
                  detailRow(
                    'Total Price',
                    formatRupiah(widget.totalPrice),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Select Payment Option',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 14),

            // DP OPTION
            paymentOption(
              value: 'dp',
              title: 'DP Payment',
              subtitle: 'Pay 50% now and the remaining amount after grooming.',
              amount: dpAmount,
              percentage: '50%',
              icon: Icons.account_balance_wallet_outlined,
            ),

            const SizedBox(height: 12),

            // FULL PAYMENT OPTION
            paymentOption(
              value: 'full',
              title: 'Full Payment',
              subtitle: 'Pay the full grooming cost now. No remaining payment.',
              amount: widget.totalPrice,
              percentage: '100%',
              icon: Icons.payments_outlined,
            ),

            const SizedBox(height: 20),

            // PAYMENT SUMMARY
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE9D9),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Payment Summary',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: brown,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 15),
                  detailRow(
                    'Total Price',
                    formatRupiah(widget.totalPrice),
                  ),
                  detailRow(
                    'Payment Option',
                    selectedPayment == 'dp'
                        ? 'DP 50%'
                        : 'Full Payment',
                  ),
                  const Divider(height: 25),
                  detailRow(
                    'Amount to Pay',
                    formatRupiah(selectedAmount),
                    isBold: true,
                  ),
                  if (selectedPayment == 'dp') ...[
                    const SizedBox(height: 5),
                    detailRow(
                      'Remaining Payment',
                      formatRupiah(widget.totalPrice - dpAmount),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
              onPressed: (isLoading || !_isMidtransReady)
                  ? null
                  : processPayment,              
                  style: ElevatedButton.styleFrom(
                  backgroundColor: orange,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: orange.withOpacity(0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Pay ${formatRupiah(selectedAmount)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Secure payment powered by Midtrans',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget paymentOption({
    required String value,
    required String title,
    required String subtitle,
    required int amount,
    required String percentage,
    required IconData icon,
  }) {
    final isSelected = selectedPayment == value;

    return InkWell(
      onTap: isLoading
          ? null
          : () {
              setState(() {
                selectedPayment = value;
              });
            },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? orange : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: orange, size: 28),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: brown,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiah(amount),
                    style: const TextStyle(
                      color: orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                Text(
                  percentage,
                  style: const TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected ? orange : Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget detailRow(
    String title,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: brown,
                fontWeight:
                    isBold ? FontWeight.bold : FontWeight.w500,
                fontSize: isBold ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
