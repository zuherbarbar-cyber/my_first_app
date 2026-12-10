import 'package:flutter/material.dart';
import 'package:my_first_app/core/theme/app_colors.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';
import 'package:my_first_app/features/books/presentation/screen/book_details_screen.dart';
import 'package:my_first_app/features/books/presentation/widgets/add_book_form_card.dart';
import 'package:my_first_app/features/books/presentation/widgets/books_by_category_view.dart';


class AdminDashboardScreen extends StatefulWidget {
  /// [API HOOK] يُستدعى عند ضغط الأدمن على تسجيل الخروج
  final VoidCallback? onLogout;

  const AdminDashboardScreen({super.key, this.onLogout});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;//رقم القسم المفتوح(0 للكتب و 1 لاضافة كتاب و2 ادارة التطبيقات)
  bool _isSavingBook = false;//حالة التحميل اذا اضفنا كتاب جديد

  // [API HOOK] التصنيفات والكتب القادمة من السيرفر لاحقاً
  final List<String> _categories = [
    'برمجة وهندسة برمجيات',
    'شبكات وحواسيب',
    'أدب ورواية',
    'علوم ورياضيات',
    'تاريخ وفلسفة',
  ];

  final List<BookPreviewItem> _books = [
    const BookPreviewItem(
      id: '1',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      availableCount: 4,
      category: 'برمجة وهندسة برمجيات',
      price: 25000,
      description: 'دليل عملي لكتابة كود برمجي نظيف وسهل الصيانة.',
    ),
    const BookPreviewItem(
      id: '2',
      title: 'Computer Networks',
      author: 'Andrew S. Tanenbaum',
      availableCount: 2,
      category: 'شبكات وحواسيب',
      price: 30000,
      description: 'مرجع شامل في أساسيات وبروتوكولات شبكات الحاسوب.',
    ),
  ];

  Future<void> _handleAddBook(NewBookDraft draft) async {
    setState(() => _isSavingBook = true);

    // [API HOOK] هنا يرسل زميلك طلب POST لإضافة الكتاب إلى السيرفر
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    setState(() {
      _isSavingBook = false;
      // نضيف الكتاب للقائمة محلياً للتجربة الفورية
      _books.insert(//من اجل اضافة الكتاب مباشرة في البداية
        0,
        BookPreviewItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),//لتةليد رقم للكتاب مباشرة
          title: draft.title,
          author: draft.author,
          availableCount: draft.availableCount,
          category: draft.category,
          price: draft.price,
          description: draft.description,
        ),
      );
      _selectedIndex = 0; // نعود لقائمة الكتب لنرى الكتاب المضاف فوراً
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تمت إضافة كتاب "${draft.title}" بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة تحكم صاحب المكتبة'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          actions: [
            TextButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
              label: const Text(
                'تسجيل الخروج',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: Row(
          children: [
            // القائمة الجانبية الخاصة بالويب
            NavigationRail(
              selectedIndex: _selectedIndex,
              extended: MediaQuery.of(context).size.width >= 900,//من اجل ان تتجاوب مع المساحة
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
                  label: Text('الكتب والبحث'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.add_box_outlined),
                  selectedIcon: Icon(Icons.add_box_rounded),
                  label: Text('إضافة كتاب'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long_rounded),
                  label: Text('إدارة الطلبيات'),
                ),
              ],
            ),
            const VerticalDivider(width: 1, color: AppColors.border),//خط عامودي رفيع
            // منطقة عرض المحتوى الرئيسي
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _buildSelectedSection(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedSection() {
    switch (_selectedIndex) {
      case 0:
        return BooksByCategoryView(
          categories: _categories,
          books: _books,
          onBookTap: (book) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BookDetailsScreen(book: book),
              ),
            );
          },
        );
      case 1:
        return Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(//يعطي عرض محدد من  اجل ان لا تاخذ الشاشة كاملة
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
      default:
        return const Center(
          child: Text(
            'قسم إدارة الطلبيات وحالة الدفع — سنبنيه في الخطوة القادمة',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        );
    }
  }
}