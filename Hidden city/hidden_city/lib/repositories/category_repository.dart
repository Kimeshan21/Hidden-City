import '../services/supabase_service.dart';

class PlaceCategory {
  final int id;
  final String name;

  const PlaceCategory({required this.id, required this.name});
}

class CategoryRepository {
  Future<List<PlaceCategory>> fetchCategories() async {
    final rows = await SupabaseService.client
        .from('categories')
        .select('id, name')
        .order('name');
    return rows
        .map(
          (row) => PlaceCategory(
            id: (row['id'] as num).toInt(),
            name: row['name'] as String,
          ),
        )
        .toList();
  }
}
