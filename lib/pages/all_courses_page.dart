import 'package:app_fluter_e_learning_oline/pages/course_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/services/course_service.dart';
import 'package:app_fluter_e_learning_oline/model/course_model.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';
import 'package:app_fluter_e_learning_oline/widgets/course_card.dart';
import 'package:app_fluter_e_learning_oline/utils/cart_store.dart';
import 'package:app_fluter_e_learning_oline/utils/data.dart' as appdata;
import 'package:app_fluter_e_learning_oline/utils/purchased_store.dart';

enum SortOrder { priceAsc, priceDesc }

class AllCoursesPage extends StatefulWidget {
  const AllCoursesPage({Key? key}) : super(key: key);

  @override
  State<AllCoursesPage> createState() => _AllCoursesPageState();
}

class _AllCoursesPageState extends State<AllCoursesPage> with WidgetsBindingObserver {
  final _service = CourseService();
  late Future<List<Course>> _future;
  SortOrder? _sortOrder;

  @override
  void initState() {
    super.initState();
    _future = _service.getAllCourses();
    _loadPurchasedCourses();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // User returned to the app, possibly from payment. Refresh purchased status.
      _loadPurchasedCourses();
    }
  }

  Future<void> _loadPurchasedCourses() async {
    final userId = await appdata.getUserId();
    await PurchasedStore.I.switchUser(userId);
  }

  void _handleAddToCart(Course c) {
    if (c.id == null) return;
    final id = c.id!;
    if (PurchasedStore.I.isPurchased(id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Khoá học này bạn đã mua.')),
      );
      return;
    }
    if (CartStore.I.contains(id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Khoá học đã có trong giỏ.')),
      );
      return;
    }
    CartStore.I.add(CartItem(
      id: id,
      title: c.courseName,
      thumbnail: c.imageUrl ?? '',
      price: c.price ?? 0,
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã thêm "${c.courseName}" vào giỏ hàng')),
    );
  }

  void _handleLearn(Course c) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đi tới trang học cho "${c.courseName}" (chưa triển khai)')),
    );
  }

  void _navigateToDetail(int courseId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseDetailPage(courseId: courseId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColor.appBgColor,
        title: const Text("Tất cả khóa học", style: TextStyle(color: AppColor.textColor)),
        iconTheme: const IconThemeData(color: AppColor.mainColor),
        actions: [
          PopupMenuButton<SortOrder>(
            icon: const Icon(Icons.sort, color: AppColor.textColor),
            onSelected: (SortOrder result) => setState(() => _sortOrder = result),
            itemBuilder: (context) => const [
              PopupMenuItem(value: SortOrder.priceAsc, child: Text('Giá: Tăng dần')),
              PopupMenuItem(value: SortOrder.priceDesc, child: Text('Giá: Giảm dần')),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<Course>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Không thể tải dữ liệu: ${snap.error}'));
          }

          var items = snap.data ?? [];
          if (items.isNotEmpty) {
            final sorted = List<Course>.from(items);
            if (_sortOrder == SortOrder.priceAsc) {
              sorted.sort((a, b) => (a.price ?? 0).compareTo(b.price ?? 0));
            } else if (_sortOrder == SortOrder.priceDesc) {
              sorted.sort((a, b) => (b.price ?? 0).compareTo(a.price ?? 0));
            }
            items = sorted;
          }

          if (items.isEmpty) {
            return Center(child: Text('Không có khóa học nào', style: TextStyle(color: AppColor.labelColor)));
          }

          return ValueListenableBuilder<List<CartItem>>(
            valueListenable: CartStore.I.items,
            builder: (_, cartItems, __) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: GridView.builder(
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.65,
                  ),
                  itemBuilder: (context, i) {
                    final c = items[i];
                    final img = c.imageUrl ?? '';

                    return CourseCard(
                      course: c,
                      title: c.courseName,
                      imageUrl: img,
                      price: c.price,
                      description: c.description,
                      onAddToCart: () => _handleAddToCart(c),
                      onLearn: () => _handleLearn(c),
                      onViewDetails: () {
                        if (c.id != null) {
                          _navigateToDetail(c.id!);
                        }
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
