class BookModel {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final int stock; // stok yang tersedia (bisa dipinjam)
  final int totalStock; // total stok yang dimiliki perpustakaan

  BookModel({
    this.id = '',
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.stock,
    required this.totalStock,
  });

  factory BookModel.fromMap(String id, Map<String, dynamic> map) {
    return BookModel(
      id: id,
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      stock: map['stock'] ?? 0,
      totalStock: map['totalStock'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'stock': stock,
      'totalStock': totalStock,
    };
  }
}
