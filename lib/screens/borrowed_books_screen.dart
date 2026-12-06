import 'package:flutter/material.dart';
import '../models/loan_model.dart';
import '../services/database_service.dart';

class BorrowedBooksScreen extends StatefulWidget {
  final String userId;

  const BorrowedBooksScreen({super.key, required this.userId});

  @override
  State<BorrowedBooksScreen> createState() => _BorrowedBooksScreenState();
}

class _BorrowedBooksScreenState extends State<BorrowedBooksScreen> {
  final _db = DatabaseService();
  bool _popupShown = false;

  Future<void> _returnBook(LoanModel loan) async {
    await _db.returnBook(loan);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Buku berhasil dikembalikan')),
    );
  }

  Future<void> _deleteLoan(LoanModel loan) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat'),
        content: Text(
          'Hapus riwayat peminjaman "${loan.bookTitle}" dari daftar ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _db.deleteLoan(loan.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Riwayat "${loan.bookTitle}" dihapus')),
      );
    }
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return isoDate;
    }
  }

  bool _isOverdue(String dueDate) {
    try {
      return DateTime.parse(dueDate).isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  void _showOverdueDialog(List<LoanModel> overdueLoans) {
    if (_popupShown) return;
    _popupShown = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded,
              color: Colors.red, size: 40),
          title: const Text('Buku Terlambat Dikembalikan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                overdueLoans.length == 1
                    ? 'Kamu memiliki 1 buku yang sudah lewat jatuh tempo:'
                    : 'Kamu memiliki ${overdueLoans.length} buku yang sudah lewat jatuh tempo:',
              ),
              const SizedBox(height: 10),
              ...overdueLoans.map(
                (loan) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${loan.bookTitle} (jatuh tempo: ${_formatDate(loan.dueDate)})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Segera kembalikan agar bisa meminjam buku lain.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pinjaman Saya')),
      body: StreamBuilder<List<LoanModel>>(
        stream: _db.getUserLoans(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final loans = List<LoanModel>.from(snapshot.data ?? []);

          final overdueLoans = loans
              .where((l) => l.status == 'dipinjam' && _isOverdue(l.dueDate))
              .toList();

          if (overdueLoans.isNotEmpty) {
            _showOverdueDialog(overdueLoans);
          }

          if (loans.isEmpty) {
            return const Center(child: Text('Belum ada buku yang dipinjam'));
          }

          // Tampilkan yang masih dipinjam dulu
          loans.sort((a, b) {
            if (a.status == b.status) return 0;
            return a.status == 'dipinjam' ? -1 : 1;
          });

          return Column(
            children: [
              // ===== BANNER PERINGATAN TERLAMBAT =====
              if (overdueLoans.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  color: Colors.red.shade50,
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.red),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          overdueLoans.length == 1
                              ? '1 buku terlambat dikembalikan!'
                              : '${overdueLoans.length} buku terlambat dikembalikan!',
                          style: TextStyle(
                            color: Colors.red.shade800,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: loans.length,
                  itemBuilder: (context, index) {
                    final loan = loans[index];
                    final isBorrowed = loan.status == 'dipinjam';
                    final overdue = isBorrowed && _isOverdue(loan.dueDate);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: overdue ? Colors.red.shade50 : null,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: overdue
                              ? Colors.red.shade100
                              : (isBorrowed
                                  ? Colors.orange.shade100
                                  : Colors.green.shade100),
                          child: Icon(
                            overdue
                                ? Icons.warning
                                : (isBorrowed
                                    ? Icons.access_time
                                    : Icons.check_circle),
                            color: overdue
                                ? Colors.red
                                : (isBorrowed ? Colors.orange : Colors.green),
                          ),
                        ),
                        title: Text(loan.bookTitle),
                        subtitle: Text(
                          isBorrowed
                              ? 'Pinjam: ${_formatDate(loan.borrowDate)}\n'
                                  'Jatuh tempo: ${_formatDate(loan.dueDate)}'
                                  '${overdue ? ' ⚠️ TERLAMBAT' : ''}'
                              : 'Dikembalikan: ${_formatDate(loan.returnDate ?? "")}',
                          style: TextStyle(
                            color: overdue ? Colors.red.shade700 : null,
                            fontWeight: overdue ? FontWeight.w600 : null,
                          ),
                        ),
                        isThreeLine: isBorrowed,
                        trailing: isBorrowed
                            ? ElevatedButton(
                                onPressed: () => _returnBook(loan),
                                style: overdue
                                    ? ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                      )
                                    : null,
                                child: const Text('Kembalikan'),
                              )
                            : IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                tooltip: 'Hapus riwayat',
                                onPressed: () => _deleteLoan(loan),
                              ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
