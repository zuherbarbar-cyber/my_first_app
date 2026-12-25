import 'package:flutter/material.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';

// =====================================================================
//  Shared data for requirements 3, 4, 5 (in-memory store; replace with API)
// =====================================================================

/// Order status: Preparing - Sent - Received
enum RequestStatus { preparing, sent, received }

extension RequestStatusX on RequestStatus {
  String get label {
    switch (this) {
      case RequestStatus.preparing:
        return 'Preparing';
      case RequestStatus.sent:
        return 'Sent';
      case RequestStatus.received:
        return 'Received';
    }
  }

  Color get color {
    switch (this) {
      case RequestStatus.preparing:
        return const Color(0xFFD97706); // Warm amber
      case RequestStatus.sent:
        return const Color(0xFF1D4ED8); // Clean blue
      case RequestStatus.received:
        return const Color(0xFF1B7F4C); // Unified success green
    }
  }

  IconData get icon {
    switch (this) {
      case RequestStatus.preparing:
        return Icons.hourglass_top_rounded;
      case RequestStatus.sent:
        return Icons.local_shipping_outlined;
      case RequestStatus.received:
        return Icons.check_circle_outline_rounded;
    }
  }
}

/// Payment status: Unpaid - Paid
enum PaymentState { unpaid, paid }

extension PaymentStateX on PaymentState {
  String get label => this == PaymentState.paid ? 'Paid' : 'Unpaid';

  Color get color => this == PaymentState.paid
      ? const Color(0xFF1B7F4C)
      : const Color(0xFFB42318);

  IconData get icon => this == PaymentState.paid
      ? Icons.payments_outlined
      : Icons.money_off_csred_outlined;
}

class RequestItem {
  final BookPreviewItem book;
  final DateTime returnDate;

  const RequestItem(this.book, this.returnDate);
}

class BorrowRequest {
  final int id;
  final String borrowerName;
  final DateTime createdAt;
  final List<RequestItem> items;
  RequestStatus status = RequestStatus.preparing;
  PaymentState payment = PaymentState.unpaid;

  /// True after the quantities of this order were deducted from library stock
  bool deducted = false;

  BorrowRequest(
      this.id,
      this.createdAt,
      this.items, {
        this.borrowerName = 'Library Member',
      });

  /// Calculates the total required amount for all books in this order
  double get totalPrice => items.fold<double>(
    0,
        (sum, item) => sum + (item.book.price ?? 0).toDouble(),
  );
}

class RequestsStore extends ChangeNotifier {
  final List<BorrowRequest> orders = [];
  final Map<String, int> _stock = {};
  int _nextId = 1;

  /// Available copies of a book (starts from book.availableCount)
  int stockOf(BookPreviewItem book) =>
      _stock.putIfAbsent(book.id, () => book.availableCount);

  /// [API HOOK] Requirement 3: POST /api/orders
  void createRequest(
      List<RequestItem> items, {
        String borrowerName = 'Library Member',
      }) {
    orders.insert(
      0,
      BorrowRequest(
        _nextId++,
        DateTime.now(),
        items,
        borrowerName: borrowerName,
      ),
    );
    notifyListeners();
  }

  /// [API HOOK] Requirement 5: PATCH /api/orders/{id}/status
  /// Returns an error message if stock is insufficient, or null on success.
  String? changeStatus(BorrowRequest order, RequestStatus newStatus) {
    if (newStatus == order.status) return null;

    final shouldDeduct = newStatus != RequestStatus.preparing;

    if (shouldDeduct && !order.deducted) {
      for (final item in order.items) {
        if (stockOf(item.book) < 1) {
          return '"${item.book.title}" is currently out of stock';
        }
      }
      for (final item in order.items) {
        _stock[item.book.id] = stockOf(item.book) - 1;
      }
      order.deducted = true;
    } else if (!shouldDeduct && order.deducted) {
      for (final item in order.items) {
        _stock[item.book.id] = stockOf(item.book) + 1;
      }
      order.deducted = false;
    }

    order.status = newStatus;
    notifyListeners();
    return null;
  }

  /// [API HOOK] Requirement 5: PATCH /api/orders/{id}/payment
  void changePayment(BorrowRequest order, PaymentState paymentState) {
    order.payment = paymentState;
    notifyListeners();
  }
}

final requestsStore = RequestsStore();

String fmtDate(DateTime d) {
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}/$month/$day';
}

//لتنسيق الارقام بالفواصل
String fmtPrice(double amount) {
  final rounded = amount.round().toString();
  final formatted = rounded.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
  );
  return '$formatted SYP';
}