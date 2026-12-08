import 'package:fe/services/api.dart';
import 'package:flutter/material.dart';
import 'package:midtrans_sdk/midtrans_sdk.dart';

class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> selectedProducts;

  const CheckoutPage({
    super.key,
    required this.selectedProducts,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);
  static const Color cream = Color(0xFFFFFAF6);

  final TextEditingController addressController =
      TextEditingController();

  MidtransSDK? _midtrans;

  bool isPaying = false;
  bool _isCheckingPayment = false;
  bool _successNavigated = false;

  String? _currentOrderId;

  int get subtotal {
    int total = 0;

    for (final item in widget.selectedProducts) {
      final price = num.tryParse(item['price'].toString()) ?? 0;
      final quantity =
          int.tryParse(item['quantity'].toString()) ?? 1;

      total += price.toInt() * quantity;
    }

    return total;
  }

  String formatPrice(dynamic price) {
    final value = num.tryParse(price.toString()) ?? 0;

    return 'Rp ${value.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  String getCategory(Map<String, dynamic> item) {
    final category = item['categoryName'] ??
        item['categoryTitle'] ??
        item['category'];

    if (category is Map) {
      return category['title']?.toString() ??
          category['name']?.toString() ??
          'Category unavailable';
    }

    if (category != null && category.toString().isNotEmpty) {
      return category.toString();
    }

    return 'Category unavailable';
  }

  String getRating(Map<String, dynamic> item) {
    final rating = item['rating'] ?? item['averageRating'];

    if (rating == null || rating.toString().isEmpty) {
      return 'No rating yet';
    }

    return rating.toString();
  }

  @override
  void initState() {
    super.initState();
    initMidtrans();
  }

  Future<void> initMidtrans() async {
    try {
      _midtrans = await MidtransSDK.init(
        config: MidtransConfig(
          clientKey: 'SB-Mid-client-jh3EKohmrwCxJTQ7',
          merchantBaseUrl:
              'https://3zp10c66-5000.asse.devtunnels.ms/api/v1/',
          enableLog: true,
        ),
      );

      _midtrans?.setTransactionFinishedCallback((result) {
        debugPrint('PRODUCT MIDTRANS RESULT: $result');

        if (!mounted) return;

        final orderId = _currentOrderId;

        if (orderId != null && orderId.isNotEmpty) {
          _checkPaymentStatus(orderId);
        }
      });
    } catch (e) {
      debugPrint('MIDTRANS INIT ERROR: $e');
    }
  }

  Future<void> payNow() async {
    if (addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your delivery address'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (widget.selectedProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your order is empty'),
        ),
      );
      return;
    }

    setState(() {
      isPaying = true;
      _successNavigated = false;
    });

    try {
      if (_midtrans == null) {
        await initMidtrans();
      }

      if (_midtrans == null) {
        throw Exception(
          'Midtrans SDK gagal diinisialisasi. Silakan coba lagi.',
        );
      }

      final checkout = await ApiServices.createProductPayment(
        items: widget.selectedProducts,
      );

      final snapToken = checkout['snapToken']?.toString();
      final orderId = checkout['orderId']?.toString();

      if (snapToken == null ||
          snapToken.isEmpty ||
          orderId == null ||
          orderId.isEmpty) {
        throw Exception(
          'Snap Token atau Order ID tidak ditemukan',
        );
      }

      _currentOrderId = orderId;

      await _midtrans!.startPaymentUiFlow(
        token: snapToken,
      );

      if (!mounted) return;

      await _checkPaymentStatus(orderId);
    } catch (e) {
      if (!mounted) return;

      debugPrint('PRODUCT CHECKOUT ERROR: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Checkout failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPaying = false;
        });
      }
    }
  }

  Future<void> _checkPaymentStatus(String orderId) async {
    if (_isCheckingPayment || _successNavigated) return;

    _isCheckingPayment = true;

    try {
      for (int i = 0; i < 30; i++) {
        if (!mounted || _successNavigated) return;

        try {
          final order =
              await ApiServices.getProductOrderStatus(orderId);

          final status =
              order['paymentStatus']?.toString().toLowerCase();

          debugPrint('PRODUCT ORDER DATA: $order');

          if (status == 'success') {
            if (!mounted || _successNavigated) return;

            _successNavigated = true;

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const PaymentSuccessPage(),
              ),
            );

            return;
          }

          if (status == 'failed') {
            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Payment failed or expired. Please try again.',
                ),
                backgroundColor: Colors.red,
              ),
            );

            return;
          }
        } catch (e) {
          debugPrint('CHECK ORDER STATUS ERROR: $e');
        }

        await Future.delayed(
          const Duration(seconds: 2),
        );
      }

      if (!mounted || _successNavigated) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Payment has not been confirmed yet. Please check your order status.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    } finally {
      _isCheckingPayment = false;
    }
  }

  @override
  void dispose() {
    addressController.dispose();
    _midtrans?.removeTransactionFinishedCallback();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: brown,
            size: 19,
          ),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: orange,
                    size: 25,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Delivery Address',
                          style: TextStyle(
                            color: brown,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 9),
                        TextField(
                          controller: addressController,
                          maxLines: 3,
                          minLines: 2,
                          style: const TextStyle(
                            color: brown,
                            fontSize: 13,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Enter your complete address',
                            hintStyle: TextStyle(
                              color: Colors.black38,
                              fontSize: 12,
                            ),
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(
              height: 1,
              thickness: 7,
              color: Color(0xFFF5F2EF),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Row(
                children: [
                  const Text(
                    'Your Order',
                    style: TextStyle(
                      color: brown,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${widget.selectedProducts.length} item',
                    style: const TextStyle(
                      color: Colors.black45,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              itemCount: widget.selectedProducts.length,
              separatorBuilder: (_, __) => const Divider(
                height: 22,
                thickness: 1,
                color: Color(0xFFEFEAE6),
              ),
              itemBuilder: (context, index) {
                final item = widget.selectedProducts[index];

                final image = item['image']?.toString() ?? '';
                final name = item['name']?.toString() ?? 'Product';
                final price = num.tryParse(item['price'].toString()) ?? 0;
                final quantity =  int.tryParse(item['quantity'].toString()) ?? 1;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: image.isNotEmpty
                          ? Image.network(
                              image,
                              width: 82,
                              height: 82,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  productPlaceholder(),
                            )
                          : productPlaceholder(),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            getCategory(item),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: orange,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: brown,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFFB547),
                                size: 15,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                getRating(item),
                                style: const TextStyle(
                                  color: Colors.black45,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                formatPrice(price),
                                style: const TextStyle(
                                  color: orange,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'x$quantity',
                                style: const TextStyle(
                                  color: brown,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const Divider(
              height: 1,
              thickness: 7,
              color: Color(0xFFF5F2EF),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Payment Method',
                    style: TextStyle(
                      color: brown,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E5),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: orange,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Midtrans Payment',
                              style: TextStyle(
                                color: brown,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Pay securely using Midtrans',
                              style: TextStyle(
                                color: Colors.black45,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.check_circle,
                        color: orange,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            const Divider(
              height: 1,
              thickness: 7,
              color: Color(0xFFF5F2EF),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order Summary',
                    style: TextStyle(
                      color: brown,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  priceRow('Subtotal', formatPrice(subtotal)),
                  const SizedBox(height: 12),
                  priceRow(
                    'Shipping Cost',
                    'Calculated later',
                    valueColor: Colors.black45,
                  ),
                  const Divider(
                    height: 25,
                    color: Color(0xFFEFEAE6),
                  ),
                  priceRow(
                    'Total Payment',
                    formatPrice(subtotal),
                    isTotal: true,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '* Shipping cost will be confirmed before payment.',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 13, 20, 15),
        decoration: const BoxDecoration(
          color: cream,
          boxShadow: [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Payment',
                    style: TextStyle(
                      color: brown,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    formatPrice(subtotal),
                    style: const TextStyle(
                      color: orange,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: isPaying ? null : payNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.orange.shade200,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: isPaying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Pay Now',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget priceRow(
    String title,
    String value, {
    bool isTotal = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: isTotal ? brown : Colors.black54,
            fontSize: isTotal ? 13 : 12,
            fontWeight:
                isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? (isTotal ? orange : brown),
            fontSize: isTotal ? 15 : 12,
            fontWeight:
                isTotal ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget productPlaceholder() {
    return Container(
      width: 82,
      height: 82,
      color: const Color(0xFFFFF0E5),
      child: const Icon(
        Icons.pets,
        color: orange,
        size: 32,
      ),
    );
  }
}

class PaymentSuccessPage extends StatelessWidget {
  const PaymentSuccessPage({super.key});

  static const Color orange = Color(0xFFF28C52);
  static const Color brown = Color(0xFF754326);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF6),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE6D5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: orange,
                    size: 75,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Payment Successful!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: brown,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Your payment has been received. Your order is now being processed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Back to Cart',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
