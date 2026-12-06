import 'package:flutter/material.dart';
import 'book_list_screen.dart';
import 'borrowed_books_screen.dart';
import 'profile_screen.dart';
import 'admin/admin_books_screen.dart';
import 'admin/admin_loans_screen.dart';
import 'admin/admin_users_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final String userNim;
  final bool isAdmin;

  const HomeScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.userNim,
    required this.isAdmin,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // ---- Tab untuk USER BIASA ----
    // ---- Tab untuk USER BIASA ----
    if (!widget.isAdmin) {
      // Ditambahkan List<Widget> secara eksplisit
      final List<Widget> screens = [
        BookListScreen(userId: widget.userId),
        BorrowedBooksScreen(userId: widget.userId),
        ProfileScreen(
          userId: widget.userId,
          userName: widget.userName,
          userNim: widget.userNim,
          isAdmin: false,
        ),
      ];

      return Scaffold(
        body: IndexedStack(index: _currentIndex, children: screens),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Buku'),
            BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Pinjaman'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      );
    }

    // ---- Tab untuk ADMIN ----
    // Ditambahkan List<Widget> secara eksplisit
    final List<Widget> adminScreens = [
      AdminBooksScreen(),
      AdminLoansScreen(),
      AdminUsersScreen(currentAdminId: widget.userId),
      ProfileScreen(
        userId: widget.userId,
        userName: widget.userName,
        userNim: widget.userNim,
        isAdmin: true,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: adminScreens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: Colors.indigo,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.library_books), label: 'Kelola Buku'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Pinjaman'),
          BottomNavigationBarItem(icon: Icon(Icons.manage_accounts), label: 'Pengguna'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}