import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:my_first_app/Requests/orders.dart';
import 'package:my_first_app/core/theme/app_colors.dart';
import 'package:my_first_app/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:my_first_app/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:my_first_app/features/auth/presentation/widgets/login_screen.dart';
import 'package:my_first_app/features/auth/presentation/widgets/register_form_card.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';
import 'package:my_first_app/features/books/presentation/screen/book_details_screen.dart';
import 'package:my_first_app/features/books/presentation/widgets/books_by_category_view.dart';
import 'package:my_first_app/features/borrow/presentation/widgets/borrow_models.dart';

void main() {
  runApp(const LibraryMobileApp());
}

class LibraryMobileApp extends StatelessWidget {
  const LibraryMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const AuthScreen(),
    );
  }
}

/// 1. Auth Screen (Login + Register + OTP Verification)
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // Admin demo phone number ([API HOOK] role will come from backend response)
  static const String _adminPhone = '0999999999';

  bool _isLoginMode = true;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _handleLogin(String phone, String password) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // [API HOOK] POST /api/login — save token & read user role
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    if (password == '123456') {
      final isAdmin = phone.trim() == _adminPhone;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (ctx) => isAdmin
              ? AdminDashboardScreen(
            onLogout: () => Navigator.pushReplacement(
              ctx,
              MaterialPageRoute(builder: (_) => const AuthScreen()),
            ),
          )
              : HomeScreen(borrowerName: phone.trim()),
        ),
      );
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Invalid credentials (for testing use 123456)';
      });
    }
  }

  Future<void> _handleRegister(RegisterDraft draft) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // [API HOOK] POST /api/register — sends draft & triggers OTP
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('For testing: OTP code is 123456')),
    );

    _openOtpScreen(
      destination: draft.email,
      borrowerName: draft.name,
    );
  }

  void _openOtpScreen({
    required String destination,
    required String borrowerName,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(
          destination: destination,
          onVerifyOtp: (otp) async {
            // [API HOOK] POST /api/verify-otp
            await Future.delayed(const Duration(milliseconds: 800));
            if (otp == '123456') return null;
            return 'Incorrect OTP code (for testing enter 123456)';
          },
          onResendOtp: () async {
            // [API HOOK] POST /api/resend-otp
            await Future.delayed(const Duration(milliseconds: 600));
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('OTP code resent: 123456')),
            );
          },
          onVerificationSuccess: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => HomeScreen(borrowerName: borrowerName),
              ),
                  (_) => false,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLoginMode ? 'Login' : 'Create New Account'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: _isLoginMode
                ? LoginFormCard(
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              onLoginSubmitted: _handleLogin,
              onGoToRegister: () {
                setState(() {
                  _isLoginMode = false;
                  _errorMessage = null;
                });
              },
            )
                : RegisterFormCard(
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              onRegisterSubmitted: _handleRegister,
              onBackToLogin: () {
                setState(() {
                  _isLoginMode = true;
                  _errorMessage = null;
                });
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// 2. User Home Screen (Books, Borrow, My Orders, Logout)
class HomeScreen extends StatefulWidget {
  final String borrowerName;

  const HomeScreen({super.key, this.borrowerName = 'Library Member'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; // 0: Books, 1: Borrow, 2: My Orders

  // [API HOOK] Replace with categories and books fetched from backend
  static const List<String> _sampleCategories = [
    'Software Engineering',
    'Computer Networks',
    'Literature & Novels',
  ];

  static const List<BookPreviewItem> _sampleBooks = [
    BookPreviewItem(
      id: '1',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      availableCount: 4,
      category: 'Software Engineering',
      price: 25000,
      description: 'A practical guide to writing clean, maintainable code.',
    ),
    BookPreviewItem(
      id: '2',
      title: 'Computer Networks',
      author: 'Andrew S. Tanenbaum',
      availableCount: 2,
      category: 'Computer Networks',
      price: 30000,
      description: 'Comprehensive reference on computer networking protocols.',
    ),
    BookPreviewItem(
      id: '3',
      title: 'The Alchemist',
      author: 'Paulo Coelho',
      availableCount: 5,
      category: 'Literature & Novels',
      price: 15000,
      description: 'A philosophical novel about following your dreams.',
    ),
  ];

  void _handleLogout() {
    // [API HOOK] POST /api/logout & clear saved token
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  /// Syncs displayed book quantities with live stock in requestsStore
  List<BookPreviewItem> _liveBooks() => _sampleBooks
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: requestsStore,
      builder: (context, _) => _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final books = _liveBooks();
    final List<Widget> pages = [
      Padding(
        padding: const EdgeInsets.all(16),
        child: BooksByCategoryView(
          categories: _sampleCategories,
          books: books,
          onBookTap: (book) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BookDetailsScreen(
                  book: book,
                  onBorrowPressed: () {
                    Navigator.pop(context);
                    setState(() => _currentIndex = 1);
                  },
                ),
              ),
            );
          },
        ),
      ),
      NewBorrowRequestPage(
        books: books,
        borrowerName: widget.borrowerName,
        onSent: () => setState(() => _currentIndex = 2),
      ),
      const MyOrdersPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          const ['Browse Books', 'Borrow Books', 'My Orders'][_currentIndex],
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.primary,
        onTap: (index) => setState(() => _currentIndex = index),
        items:  [
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Books',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_add_outlined),
            label: 'Borrow',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'My Orders',
          ),
        ],
      ),
    );
  }
}