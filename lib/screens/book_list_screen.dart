import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../services/database_service.dart';
import 'book_detail_screen.dart';

/// Halaman daftar buku untuk USER (Mahasiswa).
/// Menampilkan semua buku yang sudah ditambahkan Admin,
/// dengan fitur pencarian dan tap untuk lihat detail + pinjam.
class BookListScreen extends StatefulWidget {
  final String userId;

  const BookListScreen({super.key, required this.userId});

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final _db = DatabaseService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Buku')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari judul atau penulis...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value.toLowerCase());
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<BookModel>>(
              stream: _db.getBooks(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final books = (snapshot.data ?? [])
                    .where((book) =>
                        book.title.toLowerCase().contains(_searchQuery) ||
                        book.author.toLowerCase().contains(_searchQuery))
                    .toList();

                if (books.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada buku tersedia.\nHubungi Admin untuk menambahkan buku.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: const Icon(Icons.book, color: Colors.indigo),
                        ),
                        title: Text(book.title),
                        subtitle: Text(
                          '${book.author} • Stok: ${book.stock}',
                          style: TextStyle(
                            color: book.stock > 0 ? null : Colors.red,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookDetailScreen(
                                book: book,
                                userId: widget.userId,
                                isAdmin: false,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
