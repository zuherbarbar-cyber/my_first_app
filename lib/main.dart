import 'package:flutter/foundation.dart' show klsWeb, kIsWeb;
import 'package:flutter/material.dart';
import 'package:my_first_app/core/theme/app_colors.dart';
import 'package:my_first_app/features/auth/presentation/widgets/login_screen.dart';
import 'package:my_first_app/features/auth/presentation/widgets/register_form_card.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';
import 'package:my_first_app/features/books/presentation/widgets/books_by_category_view.dart';
import 'package:my_first_app/features/borrow/presentation/widgets/borrow_book_selector.dart';
import 'package:my_first_app/features/books/presentation/screen/book_details_screen.dart';
import 'package:my_first_app/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:my_first_app/features/auth/presentation/screens/otp_verification_screen.dart';

void main() {
  runApp(const LibraryMobileApp());
}

class LibraryMobileApp extends StatelessWidget {
  const LibraryMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,//يخفي شريط الاحمر من الزاوية
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: kIsWeb ? const AdminDashboardScreen():const AuthScreen(),
    );
  }
}

//login screen + register screen
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoginMode = true;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _handleLogin(String phone, String password) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // API هون يرسل طلب تسجيل الدخول ويحفظ الـ
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    if (password == '123456') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'بيانات الدخول غير صحيحة (للتجربة استخدم 123456)';
      });
    }
  }

  Future<void> _handleRegister(RegisterDraft draft) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // [API HOOK] هنا يرسل زميلك طلب POST /register ببيانات draft ويولّد الباك إند رمز OTP
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    setState(() => _isLoading = false);

    // رسالة تجريبية مؤقتة لمعرفة الرمز أثناء الاختبار المحلي
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('للتجربة: رمز التحقق (OTP) هو 123456')),
    );

    _openOtpScreen(destination: draft.email);
  }

  /// دالة مشتركة لفتح شاشة الـ OTP (تُستخدم بعد إنشاء الحساب، أو عند أول دخول لحساب غير مفعّل)
  Future<void> _openOtpScreen({required String destination}) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            OtpVerificationScreen(
              destination: destination,
              onVerifyOtp: (otp) async {
                // [API HOOK] هنا يرسل زميلك طلب POST /verify-otp للتأكد من الرمز وحفظ الـ Token
                await Future.delayed(const Duration(milliseconds: 800));
                if (otp == '123456') {
                  return null; // null يعني نجح التحقق
                }
                return 'رمز التحقق غير صحيح (للتجربة أدخل 123456)';
              },
              onResendOtp: () async {
                // [API HOOK] هنا يرسل زميلك طلب إعادة إرسال الرمز
                await Future.delayed(const Duration(milliseconds: 600));
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إعادة إرسال الرمز: 123456')),
                );
              },
              onVerificationSuccess: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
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
        title: Text(_isLoginMode ? 'Login' : 'Create a new account'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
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
    );
  }
}
//home screen for user(books, borrowing and logout)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;//0>>book  1>>borrow

  // API سيتم استبدال هذه القوائم بالبيانات القادمة من السيرفر
  static const List<String> _sampleCategories = [
    'برمجة وهندسة برمجيات',
    'شبكات وحواسيب',
    'أدب ورواية',
  ];

  static const List<BookPreviewItem> _sampleBooks = [
    BookPreviewItem(
      id: '1',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      availableCount: 4,
      category: 'برمجة وهندسة برمجيات',
      price: 25000,
    ),
    BookPreviewItem(
      id: '2',
      title: 'Computer Networks',
      author: 'Andrew S. Tanenbaum',
      availableCount: 2,
      category: 'شبكات وحواسيب',
      price: 30000,
    ),
    BookPreviewItem(
      id: '3',
      title: 'الخبز الحافي',
      author: 'محمد شكري',
      availableCount: 5,
      category: 'أدب ورواية',
      price: 15000,
    ),
  ];

  void _handleLogout() {
    // API هون يرسل طلب تسجيل الخروج
    //ويخذف ال Token
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      Padding(
        padding: const EdgeInsets.all(16),
        child: BooksByCategoryView(
          categories: _sampleCategories,
          books: _sampleBooks,
          onBookTap: (book) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BookDetailsScreen(
                  book: book,
                  onBorrowPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added "${book.title}" to the borrowing order'),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BorrowBookSelector(
            books: _sampleBooks,
            onBorrowSubmitted: () {
              // API هون يُرسل طلب الاستعارة للسيرفر
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('The borrowing request was successfully sent')),
              );
            },
          ),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? 'Browse the book' : 'Borrowing book'),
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
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Books',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_add_outlined),
            label: 'Borrow',
          ),
        ],
      ),
    );
  }
}