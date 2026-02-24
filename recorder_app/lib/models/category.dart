class Category {
  final String id;
  String name;
  int order;

  Category({
    required this.id,
    required this.name,
    this.order = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'order': order,
      };

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as String,
        name: json['name'] as String,
        order: json['order'] as int? ?? 0,
      );

  Category copyWith({String? name, int? order}) => Category(
        id: id,
        name: name ?? this.name,
        order: order ?? this.order,
      );
}
