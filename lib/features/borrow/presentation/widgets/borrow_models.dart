import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';

// =====================================================================
//  Shared data for orders & Sham Cash receipts (replace with API calls)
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
        return const Color(0xFFD97706);
      case RequestStatus.sent:
        return const Color(0xFF1D4ED8);
      case RequestStatus.received:
        return const Color(0xFF1B7F4C);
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

/// Payment status: Unpaid - Pending Approval - Paid - Rejected
enum PaymentState { unpaid, pendingApproval, paid, rejected }

extension PaymentStateX on PaymentState {
  String get label {
    switch (this) {
      case PaymentState.unpaid:
        return 'Unpaid';
      case PaymentState.pendingApproval:
        return 'Pending Approval';
      case PaymentState.paid:
        return 'Paid';
      case PaymentState.rejected:
        return 'Rejected';
    }
  }

  Color get color {
    switch (this) {
      case PaymentState.unpaid:
        return const Color(0xFFB42318);
      case PaymentState.pendingApproval:
        return const Color(0xFFD97706);
      case PaymentState.paid:
        return const Color(0xFF1B7F4C);
      case PaymentState.rejected:
        return const Color(0xFFB42318);
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentState.unpaid:
        return Icons.money_off_csred_outlined;
      case PaymentState.pendingApproval:
        return Icons.hourglass_bottom_rounded;
      case PaymentState.paid:
        return Icons.check_circle_outline_rounded;
      case PaymentState.rejected:
        return Icons.cancel_outlined;
    }
  }
}

/// Dynamic Sham Cash payment details fetched from the backend
class ShamCashPaymentInfo {
  final double amount;
  final String accountNumber;
  final String qrImageUrl;
  final String? accountName;

  const ShamCashPaymentInfo({
    required this.amount,
    required this.accountNumber,
    required this.qrImageUrl,
    this.accountName,
  });

  /// [API HOOK] Adjust JSON keys to match backend response
  factory ShamCashPaymentInfo.fromJson(Map<String, dynamic> json) {
    return ShamCashPaymentInfo(
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      accountNumber: (json['account_number'] ?? '').toString(),
      qrImageUrl: (json['qr_image_url'] ?? '').toString(),
      accountName: json['account_name']?.toString(),
    );
  }
}

/// Transfer receipt submitted by a borrower for admin verification
class PaymentReceipt {
  final int id;
  final int orderId;
  final String borrowerName;
  final double amount;
  final DateTime submittedAt;
  final Uint8List? localImageBytes;
  final String? receiptImageUrl;
  final String? fileName;
  PaymentState status;

  PaymentReceipt({
    required this.id,
    required this.orderId,
    required this.borrowerName,
    required this.amount,
    required this.submittedAt,
    this.localImageBytes,
    this.receiptImageUrl,
    this.fileName,
    this.status = PaymentState.pendingApproval,
  });

  /// [API HOOK] Adjust JSON keys to match backend admin receipts list
  factory PaymentReceipt.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'pending').toString().toLowerCase();
    final parsedStatus = switch (rawStatus) {
      'paid' || 'approved' => PaymentState.paid,
      'rejected' => PaymentState.rejected,
      _ => PaymentState.pendingApproval,
    };

    return PaymentReceipt(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      borrowerName: (json['borrower_name'] ?? 'Library Member').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      submittedAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
      receiptImageUrl: json['receipt_image_url']?.toString(),
      status: parsedStatus,
    );
  }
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

  /// Calculates total amount due for all books in this order
  double get totalPrice => items.fold<double>(
    0,
        (sum, item) => sum + (item.book.price ?? 0).toDouble(),
  );
}

class RequestsStore extends ChangeNotifier {
  final List<BorrowRequest> orders = [];
  final List<PaymentReceipt> receipts = [];
  final Map<String, int> _stock = {};
  int _nextId = 1;
  int _nextReceiptId = 1;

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

  /// [API HOOK] Borrower uploads Sham Cash receipt: POST /api/payments/receipt
  void submitReceipt({
    required BorrowRequest order,
    required Uint8List imageBytes,
    String? fileName,
  }) {
    receipts.insert(
      0,
      PaymentReceipt(
        id: _nextReceiptId++,
        orderId: order.id,
        borrowerName: order.borrowerName,
        amount: order.totalPrice,
        submittedAt: DateTime.now(),
        localImageBytes: imageBytes,
        fileName: fileName,
        status: PaymentState.pendingApproval,
      ),
    );
    order.payment = PaymentState.pendingApproval;
    notifyListeners();
  }

  /// [API HOOK] Admin approves receipt: POST /api/admin/receipts/{id}/approve
  void approveReceipt(PaymentReceipt receipt) {
    receipt.status = PaymentState.paid;
    for (final order in orders) {
      if (order.id == receipt.orderId) {
        order.payment = PaymentState.paid;
      }
    }
    notifyListeners();
  }

  /// [API HOOK] Admin rejects receipt: POST /api/admin/receipts/{id}/reject
  void rejectReceipt(PaymentReceipt receipt) {
    receipt.status = PaymentState.rejected;
    for (final order in orders) {
      if (order.id == receipt.orderId) {
        order.payment = PaymentState.rejected;
      }
    }
    notifyListeners();
  }
}

final requestsStore = RequestsStore();

String fmtDate(DateTime d) {
  final month = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}/$month/$day';
}

String fmtPrice(double amount) {
  final rounded = amount.round().toString();
  final formatted = rounded.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
  );
  return '$formatted SYP';
}