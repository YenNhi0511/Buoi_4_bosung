import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/loan_model.dart';
import '../providers/book_provider.dart';
import '../models/book_model.dart';

class LoanCard extends StatelessWidget {
  final LoanModel loan;
  final bool showReturnButton;
  final bool isOverdue;
  final VoidCallback? onReturnPressed;

  const LoanCard({
    super.key,
    required this.loan,
    this.showReturnButton = false,
    this.isOverdue = false,
    this.onReturnPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);
    final book = bookProvider.getBookById(loan.bookId);

    if (book == null) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tác giả: ${book.author}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (isOverdue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red),
                    ),
                    child: const Text(
                      'QUÁ HẠN',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildDateInfo(
                    'Ngày mượn',
                    loan.loanDate,
                    Icons.calendar_today,
                  ),
                ),
                Expanded(
                  child: _buildDateInfo(
                    'Hạn trả',
                    loan.dueDate,
                    Icons.schedule,
                    color: isOverdue ? Colors.red : null,
                  ),
                ),
              ],
            ),

            if (loan.isReturned && loan.returnDate != null) ...[
              const SizedBox(height: 8),
              _buildDateInfo(
                'Ngày trả',
                loan.returnDate!,
                Icons.check_circle,
                color: Colors.green,
              ),
            ],

            if (isOverdue) ...[
              const SizedBox(height: 8),
              Text(
                'Phạt: ${loan.daysOverdue * 2000} VND',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],

            if (showReturnButton) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onReturnPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Trả sách'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateInfo(String label, DateTime date, IconData icon, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color ?? Colors.grey[600]),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                '${date.day}/${date.month}/${date.year}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}



