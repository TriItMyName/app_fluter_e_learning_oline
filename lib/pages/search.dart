import 'dart:async';
import 'package:app_fluter_e_learning_oline/pages/course_detail_page.dart';
import 'package:app_fluter_e_learning_oline/widgets/course_card.dart';
import 'package:flutter/material.dart';

import '../model/course_model.dart';
import '../repositories/search_repository.dart';
import '../services/course_service.dart';
import '../theme/color.dart';
import '../utils/cart_store.dart';
import '../utils/data.dart' as appdata;
import '../utils/purchased_store.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> with WidgetsBindingObserver {
  // Services & Repositories
  final CourseService _courseService = CourseService();
  final SearchRepository _searchRepo = SearchRepository();

  // Controllers & Timers
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  // State variables
  bool _isLoading = true; // Bắt đầu với trạng thái loading
  List<Course> _allCourses = []; // Danh sách tất cả khóa học từ API
  List<Course> _results = []; // Danh sách kết quả tìm kiếm
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadPurchasedCourses();
    }
  }

  Future<void> _loadPurchasedCourses() async {
    final userId = await appdata.getUserId();
    await PurchasedStore.I.switchUser(userId);
  }

  Future<void> _loadInitialData() async {
    final userId = await appdata.getUserId();
    // Tải lịch sử tìm kiếm và danh sách khóa học cùng lúc
    await Future.wait([
      _loadHistory(),
      _loadAllCourses(),
      PurchasedStore.I.switchUser(userId),
    ]);

    // Sau khi tải xong, dừng trạng thái loading
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadAllCourses() async {
    try {
      final courses = await _courseService.getAllCourses();
      if (mounted) {
        setState(() {
          _allCourses = courses;
        });
      }
    } catch (e) {
      print("Lỗi khi tải khóa học: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải danh sách khóa học.')),
        );
      }
    }
  }

  Future<void> _loadHistory() async {
    final h = await _searchRepo.getHistory();
    if (mounted) {
      setState(() {
        _history = h;
      });
    }
  }

  String _removeDiacritics(String str) {
    const withDia =
        'áàảãạăắằẳẵặâấầẩẫậéèẻẽẹêếềểễệíìỉĩịóòỏõọôốồổỗộơớờởỡợúùủũụưứừửữựýỳỷỹỵđ';
    const withoutDia =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

    for (int i = 0; i < withDia.length; i++) {
      str = str.replaceAll(withDia[i], withoutDia[i]);
    }
    return str;
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final query = q.trim().toLowerCase();
      final normalizedQuery = _removeDiacritics(query);

      List<Course> searchResults = [];

      if (query.isNotEmpty) {
        searchResults = _allCourses.where((course) {
          final normalizedCourseName =
              _removeDiacritics(course.courseName.toLowerCase());
          final normalizedDescription =
              _removeDiacritics(course.description?.toLowerCase() ?? '');

          return normalizedCourseName.contains(normalizedQuery) ||
              normalizedDescription.contains(normalizedQuery);
        }).toList();
      }

      setState(() {
        _results = searchResults;
      });
    });
  }

  void _submitSearch(String q) async {
    final query = q.trim().toLowerCase();
    if (query.isNotEmpty) {
      FocusScope.of(context).unfocus();
      await _searchRepo.addQuery(query);
      _loadHistory();
    }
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
        builder: (context) => CourseDetailPage(
          courseId: courseId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm'),
        backgroundColor: AppColor.appBgColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Tìm khóa học...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            _onSearchChanged('');
                            FocusScope.of(context).unfocus();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onChanged: _onSearchChanged,
                onSubmitted: _submitSearch,
                textInputAction: TextInputAction.search,
              ),
            ),
            if (_history.isNotEmpty) _buildHistorySection(),
            const Divider(height: 12),
            Expanded(
              child: _buildResultsSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Lịch sử tìm kiếm',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              TextButton(
                  onPressed: () async {
                    await _searchRepo.clearHistory();
                    setState(() {
                      _history = [];
                    });
                  },
                  child: const Text('Xóa'))
            ],
          ),
        ),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: _history
                .map((h) => Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ActionChip(
                        label: Text(h),
                        onPressed: () {
                          _controller.text = h;
                          _controller.selection =
                              TextSelection.fromPosition(
                                  TextPosition(offset: _controller.text.length));
                          _onSearchChanged(h);
                          _submitSearch(h);
                        },
                      ),
                    ))
                .toList(),
          ),
        ),
      ], 
    );
  }

  Widget _buildResultsSection() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_controller.text.isEmpty) {
      return const Center(child: Text('Nhập từ khóa để bắt đầu tìm kiếm.'));
    }
    if (_results.isEmpty) {
      return const Center(child: Text('Không tìm thấy kết quả'));
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: GridView.builder(
        itemCount: _results.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.65,
        ),
        itemBuilder: (context, i) {
          final course = _results[i];
          return CourseCard(
            course: course,
            title: course.courseName,
            imageUrl: course.imageUrl ?? '',
            price: course.price,
            description: course.description,
            onAddToCart: () => _handleAddToCart(course),
            onLearn: () => _handleLearn(course),
            onViewDetails: () {
              if (course.id != null) {
                _navigateToDetail(course.id!);
              }
            },
          );
        },
      ),
    );
  }
}
