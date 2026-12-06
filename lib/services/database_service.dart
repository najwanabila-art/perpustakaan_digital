import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';
import '../models/book_model.dart';
import '../models/loan_model.dart';

class DatabaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  // ===================== AUTH (manual via RTDB) =====================

  /// Registrasi user baru. Return null jika email sudah dipakai.
  Future<String?> registerUser(String name, String nim) async {
  final snapshot = await _db.child('users').get();
  if (snapshot.exists) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    for (var entry in data.entries) {
      final user = Map<String, dynamic>.from(entry.value);
      if (user['nim'] == nim) return null; // NIM sudah terdaftar
    }
  }
  final newRef = _db.child('users').push();
  await newRef.set({
    'name': name,
    'nim': nim,
    'isAdmin': false,
  });
  return newRef.key;
}

Future<UserModel?> loginUser(String name, String nim) async {
  final snapshot = await _db.child('users').get();
  if (!snapshot.exists) return null;

  final data = Map<String, dynamic>.from(snapshot.value as Map);
  for (var entry in data.entries) {
    final user = Map<String, dynamic>.from(entry.value);
    if (user['name'] == name && user['nim'] == nim) {
      return UserModel.fromMap(entry.key, user);
    }
  }
  return null;
}

  // ===================== BOOKS (CRUD) =====================

  Stream<List<BookModel>> getBooks() {
    return _db.child('books').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <BookModel>[];

      final map = Map<String, dynamic>.from(data as Map);
      return map.entries
          .map((e) => BookModel.fromMap(e.key, Map<String, dynamic>.from(e.value)))
          .toList();
    });
  }

  Future<void> addBook(BookModel book) async {
    final newRef = _db.child('books').push();
    await newRef.set(book.toMap());
  }

  Future<void> updateBook(String id, BookModel book) async {
    await _db.child('books').child(id).update(book.toMap());
  }

  Future<void> deleteBook(String id) async {
    await _db.child('books').child(id).remove();
  }

  // ===================== LOANS (Pinjam & Kembalikan) =====================

  Stream<List<LoanModel>> getUserLoans(String userId) {
    return _db.child('loans').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <LoanModel>[];

      final map = Map<String, dynamic>.from(data as Map);
      return map.entries
          .map((e) => LoanModel.fromMap(e.key, Map<String, dynamic>.from(e.value)))
          .where((loan) => loan.userId == userId)
          .toList();
    });
  }

  /// Hitung berapa banyak buku yang sedang dipinjam (belum dikembalikan)
  /// oleh user tertentu.
  Future<int> countActiveLoans(String userId) async {
    final snapshot = await _db.child('loans').get();
    if (!snapshot.exists) return 0;

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    int count = 0;
    for (var entry in data.entries) {
      final loan = Map<String, dynamic>.from(entry.value);
      if (loan['userId'] == userId && loan['status'] == 'dipinjam') {
        count++;
      }
    }
    return count;
  }

  static const int maxActiveLoans = 3;

  /// Meminjam buku. Return null jika berhasil, atau pesan error
  /// jika gagal (misal: sudah mencapai batas maksimal pinjaman).
  Future<String?> borrowBook(String userId, BookModel book) async {
    final activeCount = await countActiveLoans(userId);
    if (activeCount >= maxActiveLoans) {
      return 'Kamu sudah meminjam $maxActiveLoans buku. Kembalikan salah satu buku terlebih dahulu sebelum meminjam lagi.';
    }

    final loanRef = _db.child('loans').push();
    final now = DateTime.now();
    final due = now.add(const Duration(days: 4));

    await loanRef.set({
      'userId': userId,
      'bookId': book.id,
      'bookTitle': book.title,
      'borrowDate': now.toIso8601String(),
      'dueDate': due.toIso8601String(),
      'status': 'dipinjam',
    });

    await _db.child('books').child(book.id).update({
      'stock': book.stock - 1,
    });

    return null; // berhasil
  }

  /// Hapus satu data pinjaman dari histori (baik yang masih dipinjam
  /// maupun yang sudah dikembalikan).
  Future<void> deleteLoan(String loanId) async {
    await _db.child('loans').child(loanId).remove();
  }

  Future<void> returnBook(LoanModel loan) async {
    await _db.child('loans').child(loan.id).update({
      'status': 'dikembalikan',
      'returnDate': DateTime.now().toIso8601String(),
    });

    final bookSnap = await _db.child('books').child(loan.bookId).get();
    if (bookSnap.exists) {
      final bookData = Map<String, dynamic>.from(bookSnap.value as Map);
      final currentStock = bookData['stock'] ?? 0;
      await _db.child('books').child(loan.bookId).update({
        'stock': currentStock + 1,
      });
    }
  }

// ===================== USERS (Admin) =====================

Stream<List<UserModel>> getAllUsers() {
  return _db.child('users').onValue.map((event) {
    final data = event.snapshot.value;
    if (data == null) return <UserModel>[];
    final map = Map<String, dynamic>.from(data as Map);
    return map.entries
        .map((e) => UserModel.fromMap(e.key, Map<String, dynamic>.from(e.value)))
        .toList();
  });
}

Stream<List<LoanModel>> getAllLoans() {
  return _db.child('loans').onValue.map((event) {
    final data = event.snapshot.value;
    if (data == null) return <LoanModel>[];
    final map = Map<String, dynamic>.from(data as Map);
    return map.entries
        .map((e) => LoanModel.fromMap(e.key, Map<String, dynamic>.from(e.value)))
        .toList();
  });
}

Future<void> setUserAdmin(String userId, bool isAdmin) async {
  await _db.child('users').child(userId).update({'isAdmin': isAdmin});
}

Future<void> deleteUser(String userId) async {
  await _db.child('users').child(userId).remove();
}

Future<void> updateBookStock(String bookId, int newStock, int newTotalStock) async {
  await _db.child('books').child(bookId).update({
    'stock': newStock,
    'totalStock': newTotalStock,
  });
}

/// Panggil sekali dari main.dart untuk membuat akun admin pertama.
Future<void> seedAdmin() async {
  final snapshot = await _db.child('users').get();
  if (snapshot.exists) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    for (var entry in data.entries) {
      final user = Map<String, dynamic>.from(entry.value);
      if (user['nim'] == '12345678') return; // Sudah ada, skip
    }
  }
  final ref = _db.child('users').push();
  await ref.set({
    'name': 'Admin Perpustakaan',
    'nim': '12345678',
    'isAdmin': true,
  });
}
}