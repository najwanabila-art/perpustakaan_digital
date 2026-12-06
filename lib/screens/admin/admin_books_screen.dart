import 'package:flutter/material.dart';
import '../../models/book_model.dart';
import '../../services/database_service.dart';
import '../add_edit_book_screen.dart';
import '../book_detail_screen.dart';

/// Screen manajemen buku untuk admin: CRUD + kelola stok.
class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({super.key});

  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  final _db = DatabaseService();
  String _search = '';

  Future<void> _deleteBook(BuildContext context, BookModel book) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: Text('Hapus "${book.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) await _db.deleteBook(book.id);
  }

  Future<void> _editStock(BuildContext context, BookModel book) async {
    int newTotal = book.totalStock;
    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: Text('Ubah Stok: ${book.title}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Stok tersedia: ${book.stock} | Total: ${book.totalStock}'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          if (newTotal > 0) {
                            setLocal(() => newTotal--);
                          }
                        },
                      ),
                      Text(
                        '$newTotal',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () {
                          setLocal(() => newTotal++);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal')),
                ElevatedButton(
                  onPressed: () async {
                    final diff = newTotal - book.totalStock;
                    final newAvailable = (book.stock + diff).clamp(0, newTotal);
                    await _db.updateBookStock(book.id, newAvailable, newTotal);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Buku'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari judul atau penulis...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _search = v.toLowerCase()),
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
                    .where((b) =>
                        b.title.toLowerCase().contains(_search) ||
                        b.author.toLowerCase().contains(_search))
                    .toList();

                if (books.isEmpty) {
                  return const Center(child: Text('Belum ada buku'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: books.length,
                  itemBuilder: (context, i) {
                    final book = books[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: const Icon(Icons.book, color: Colors.indigo),
                        ),
                        title: Text(book.title,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            '${book.author} • ${book.category}\nStok: ${book.stock}/${book.totalStock}'),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (val) {
                            if (val == 'edit') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddEditBookScreen(
                                      book: book, isAdmin: true),
                                ),
                              );
                            } else if (val == 'stock') {
                              _editStock(context, book);
                            } else if (val == 'delete') {
                              _deleteBook(context, book);
                            } else if (val == 'detail') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookDetailScreen(
                                    book: book,
                                    userId: '',
                                    isAdmin: true,
                                  ),
                                ),
                              );
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'detail', child: Text('Lihat Detail')),
                            PopupMenuItem(value: 'edit', child: Text('Edit Buku')),
                            PopupMenuItem(value: 'stock', child: Text('Ubah Stok')),
                            PopupMenuItem(
                                value: 'delete',
                                child: Text('Hapus', style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditBookScreen(isAdmin: true),
            ),
          );
    },
        icon: const Icon(
          Icons.add, 
          color: Colors.white, 
        ),
        label: const Text(
          'Tambah Buku',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.indigo,
      ),
    );
  }
}