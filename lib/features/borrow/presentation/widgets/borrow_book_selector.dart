//واجهة استعارة الكتاب

import 'package:flutter/material.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';
import 'package:my_first_app/core/theme/app_colors.dart';



class BorrowBookSelector extends StatefulWidget {
  final List<BookPreviewItem> books;//API
  final ValueChanged<BookPreviewItem?>? onBookChanged;//API >> to save the selected book
  final VoidCallback? onBorrowSubmitted;//API >> send the confirmation request when you press the borrow button

  const BorrowBookSelector({
    super.key,
    required this.books,
    this.onBookChanged,
    this.onBorrowSubmitted,
  });

  @override
  State<BorrowBookSelector> createState() => _BorrowBookSelectorState();
}

class _BorrowBookSelectorState extends State<BorrowBookSelector> {
  BookPreviewItem? _selectedBook;//for a selected book

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'chose a book',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildBooksDropdown(),//القائمة المنسدلة
          const SizedBox(height: 16),
          _buildBorrowButton(),//زر الاستعارة
        ],
      ),
    );
  }

  Widget _buildBooksDropdown() {
    return DropdownButtonFormField<BookPreviewItem>(
      value: _selectedBook,
      isExpanded: true,
      hint: const Text('Books Available'),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      items: widget.books.map((book) {
        return DropdownMenuItem<BookPreviewItem>(
          value: book,
          child: Row(
            children: [
              Expanded(child:
              Text(
                '${book.title} — ${book.author} (${book.availableCount})',
                overflow: TextOverflow.ellipsis,
              ),
                      ),
            ],
          )
        );
      }).toList(),
      onChanged: (book) {
        setState(() => _selectedBook = book);
        widget.onBookChanged?.call(book);
      },
    );
  }

  Widget _buildBorrowButton() {
    final bool isEnabled = _selectedBook != null;

    return ElevatedButton.icon(
      onPressed: isEnabled ? widget.onBorrowSubmitted : null,
      icon: const Icon(Icons.menu_book_rounded),
      label: const Text('Request to borrow a book'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.border,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}