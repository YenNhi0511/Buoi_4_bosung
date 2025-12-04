import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';

class OpenLibraryService {
  static const String _baseUrl = 'https://openlibrary.org';

  // Tìm kiếm sách từ Open Library API
  Future<List<BookModel>> searchBooks(String query, {int limit = 20}) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final url = '$_baseUrl/search.json?q=$encodedQuery&limit=$limit';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final docs = data['docs'] as List<dynamic>? ?? [];

        return docs.map((doc) => _parseBookFromApi(doc)).toList();
      }
      return [];
    } catch (e) {
      print('Error searching books: $e');
      return [];
    }
  }

  // Lấy sách theo chủ đề
  Future<List<BookModel>> getBooksBySubject(
    String subject, {
    int limit = 20,
  }) async {
    try {
      final encodedSubject = Uri.encodeComponent(subject);
      final url = '$_baseUrl/subjects/$encodedSubject.json?limit=$limit';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final works = data['works'] as List<dynamic>? ?? [];

        return works.map((work) => _parseWorkFromApi(work, subject)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting books by subject: $e');
      return [];
    }
  }

  // Lấy sách phổ biến/trending
  Future<List<BookModel>> getTrendingBooks({int limit = 20}) async {
    try {
      final url = '$_baseUrl/trending/daily.json?limit=$limit';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final works = data['works'] as List<dynamic>? ?? [];

        return works.map((work) => _parseTrendingFromApi(work)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting trending books: $e');
      return [];
    }
  }

  // Lấy sách mới
  Future<List<BookModel>> getRecentBooks({int limit = 20}) async {
    // Dùng search với sort theo năm mới nhất
    try {
      final url = '$_baseUrl/search.json?q=*&sort=new&limit=$limit';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final docs = data['docs'] as List<dynamic>? ?? [];

        return docs.map((doc) => _parseBookFromApi(doc)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting recent books: $e');
      return [];
    }
  }

  // Parse từ search results
  BookModel _parseBookFromApi(Map<String, dynamic> doc) {
    final coverId = doc['cover_i'];
    String? imageUrl;
    if (coverId != null) {
      imageUrl = 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
    }

    final authors = doc['author_name'] as List<dynamic>?;
    final author = authors?.isNotEmpty == true
        ? authors!.first
        : 'Unknown Author';

    final publishYear =
        doc['first_publish_year'] ??
        (doc['publish_year'] as List?)?.first ??
        2023;

    final isbn =
        (doc['isbn'] as List?)?.first ??
        doc['key']?.toString().replaceAll('/works/', '') ??
        DateTime.now().millisecondsSinceEpoch.toString();

    final subjects = doc['subject'] as List<dynamic>?;
    String category = 'Khác';
    if (subjects != null && subjects.isNotEmpty) {
      category = _mapCategory(subjects.first.toString());
    }

    return BookModel(
      id: 'api_${doc['key']?.toString().replaceAll('/works/', '') ?? DateTime.now().millisecondsSinceEpoch}',
      title: doc['title'] ?? 'Unknown Title',
      author: author.toString(),
      isbn: isbn.toString(),
      category: category,
      description:
          doc['first_sentence']?.toString() ??
          'Sách được lấy từ Open Library API',
      status: 'available',
      imageUrl: imageUrl,
      publishedYear: publishYear is int
          ? publishYear
          : int.tryParse(publishYear.toString()) ?? 2023,
      totalCopies: 5,
      availableCopies: 5,
      isApproved: false, // Mặc định chưa duyệt
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Parse từ subjects
  BookModel _parseWorkFromApi(Map<String, dynamic> work, String subject) {
    final coverId = work['cover_id'];
    String? imageUrl;
    if (coverId != null) {
      imageUrl = 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
    }

    final authors = work['authors'] as List<dynamic>?;
    String author = 'Unknown Author';
    if (authors != null && authors.isNotEmpty) {
      author = authors.first['name'] ?? 'Unknown Author';
    }

    final publishYear = work['first_publish_year'] ?? 2023;

    return BookModel(
      id: 'api_${work['key']?.toString().replaceAll('/works/', '') ?? DateTime.now().millisecondsSinceEpoch}',
      title: work['title'] ?? 'Unknown Title',
      author: author,
      isbn:
          work['key']?.toString().replaceAll('/works/', '') ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      category: _mapCategory(subject),
      description:
          work['description']?.toString() ?? 'Sách thuộc chủ đề: $subject',
      status: 'available',
      imageUrl: imageUrl,
      publishedYear: publishYear is int
          ? publishYear
          : int.tryParse(publishYear.toString()) ?? 2023,
      totalCopies: 5,
      availableCopies: 5,
      isApproved: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Parse từ trending
  BookModel _parseTrendingFromApi(Map<String, dynamic> work) {
    final coverId = work['cover_i'] ?? work['cover_id'];
    String? imageUrl;
    if (coverId != null) {
      imageUrl = 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
    }

    final authorName = work['author_name'] as List<dynamic>?;
    String author = 'Unknown Author';
    if (authorName != null && authorName.isNotEmpty) {
      author = authorName.first.toString();
    }

    final publishYear = work['first_publish_year'] ?? 2023;

    return BookModel(
      id: 'api_${work['key']?.toString().replaceAll('/works/', '') ?? DateTime.now().millisecondsSinceEpoch}',
      title: work['title'] ?? 'Unknown Title',
      author: author,
      isbn:
          work['key']?.toString().replaceAll('/works/', '') ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      category: 'Phổ biến',
      description: 'Sách đang thịnh hành trên Open Library',
      status: 'available',
      imageUrl: imageUrl,
      publishedYear: publishYear is int
          ? publishYear
          : int.tryParse(publishYear.toString()) ?? 2023,
      totalCopies: 5,
      availableCopies: 5,
      isApproved: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Map category tiếng Anh sang tiếng Việt
  String _mapCategory(String subject) {
    final lower = subject.toLowerCase();
    if (lower.contains('fiction') || lower.contains('novel')) {
      return 'Văn học';
    } else if (lower.contains('science') ||
        lower.contains('physics') ||
        lower.contains('chemistry')) {
      return 'Khoa học';
    } else if (lower.contains('history')) {
      return 'Lịch sử';
    } else if (lower.contains('economic') ||
        lower.contains('business') ||
        lower.contains('finance')) {
      return 'Kinh tế';
    } else if (lower.contains('technology') ||
        lower.contains('computer') ||
        lower.contains('programming')) {
      return 'Công nghệ';
    } else if (lower.contains('medicine') || lower.contains('health')) {
      return 'Y học';
    } else if (lower.contains('art') ||
        lower.contains('music') ||
        lower.contains('design')) {
      return 'Nghệ thuật';
    } else if (lower.contains('self-help') || lower.contains('psychology')) {
      return 'Kỹ năng sống';
    } else if (lower.contains('children') || lower.contains('kids')) {
      return 'Thiếu nhi';
    } else if (lower.contains('love') || lower.contains('romance')) {
      return 'Tình cảm';
    }
    return 'Khác';
  }
}
