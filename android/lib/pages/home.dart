import 'package:app_fluter_e_learning_oline/pages/all_courses_page.dart';
import 'package:app_fluter_e_learning_oline/pages/all_courses_for_category_page.dart';
import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';
import 'package:app_fluter_e_learning_oline/utils/data.dart';
import 'package:app_fluter_e_learning_oline/widgets/category_box.dart';
import 'package:app_fluter_e_learning_oline/widgets/notification_box.dart';
import 'package:app_fluter_e_learning_oline/services/course_service.dart';
import 'package:app_fluter_e_learning_oline/model/course_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    await loadCategoriesFromApi();
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBgColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColor.appBarColor,
            pinned: true,
            snap: true,
            floating: true,
            title: _buildAppBar(),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, _) => _buildBody(),
              childCount: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile["name"] ?? "",
                style: const TextStyle(
                  color: AppColor.labelColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "What do you want to learn today?",
                style: TextStyle(
                  color: AppColor.textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        NotificationBox(notifiedNumber: 1),
      ],
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCategories(),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Text(
              "Featured",
              style: TextStyle(
                color: AppColor.textColor,
                fontWeight: FontWeight.w700,
                fontSize: 24,
                letterSpacing: .2,
              ),
            ),
          ),
          _buildFeatured(),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 0, 8),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(
          categories.length,
              (index) {
            final category = categories[index];
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: CategoryBox(
                selectedColor: Colors.white,
                data: category,
                onTap: () {
                  if (category['name'] == 'All') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AllCoursesPage()),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AllCoursesForCategoryPage(
                          categoryId: category['id'],
                          categoryName: category['name'],
                        ),
                      ),
                    );
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFeatured() {
    final service = CourseService();
    return FutureBuilder<List<Course>>(
      future: service.getAllCourses(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 256,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) {
          return const SizedBox(
            height: 60,
            child: Center(
              child: Text(
                'Không thể tải dữ liệu',
                style: TextStyle(color: AppColor.darker),
              ),
            ),
          );
        }

        final items = snap.data ?? <Course>[];
        if (items.isEmpty) {
          return const SizedBox(
            height: 60,
            child: Center(
              child: Text(
                'Chưa có khoá học.',
                style: TextStyle(color: AppColor.labelColor),
              ),
            ),
          );
        }

        return SizedBox(
          height: 256,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final c = items[i];
              final title = c.courseName ?? '';
              final img = c.imageUrl ?? '';
              final price = c.price;
              final desc = c.description ?? '';

              return Container(
                width: 220,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: AppColor.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        img,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColor.cardColor,
                          alignment: Alignment.center,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColor.textColor,
                                height: 1.2,
                              ),
                            ),
                            if (desc.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                desc,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColor.darker,
                                  height: 1.25,
                                ),
                              ),
                            ],
                            const Spacer(),
                            if (price != null)
                              Text(
                                '$price',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: AppColor.darker,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
