import 'dart:async';
import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';
import 'package:app_fluter_e_learning_oline/utils/cart_store.dart';
import 'package:app_fluter_e_learning_oline/utils/purchased_store.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_fluter_e_learning_oline/services/payment_service.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng')),
      body: ValueListenableBuilder<List<CartItem>>(
        valueListenable: CartStore.I.items,
        builder: (_, items, __) {
          if (items.isEmpty) return const _CartEmpty();
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final it = items[index];
              return Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      it.thumbnail, width: 64, height: 64, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64, height: 64, color: Colors.grey.shade300,
                        child: const Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(it.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    tooltip: 'Xoá khỏi giỏ',
                    onPressed: () => CartStore.I.removeAt(index),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: items.length,
          );
        },
      ),
      bottomNavigationBar: ValueListenableBuilder<List<CartItem>>(
        valueListenable: CartStore.I.items,
        builder: (_, items, __) {
          if (items.isEmpty) return const SizedBox.shrink();
          final total = items.fold<num>(0, (s, e) => s + e.price);
          return SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border(top: BorderSide(color: Colors.black12.withOpacity(0.06))),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _handleCheckout(context, total),
                  icon: const Icon(Icons.payment),
                  label: Text('Thanh toán (\$${total.toStringAsFixed(2)})'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primary,
                    foregroundColor: AppColor.cardColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleCheckout(BuildContext context, num total) async {
    final items = CartStore.I.items.value;
    if (items.isEmpty || total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Giỏ hàng trống hoặc tổng tiền không hợp lệ.')),
      );
      return;
    }
    final courseIds = items.map((e) => e.id).toList();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final service = PaymentService();
      final created = await service.createMoMoPayment(
        amount: total,
        orderInfo: 'Thanh toán giỏ hàng (${courseIds.length} khóa học)',
        extra: {'courseIds': courseIds},
      );
      if (context.mounted) Navigator.of(context).pop();

      await launchUrl(created.url, mode: LaunchMode.externalApplication);

      if (context.mounted) {
        _startAutoVerify(
          context,
          orderId: created.orderId,
          requestId: created.requestId,
          courseIds: courseIds,
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không mở được trang thanh toán: $e')),
      );
    }
  }

  void _startAutoVerify(
      BuildContext context, {
        required String orderId,
        required String requestId,
        required List<int> courseIds,
      }) {
    final service = PaymentService();
    const timeout = Duration(seconds: 60);
    const interval = Duration(seconds: 3);
    final start = DateTime.now();
    Timer? timer;

    Future<void> check() async {
      try {
        final res = await service.verifyMoMoPayment(orderId: orderId, requestId: requestId);
        final data = (res['data'] as Map?) ?? {};
        final code = data['resultCode'];
        final msg  = data['message'] ?? data['localMessage'] ?? '';

        // ignore: avoid_print
        print('[AutoVerify] code=$code, msg=$msg');

        if (code == 0) {
          timer?.cancel();

          // Cập nhật trạng thái đã mua cho các khóa học
          PurchasedStore.I.addPurchasedCourses(courseIds);

          // Xóa các khóa học đã mua khỏi giỏ hàng
          CartStore.I.removeByIds(courseIds);

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Thanh toán thành công!')),
            );
          }
          return;
        }

        if (DateTime.now().difference(start) > timeout) {
          timer?.cancel();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Không xác nhận được thanh toán, thử lại sau.')),
            );
          }
        }
      } catch (_) {
        // tiếp tục poll tới khi timeout
      }
    }

    // Bắt đầu kiểm tra ngay lập tức, sau đó kiểm tra định kỳ
    check();
    timer = Timer.periodic(interval, (_) => check());
  }
}

class _CartEmpty extends StatelessWidget {
  const _CartEmpty();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 72, color: Colors.grey.shade500),
            const SizedBox(height: 12),
            const Text('Giỏ hàng trống', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('Bạn chưa thêm khoá học nào vào giỏ.', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
