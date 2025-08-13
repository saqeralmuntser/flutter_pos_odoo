class CategoryModel {
  final int id;
  final String name;
  final int? parentId;
  final int? sequence;
  final String? imageUrl;

  CategoryModel({
    required this.id,
    required this.name,
    this.parentId,
    this.sequence,
    this.imageUrl,
  });

  Map<String, dynamic> toLocalDb() => {
        'id': id,
        'name': name,
        'parent_id': parentId,
        'sequence': sequence,
        'image_url': imageUrl,
      };
}
