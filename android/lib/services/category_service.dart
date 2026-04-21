import '../model/category_model.dart';
import '../repositories/category_repository.dart';

class CategoryService {
  late CategoryRepository _categoryRepository;

  CategoryService() {
    _categoryRepository = CategoryRepository();
  }

  Future<List<Category>> getAllCategories() async {
    return _categoryRepository.getAllCategories();
  }
}
