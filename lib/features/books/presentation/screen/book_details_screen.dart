import 'package:flutter/material.dart';
import 'package:my_first_app/core/theme/app_colors.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';

/// شاشة عرض تفاصيل الكتاب المختار (UI فقط - جاهزة لربط الـ API)
class BookDetailsScreen extends StatelessWidget {
  /// [API HOOK] كائن الكتاب القادم من القائمة أو من طلب GET /books/{id}
  final BookPreviewItem book;

  /// [API HOOK] يُستدعى عند الضغط على زر الاستعارة (لربطه بطلبية الاستعارة لاحقاً)
  final VoidCallback? onBorrowPressed;

  const BookDetailsScreen({
    super.key,
    required this.book,
    this.onBorrowPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAvailable = book.availableCount > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الكتاب'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderCard(isAvailable),
            const SizedBox(height: 14),
            _buildInfoRow(),
            const SizedBox(height: 14),
            _buildDescriptionCard(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context, isAvailable),
    );
  }

  /// البطاقة العلوية: أيقونة الكتاب، العنوان، المؤلف، والتصنيف
  Widget _buildHeaderCard(bool isAvailable) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: AppColors.primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            book.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'المؤلف: ${book.author}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _buildTag(book.category, AppColors.primary),
              _buildTag(
                isAvailable ? 'متوفر للاستعارة' : 'غير متوفر حالياً',
                isAvailable ? const Color(0xFF1B7F4C) : const Color(0xFFB42318),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// شارة صغيرة لعرض التصنيف أو حالة التوفر
  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// صف السعر والكمية المتوفرة
  Widget _buildInfoRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatBox(
            icon: Icons.payments_outlined,
            label: 'السعر',
            value: '${book.price.toStringAsFixed(0)} ل.س',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatBox(
            icon: Icons.inventory_2_outlined,
            label: 'الكمية المتوفرة',
            value: '${book.availableCount} نسخة',
          ),
        ),
      ],
    );
  }

  Widget _buildStatBox({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  /// بطاقة وصف الكتاب
  Widget _buildDescriptionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'وصف الكتاب',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            book.description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// الشريط السفلي الثابت لزر الاستعارة
  Widget _buildBottomBar(BuildContext context, bool isAvailable) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: isAvailable ? onBorrowPressed : null,
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(
            isAvailable ? 'إضافة إلى طلبية الاستعارة' : 'الكتاب غير متوفر حالياً',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.border,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}