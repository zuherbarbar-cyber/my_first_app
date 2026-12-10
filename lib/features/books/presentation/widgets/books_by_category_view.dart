import 'package:flutter/material.dart';
import 'package:my_first_app/core/theme/app_colors.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';

/// واجهة عرض والبحث عن الكتب المتوفرة حسب اسم الكتاب أو التصنيف (UI + API Hooks)
class BooksByCategoryView extends StatefulWidget {

  final List<String> categories;//API >> list of categories

  final List<BookPreviewItem> books;//API >> list of avilable books

  final ValueChanged<String>? onCategorySelected;//API call when you change the selected category

  final ValueChanged<String>? onSearchChanged;//API call when you write in the search

  final ValueChanged<BookPreviewItem>? onBookTap;//API call when you press on a book to show the details

  final bool isLoading;

  const BooksByCategoryView({
    super.key,
    required this.categories,
    required this.books,
    this.onCategorySelected,
    this.onSearchChanged,
    this.onBookTap,
    this.isLoading = false,
  });

  @override
  State<BooksByCategoryView> createState() => _BooksByCategoryViewState();
}

class _BooksByCategoryViewState extends State<BooksByCategoryView> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'الكل';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BookPreviewItem> get _filteredBooks {
    final query = _searchQuery.trim().toLowerCase();

    return widget.books.where((book) {
      final isAvailable = book.availableCount > 0;
      final matchesCategory =
          _selectedCategory == 'الكل' || book.category == _selectedCategory;

      //search for a book by name or category
      final matchesSearch = query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);

      return isAvailable && matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSearchBar(),
        const SizedBox(height: 12),
        _buildCategoriesBar(),
        const SizedBox(height: 12),
        Expanded(child: _buildBooksContent()),
      ],
    );
  }

  //search line
  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() => _searchQuery = value);
        // API >> if the search is from server
        widget.onSearchChanged?.call(value.trim());
      },
      decoration: InputDecoration(
        hintText: 'Search bt book name or classification...',
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
          onPressed: () {
            _searchController.clear();
            setState(() => _searchQuery = '');
            widget.onSearchChanged?.call('');
          },
        )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  //شريط التصنيف الافقي
  Widget _buildCategoriesBar() {
    final allCategories = ['الكل', ...widget.categories];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: allCategories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = allCategories[index];
          final isSelected = category == _selectedCategory;

          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            ),
            onSelected: (_) {
              setState(() => _selectedCategory = category);
              widget.onCategorySelected?.call(category);
            },
          );
        },
      ),
    );
  }

  //book list (loading or nothing or the list)
  Widget _buildBooksContent() {
    if (widget.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final books = _filteredBooks;
    if (books.isEmpty) {
      return const Center(
        child: Text(
          'There are currently no matching books for your search',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
      );
    }

    return ListView.separated(
      itemCount: books.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _buildBookCard(books[index]),
    );
  }

  // a card for a book
  Widget _buildBookCard(BookPreviewItem book) {
    return InkWell(
      onTap: () => widget.onBookTap?.call(book),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.menu_book_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${book.author} • ${book.category}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${book.price.toStringAsFixed(0)} ل.س',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'المتوفر: ${book.availableCount}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}