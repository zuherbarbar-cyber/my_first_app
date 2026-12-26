//لوحة التحكم الخاص بصاحب المكتبة او الادمن
import 'package:flutter/material.dart';
import 'package:my_first_app/Requests/requests.dart';
import 'package:my_first_app/core/theme/app_colors.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';
import 'package:my_first_app/features/books/presentation/screen/book_details_screen.dart';
import 'package:my_first_app/features/books/presentation/widgets/add_book_form_card.dart';
import 'package:my_first_app/features/books/presentation/widgets/books_by_category_view.dart';
import 'package:my_first_app/features/borrow/presentation/widgets/borrow_models.dart';
import 'package:my_first_app/features/wallet/presentation/screens/admin_receipts_page.dart';

class AdminDashboardScreen extends StatefulWidget {
  /// [API HOOK] Called when admin logs out
  final VoidCallback? onLogout;

  const AdminDashboardScreen({super.key, this.onLogout});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0; // 0: Books, 1: Add book, 2: Orders management
  bool _isSavingBook = false;

  // [API HOOK] Categories and books loaded from backend
  final List<String> _categories = [
    'Software Engineering',
    'Computer Networks',
    'Literature & Novels',
    'Science & Math',
    'History & Philosophy',
  ];

  final List<BookPreviewItem> _books = [
    const BookPreviewItem(
      id: '1',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      availableCount: 4,
      category: 'Software Engineering',
      price: 25000,
      description: 'A practical guide to writing clean, maintainable code.',
    ),
    const BookPreviewItem(
      id: '2',
      title: 'Computer Networks',
      author: 'Andrew S. Tanenbaum',
      availableCount: 2,
      category: 'Computer Networks',
      price: 30000,
      description: 'Comprehensive reference on computer networking protocols.',
    ),
  ];

  /// Syncs displayed book quantities with live stock in requestsStore
  List<BookPreviewItem> _liveBooks() => _books
      .map(
        (b) => BookPreviewItem(
      id: b.id,
      title: b.title,
      author: b.author,
      availableCount: requestsStore.stockOf(b),
      category: b.category,
      price: b.price,
      description: b.description,
    ),
  )
      .toList();

  Future<void> _handleAddBook(NewBookDraft draft) async {
    setState(() => _isSavingBook = true);

    // [API HOOK] POST /api/books
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    setState(() {
      _isSavingBook = false;
      _books.insert(
        0,
        BookPreviewItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: draft.title,
          author: draft.author,
          availableCount: draft.availableCount,
          category: draft.category,
          price: draft.price,
          description: draft.description,
        ),
      );
      _selectedIndex = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Book "${draft.title}" added successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library Admin Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            label: const Text(
              'Logout',
              style: TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            extended: isWide,
            backgroundColor: AppColors.surface,
            selectedIconTheme: const IconThemeData(color: AppColors.primary),
            selectedLabelTextStyle: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: Text('Books & Search'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.add_box_outlined),
                selectedIcon: Icon(Icons.add_box_rounded),
                label: Text('Add Book'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: Text('Orders'),
              ),
              NavigationRailDestination(
                  icon: Icon(Icons.receipt_outlined),
                  selectedIcon: Icon(Icons.receipt_rounded),
                  label: Text('Receipts')
              ),
            ],
          ),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(isWide ? 24 : 12),
              child: _buildSelectedSection(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedSection() {
    switch (_selectedIndex) {
      case 0:
        return ListenableBuilder(
          listenable: requestsStore,
          builder: (context, _) {
            return BooksByCategoryView(
              categories: _categories,
              books: _liveBooks(),
              onBookTap: (book) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookDetailsScreen(book: book),
                  ),
                );
              },
            );
          },
        );
      case 1:
        return Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: AddBookFormCard(
                categories: _categories,
                isLoading: _isSavingBook,
                onBookSubmitted: _handleAddBook,
              ),
            ),
          ),
        );
      case 2:
        return  Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 800),
            child: OwnerOrdersPage(),
          ),
        );
      case 3:
        default:
          return  Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 800),
              child: AdminReceiptsPage(),
            ),
          );
    }
  }
}
