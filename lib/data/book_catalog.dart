/// Model sederhana untuk data buku di katalog (belum masuk database).
class CatalogBook {
  final String title;
  final String author;
  final String category;
  final String description;
  final String coverUrl;

  const CatalogBook({
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.coverUrl,
  });
}

/// Daftar 10 buku contoh yang bisa dipilih dari katalog.
final List<CatalogBook> bookCatalog = [
  CatalogBook(
    title: 'Atomic Habits',
    author: 'James Clear',
    category: 'Self Improvement',
    description: 'Cara membangun kebiasaan baik dan menghilangkan kebiasaan buruk secara bertahap.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780735211292-M.jpg',
  ),
  CatalogBook(
    title: 'Sapiens: A Brief History of Humankind',
    author: 'Yuval Noah Harari',
    category: 'Sejarah',
    description: 'Sejarah singkat umat manusia dari masa lalu hingga kini.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780062316097-M.jpg',
  ),
  CatalogBook(
    title: 'The Alchemist',
    author: 'Paulo Coelho',
    category: 'Novel',
    description: 'Kisah perjalanan seorang gembala muda mencari harta dan tujuan hidupnya.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780062315007-M.jpg',
  ),
  CatalogBook(
    title: '1984',
    author: 'George Orwell',
    category: 'Novel',
    description: 'Kisah dystopia tentang pengawasan total negara terhadap warganya.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780451524935-M.jpg',
  ),
  CatalogBook(
    title: 'To Kill a Mockingbird',
    author: 'Harper Lee',
    category: 'Novel',
    description: 'Kisah tentang keadilan dan moralitas di kota kecil Amerika.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780061120084-M.jpg',
  ),
  CatalogBook(
    title: 'The Da Vinci Code',
    author: 'Dan Brown',
    category: 'Thriller',
    description: 'Misteri dan teka-teki seputar simbol-simbol sejarah dan keagamaan.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780307474278-M.jpg',
  ),
  CatalogBook(
    title: 'Rich Dad Poor Dad',
    author: 'Robert T. Kiyosaki',
    category: 'Finansial',
    description: 'Pelajaran tentang uang dan investasi dari dua sosok ayah yang berbeda.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9781612680194-M.jpg',
  ),
  CatalogBook(
    title: 'The Subtle Art of Not Giving a F*ck',
    author: 'Mark Manson',
    category: 'Self Improvement',
    description: 'Pendekatan berbeda dalam menjalani hidup yang lebih baik.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780062457714-M.jpg',
  ),
  CatalogBook(
    title: 'Think and Grow Rich',
    author: 'Napoleon Hill',
    category: 'Finansial',
    description: 'Prinsip-prinsip sukses dari studi terhadap orang-orang kaya.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9781585424337-M.jpg',
  ),
  CatalogBook(
    title: 'The Power of Habit',
    author: 'Charles Duhigg',
    category: 'Self Improvement',
    description: 'Mengapa kita melakukan apa yang kita lakukan, dan cara mengubahnya.',
    coverUrl: 'https://covers.openlibrary.org/b/isbn/9780812981605-M.jpg',
  ),
];
