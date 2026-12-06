import 'package:flutter/material.dart';
import '../../models/loan_model.dart';
import '../../services/database_service.dart';

/// Screen untuk admin melihat & memproses semua pinjaman.
class AdminLoansScreen extends StatefulWidget {
  const AdminLoansScreen({super.key});

  @override
  State<AdminLoansScreen> createState() => _AdminLoansScreenState();
}

class _AdminLoansScreenState extends State<AdminLoansScreen>
    with SingleTickerProviderStateMixin {
  final _db = DatabaseService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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

  Future<void> _deleteLoan(LoanModel loan) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat'),
        content: Text(
          'Hapus riwayat peminjaman "${loan.bookTitle}" dari sistem?',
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

  Widget _buildLoanList(List<LoanModel> loans) {
    if (loans.isEmpty) {
      return const Center(child: Text('Tidak ada data'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: loans.length,
      itemBuilder: (context, i) {
        final loan = loans[i];
        final isBorrowed = loan.status == 'dipinjam';
        final overdue = isBorrowed && _isOverdue(loan.dueDate);

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          color: overdue ? Colors.red.shade50 : null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: overdue
                  ? Colors.red.shade100
                  : (isBorrowed ? Colors.orange.shade100 : Colors.green.shade100),
              child: Icon(
                overdue
                    ? Icons.warning
                    : (isBorrowed ? Icons.access_time : Icons.check_circle),
                color: overdue
                    ? Colors.red
                    : (isBorrowed ? Colors.orange : Colors.green),
              ),
            ),
            title: Text(loan.bookTitle,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              'ID Peminjam: ${loan.userId.substring(0, 8)}...\n'
              'Pinjam: ${_formatDate(loan.borrowDate)}'
              '${isBorrowed ? '\nJatuh tempo: ${_formatDate(loan.dueDate)}' : '\nDikembalikan: ${_formatDate(loan.returnDate ?? '')}'}',
            ),
            isThreeLine: true,
            trailing: isBorrowed
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: overdue ? Colors.red.shade100 : Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      overdue ? 'Terlambat ⚠️' : 'Menunggu\nDikembalikan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: overdue ? Colors.red.shade700 : Colors.orange.shade800,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Selesai',
                        style: TextStyle(color: Colors.green, fontSize: 12),
                      ),
                      SizedBox(
                          width: 60,
                          child: IconButton(
      icon: const Icon(Icons.delete_outline, color: Colors.red),
      tooltip: 'Hapus riwayat',
      onPressed: () => _deleteLoan(loan),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
                        ),
                     ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Semua Pinjaman'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Dipinjam'),
            Tab(text: 'Dikembalikan'),
          ],
        ),
      ),
      body: StreamBuilder<List<LoanModel>>(
        stream: _db.getAllLoans(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final all = snapshot.data ?? [];
          final dipinjam = all.where((l) => l.status == 'dipinjam').toList()
            ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
          final dikembalikan =
              all.where((l) => l.status == 'dikembalikan').toList()
                ..sort((a, b) => b.returnDate!.compareTo(a.returnDate!));

          return TabBarView(
            controller: _tabController,
            children: [
              _buildLoanList(dipinjam),
              _buildLoanList(dikembalikan),
            ],
          );
        },
      ),
    );
  }
}
