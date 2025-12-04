import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';
import '../../models/book_model.dart';

class ImportBooksScreen extends StatefulWidget {
  const ImportBooksScreen({super.key});

  @override
  State<ImportBooksScreen> createState() => _ImportBooksScreenState();
}

class _ImportBooksScreenState extends State<ImportBooksScreen> {
  final _searchController = TextEditingController();
  String _selectedSubject = 'fiction';

  final List<Map<String, String>> _subjects = [
    {'value': 'fiction', 'label': 'Tiểu thuyết'},
    {'value': 'science', 'label': 'Khoa học'},
    {'value': 'history', 'label': 'Lịch sử'},
    {'value': 'programming', 'label': 'Lập trình'},
    {'value': 'business', 'label': 'Kinh doanh'},
    {'value': 'art', 'label': 'Nghệ thuật'},
    {'value': 'children', 'label': 'Thiếu nhi'},
    {'value': 'romance', 'label': 'Tình cảm'},
    {'value': 'mystery', 'label': 'Trinh thám'},
    {'value': 'fantasy', 'label': 'Giả tưởng'},
  ];

  @override
  void initState() {
    super.initState();
    // Load trending books by default
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BookProvider>(
        context,
        listen: false,
      ).loadTrendingBooksFromApi();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import sách từ thư viện'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm sách...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                    onSubmitted: (value) => _searchBooks(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _searchBooks,
                  icon: const Icon(Icons.search, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.white24),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Subject filter
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: _subjects.length,
              itemBuilder: (context, index) {
                final subject = _subjects[index];
                final isSelected = _selectedSubject == subject['value'];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(subject['label']!),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedSubject = subject['value']!);
                      _loadBySubject();
                    },
                    selectedColor: const Color(0xFF2563EB).withOpacity(0.2),
                    checkmarkColor: const Color(0xFF2563EB),
                  ),
                );
              },
            ),
          ),

          // Quick actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Provider.of<BookProvider>(
                        context,
                        listen: false,
                      ).loadTrendingBooksFromApi();
                    },
                    icon: const Icon(Icons.trending_up),
                    label: const Text('Trending'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _loadBySubject,
                    icon: const Icon(Icons.category),
                    label: const Text('Theo chủ đề'),
                  ),
                ),
              ],
            ),
          ),

          // Books list
          Expanded(
            child: Consumer<BookProvider>(
              builder: (context, bookProvider, child) {
                if (bookProvider.isLoadingApi) {
                  return const Center(child: CircularProgressIndicator());
                }

                final books = bookProvider.apiBooks;

                if (books.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.library_books, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Không có sách nào'),
                        Text(
                          'Tìm kiếm hoặc chọn chủ đề để xem sách',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return _buildBookCard(book);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(BookModel book) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book cover
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: book.imageUrl != null
                  ? Image.network(
                      book.imageUrl!,
                      width: 80,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 120,
                        color: Colors.grey[300],
                        child: const Icon(Icons.book, size: 40),
                      ),
                    )
                  : Container(
                      width: 80,
                      height: 120,
                      color: Colors.grey[300],
                      child: const Icon(Icons.book, size: 40),
                    ),
            ),
            const SizedBox(width: 12),

            // Book info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.author,
                    style: TextStyle(color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          book.category,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${book.publishedYear}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.description,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Import button
            Column(
              children: [
                IconButton(
                  onPressed: () => _importBook(book),
                  icon: const Icon(Icons.add_circle),
                  color: Colors.green,
                  tooltip: 'Import sách',
                ),
                const Text(
                  'Import',
                  style: TextStyle(fontSize: 10, color: Colors.green),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _searchBooks() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      Provider.of<BookProvider>(
        context,
        listen: false,
      ).searchBooksFromApi(query);
    }
  }

  void _loadBySubject() {
    Provider.of<BookProvider>(
      context,
      listen: false,
    ).loadBooksBySubjectFromApi(_selectedSubject);
  }

  Future<void> _importBook(BookModel book) async {
    try {
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      await bookProvider.importBookFromApi(book);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã import "${book.title}" - Chờ duyệt'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
