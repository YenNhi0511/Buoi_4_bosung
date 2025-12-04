import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../providers/book_provider.dart';
import '../../models/book_model.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../services/database_service.dart';

class EditBookScreen extends StatefulWidget {
  final BookModel book;

  const EditBookScreen({super.key, required this.book});

  @override
  State<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends State<EditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _isbnController;
  late TextEditingController _descriptionController;
  late TextEditingController _publishedYearController;
  late TextEditingController _totalCopiesController;
  late TextEditingController _availableCopiesController;

  late String _selectedCategory;
  late String _selectedStatus;
  File? _selectedImage;
  bool _isLoading = false;

  final List<String> _categories = [
    'Văn học',
    'Khoa học',
    'Lịch sử',
    'Kinh tế',
    'Công nghệ',
    'Y học',
    'Nghệ thuật',
    'Khác',
  ];

  final List<String> _statuses = ['available', 'borrowed', 'reserved'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book.title);
    _authorController = TextEditingController(text: widget.book.author);
    _isbnController = TextEditingController(text: widget.book.isbn);
    _descriptionController = TextEditingController(
      text: widget.book.description,
    );
    _publishedYearController = TextEditingController(
      text: widget.book.publishedYear.toString(),
    );
    _totalCopiesController = TextEditingController(
      text: widget.book.totalCopies.toString(),
    );
    _availableCopiesController = TextEditingController(
      text: widget.book.availableCopies.toString(),
    );
    _selectedCategory = widget.book.category;
    _selectedStatus = widget.book.status;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa sách'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _showDeleteDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image picker
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey[100],
                    ),
                    child: _selectedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _selectedImage!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : widget.book.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              widget.book.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.book,
                                size: 48,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate,
                                size: 48,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Chọn ảnh bìa',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              CustomTextField(
                controller: _titleController,
                labelText: 'Tên sách *',
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Vui lòng nhập tên sách';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _authorController,
                labelText: 'Tác giả *',
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Vui lòng nhập tên tác giả';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _isbnController,
                labelText: 'ISBN',
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _categories.contains(_selectedCategory)
                    ? _selectedCategory
                    : 'Khác',
                decoration: const InputDecoration(
                  labelText: 'Thể loại *',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value ?? 'Văn học');
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Trạng thái *',
                  border: OutlineInputBorder(),
                ),
                items: _statuses.map((status) {
                  String label;
                  switch (status) {
                    case 'available':
                      label = 'Có sẵn';
                      break;
                    case 'borrowed':
                      label = 'Đã mượn';
                      break;
                    case 'reserved':
                      label = 'Đã đặt trước';
                      break;
                    default:
                      label = status;
                  }
                  return DropdownMenuItem(value: status, child: Text(label));
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedStatus = value ?? 'available');
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _publishedYearController,
                labelText: 'Năm xuất bản *',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Vui lòng nhập năm xuất bản';
                  }
                  final year = int.tryParse(value!);
                  if (year == null ||
                      year < 1000 ||
                      year > DateTime.now().year) {
                    return 'Năm xuất bản không hợp lệ';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _totalCopiesController,
                      labelText: 'Tổng bản sao *',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Bắt buộc';
                        }
                        final copies = int.tryParse(value!);
                        if (copies == null || copies < 1) {
                          return 'Phải > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _availableCopiesController,
                      labelText: 'Còn lại *',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Bắt buộc';
                        }
                        final available = int.tryParse(value!);
                        final total = int.tryParse(_totalCopiesController.text);
                        if (available == null || available < 0) {
                          return 'Không hợp lệ';
                        }
                        if (total != null && available > total) {
                          return 'Vượt quá tổng';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _descriptionController,
                labelText: 'Mô tả',
                maxLines: 4,
              ),

              const SizedBox(height: 32),

              CustomButton(
                onPressed: _isLoading ? null : _updateBook,
                text: 'Cập nhật sách',
                isLoading: _isLoading,
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() => _selectedImage = File(image.path));
    }
  }

  Future<void> _updateBook() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageUrl = widget.book.imageUrl;

      // Nếu chọn ảnh mới, lưu đường dẫn local (không dùng Firebase)
      if (_selectedImage != null) {
        imageUrl = _selectedImage!.path;
      }

      final updatedBook = widget.book.copyWith(
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        isbn: _isbnController.text.trim(),
        category: _selectedCategory,
        description: _descriptionController.text.trim(),
        status: _selectedStatus,
        imageUrl: imageUrl,
        publishedYear: int.parse(_publishedYearController.text),
        totalCopies: int.parse(_totalCopiesController.text),
        availableCopies: int.parse(_availableCopiesController.text),
        updatedAt: DateTime.now(),
      );

      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      await bookProvider.updateBook(updatedBook);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật sách thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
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
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa sách'),
        content: Text('Bạn có chắc chắn muốn xóa "${widget.book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteBook();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteBook() async {
    setState(() => _isLoading = true);

    try {
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      await bookProvider.deleteBook(widget.book.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Xóa sách thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _descriptionController.dispose();
    _publishedYearController.dispose();
    _totalCopiesController.dispose();
    _availableCopiesController.dispose();
    super.dispose();
  }
}
