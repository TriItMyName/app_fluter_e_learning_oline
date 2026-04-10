import 'package:app_fluter_e_learning_oline/utils/cart_store.dart';
import 'package:app_fluter_e_learning_oline/utils/purchased_store.dart';
import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/model/course_model.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final String title;
  final String imageUrl;
  final double? price;
  final String? description;

  final VoidCallback onAddToCart;
  final VoidCallback onLearn;
  final VoidCallback onViewDetails;

  const CourseCard({
    Key? key,
    required this.course,
    required this.title,
    required this.imageUrl,
    this.price,
    this.description,
    required this.onAddToCart,
    required this.onLearn,
    required this.onViewDetails,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final priceText = price == null || price == 0
        ? 'Miễn phí'
        : '\$${price!.toStringAsFixed(2)}';

    return ValueListenableBuilder<List<CartItem>>(
      valueListenable: CartStore.I.items,
      builder: (context, cartItems, __) {
        final isInCart = cartItems.any((item) => item.id == course.id);
        final isCardTappable = !isInCart;

        return Material(
          color: AppColor.cardColor,
          elevation: 1,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: isCardTappable ? onViewDetails : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.image_not_supported, color: Colors.grey),
                            ),
                          )
                        : Container(
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.image_not_supported, color: Colors.grey),
                          ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColor.textColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          priceText,
                          style: const TextStyle(
                            color: AppColor.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        ValueListenableBuilder<Set<int>>(
                          valueListenable: PurchasedStore.I.purchased,
                          builder: (context, purchasedIds, _) {
                            final isPurchased = purchasedIds.contains(course.id);
                            return _buildButtons(isPurchased, isInCart);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildButtons(bool isPurchased, bool isInCart) {
    if (isPurchased) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: _btnStyle(AppColor.primary),
          onPressed: onLearn,
          icon: const Icon(Icons.play_circle_outline, size: 18),
          label: const Text('Học ngay', style: TextStyle(fontSize: 12)),
        ),
      );
    }

    if (isInCart) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey,
            side: const BorderSide(color: Colors.grey),
            padding: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: null,
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Đã có trong giỏ', style: TextStyle(fontSize: 12)),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: _btnStyle(AppColor.primary),
            onPressed: onAddToCart,
            icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
            label: const Text('Thêm vào giỏ', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }

  ButtonStyle _btnStyle(Color backgroundColor) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }
}
