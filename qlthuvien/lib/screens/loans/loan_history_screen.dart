import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/loan_provider.dart';
import '../../models/loan_model.dart';
import '../../widgets/loan_card.dart';

class LoanHistoryScreen extends StatefulWidget {
  const LoanHistoryScreen({super.key});

  @override
  State<LoanHistoryScreen> createState() => _LoanHistoryScreenState();
}

class _LoanHistoryScreenState extends State<LoanHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final loanProvider = Provider.of<LoanProvider>(context);
    final userId = authProvider.user!.id;
    final userLoans = loanProvider.getUserLoans(userId);

    final activeLoans = userLoans.where((loan) => loan.isActive).toList();
    final returnedLoans = userLoans.where((loan) => loan.isReturned).toList();
    final overdueLoans = userLoans.where((loan) => loan.isOverdue).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử mượn sách'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Đang mượn (${activeLoans.length})'),
            Tab(text: 'Đã trả (${returnedLoans.length})'),
            Tab(text: 'Quá hạn (${overdueLoans.length})'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLoansList(activeLoans, showReturnButton: true),
          _buildLoansList(returnedLoans),
          _buildLoansList(overdueLoans, isOverdue: true),
        ],
      ),
    );
  }

  Widget _buildLoansList(
    List<LoanModel> loans, {
    bool showReturnButton = false,
    bool isOverdue = false,
  }) {
    if (loans.isEmpty) {
      return const Center(child: Text('Không có sách nào'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: loans.length,
      itemBuilder: (context, index) {
        final loan = loans[index];
        return LoanCard(
          loan: loan,
          showReturnButton: showReturnButton,
          isOverdue: isOverdue,
          onReturnPressed: showReturnButton ? () => _returnBook(loan) : null,
        );
      },
    );
  }

  Future<void> _returnBook(LoanModel loan) async {
    final loanProvider = Provider.of<LoanProvider>(context, listen: false);

    try {
      await loanProvider.returnBook(loan.id, loan.bookId);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Trả sách thành công!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Có lỗi xảy ra. Vui lòng thử lại.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
