import 'package:flutter/material.dart';
import '../data/book_catalog.dart';
import 'add_edit_book_screen.dart';

class BookCatalogScreen extends StatelessWidget {
  final bool isAdmin;

  const BookCatalogScreen({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Buku')),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.62,
        ),
        itemCount: bookCatalog.length,
        itemBuilder: (context, index) {
          final item = bookCatalog[index];
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: isAdmin
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddEditBookScreen(
                          catalogBook: item,
                          isAdmin: true,
                        ),
                      ),
                    );
                  }
                : null,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Image.network(
                      item.coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.indigo.shade50,
                        child: const Icon(Icons.menu_book,
                            size: 48, color: Colors.indigo),
                      ),
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: Colors.grey.shade200,
                          child:
                              const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(item.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        if (!isAdmin) ...[
                          const SizedBox(height: 4),
                          const Text('Hanya admin yang bisa menambah',
                              maxLines: 2,
                              style: TextStyle(fontSize: 10, color: Colors.red)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
