import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../services/database_service.dart';
import '../data/book_catalog.dart';

class AddEditBookScreen extends StatefulWidget {
  final BookModel? book;
  final CatalogBook? catalogBook;
  final bool isAdmin;

  const AddEditBookScreen({
    super.key,
    this.book,
    this.catalogBook,
    required this.isAdmin,
  });

  @override
  State<AddEditBookScreen> createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends State<AddEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseService();

  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _categoryController;
  late TextEditingController _descriptionController;

  bool _isLoading = false;
  bool get _isEdit => widget.book != null;

  // Stok dikelola via integer, bukan TextEditingController
  late int _totalStock;

  @override
  void initState() {
    super.initState();
    final book = widget.book;
    final catalog = widget.catalogBook;

    _titleController = TextEditingController(text: book?.title ?? catalog?.title ?? '');
    _authorController = TextEditingController(text: book?.author ?? catalog?.author ?? '');
    _categoryController = TextEditingController(text: book?.category ?? catalog?.category ?? '');
    _descriptionController = TextEditingController(text: book?.description ?? catalog?.description ?? '');
    _totalStock = book?.totalStock ?? 1;
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    if (_isEdit) {
      final oldBook = widget.book!;
      final diff = _totalStock - oldBook.totalStock;
      final newStock = (oldBook.stock + diff).clamp(0, _totalStock);

      final newBook = BookModel(
        id: oldBook.id,
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        category: _categoryController.text.trim(),
        description: _descriptionController.text.trim(),
        stock: newStock,
        totalStock: _totalStock,
      );
      await _db.updateBook(oldBook.id, newBook);
    } else {
      final newBook = BookModel(
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        category: _categoryController.text.trim(),
        description: _descriptionController.text.trim(),
        stock: _totalStock,
        totalStock: _totalStock,
      );
      await _db.addBook(newBook);
    }

    setState(() => _isLoading = false);
    if (!mounted) return;

    // Tampilkan snackbar berhasil
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEdit ? 'Buku berhasil diubah!' : 'Buku berhasil ditambahkan!'),
        backgroundColor: Colors.green,
      ),
    );

    // Pop cukup sekali, kembali ke halaman sebelumnya
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Akses Ditolak')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('Hanya admin yang dapat mengelola buku.',
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    String appBarTitle;
    if (_isEdit) {
      appBarTitle = 'Edit: ${widget.book!.title}';
    } else if (widget.catalogBook != null) {
      appBarTitle = 'Tambah: ${widget.catalogBook!.title}';
    } else {
      appBarTitle = 'Tambah Buku';
    }

    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Cover katalog (jika dari rekomendasi)
              if (widget.catalogBook != null) ...[
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      widget.catalogBook!.coverUrl,
                      height: 150,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 150,
                        width: 110,
                        color: Colors.indigo.shade50,
                        child: const Icon(Icons.menu_book, size: 48, color: Colors.indigo),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                    labelText: 'Judul Buku', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                    labelText: 'Penulis', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Penulis wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(
                    labelText: 'Kategori', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Kategori wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              // ===== STOK dengan tombol +/- =====
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jumlah Stok Total',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$_totalStock buku',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    // Tombol kurang
                    IconButton(
                      onPressed: _totalStock > 1
                          ? () => setState(() => _totalStock--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                      color: Colors.red,
                      iconSize: 32,
                      tooltip: 'Kurangi stok',
                    ),
                    const SizedBox(width: 8),
                    // Tombol tambah
                    IconButton(
                      onPressed: () => setState(() => _totalStock++),
                      icon: const Icon(Icons.add_circle_outline),
                      color: Colors.green,
                      iconSize: 32,
                      tooltip: 'Tambah stok',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                    labelText: 'Deskripsi', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Deskripsi wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveBook,
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Buku'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
