import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../providers/book_provider.dart';
import '../../models/book_model.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _isbnController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _publishedYearController = TextEditingController();
  final _totalCopiesController = TextEditingController(text: '1');

  String _selectedCategory = 'Văn học';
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
    'Khác'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm sách mới'),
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
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Chọn ảnh bìa', style: TextStyle(color: Colors.grey)),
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
                value: _selectedCategory,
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
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Vui lòng chọn thể loại';
                  }
                  return null;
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
                  if (year == null || year < 1000 || year > DateTime.now().year) {
                    return 'Năm xuất bản không hợp lệ';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _totalCopiesController,
                labelText: 'Số lượng bản sao *',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Vui lòng nhập số lượng';
                  }
                  final copies = int.tryParse(value!);
                  if (copies == null || copies < 1) {
                    return 'Số lượng phải lớn hơn 0';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _descriptionController,
                labelText: 'Mô tả',
                maxLines: 4,
              ),

              const SizedBox(height: 32),

              CustomButton(
                onPressed: _isLoading ? null : _addBook,
                text: 'Thêm sách',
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
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  Future<void> _addBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final book = BookModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        isbn: _isbnController.text.trim(),
        category: _selectedCategory,
        description: _descriptionController.text.trim(),
        status: 'available',
        publishedYear: int.parse(_publishedYearController.text),
        totalCopies: int.parse(_totalCopiesController.text),
        availableCopies: int.parse(_totalCopiesController.text),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      await bookProvider.addBook(book);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thêm sách thành công!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Có lỗi xảy ra. Vui lòng thử lại.')),
        );
      }
    } finally {
      if (mounted) {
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
    super.dispose();
  }
}



