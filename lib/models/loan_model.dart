class LoanModel {
  final String id;
  final String userId;
  final String bookId;
  final String bookTitle;
  final String borrowDate;
  final String dueDate;
  final String? returnDate;
  final String status; // 'dipinjam' atau 'dikembalikan'

  LoanModel({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.bookTitle,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
  });

  factory LoanModel.fromMap(String id, Map<String, dynamic> map) {
    return LoanModel(
      id: id,
      userId: map['userId'] ?? '',
      bookId: map['bookId'] ?? '',
      bookTitle: map['bookTitle'] ?? '',
      borrowDate: map['borrowDate'] ?? '',
      dueDate: map['dueDate'] ?? '',
      returnDate: map['returnDate'],
      status: map['status'] ?? '',
    );
  }
}
