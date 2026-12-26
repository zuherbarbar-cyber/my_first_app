//3 New Borrow Request page
//4 My orders page
import 'package:flutter/material.dart';
import 'package:my_first_app/core/theme/app_colors.dart';
import 'package:my_first_app/features/books/presentation/models/book_preview_item.dart';
import 'package:my_first_app/features/borrow/presentation/widgets/borrow_models.dart';
import 'package:my_first_app/features/wallet/presentation/screens/payment_screen.dart';
import 'package:my_first_app/features/wallet/presentation/screens/payment_screen.dart';

/// Requirement 3: Create a borrow request with return dates per book
class NewBorrowRequestPage extends StatefulWidget {
  final List<BookPreviewItem> books;
  final VoidCallback onSent;
  final String borrowerName;

  const NewBorrowRequestPage({
    super.key,
    required this.books,
    required this.onSent,
    this.borrowerName = 'Library Member',
  });

  @override
  State<NewBorrowRequestPage> createState() => _NewBorrowRequestPageState();
}

class _NewBorrowRequestPageState extends State<NewBorrowRequestPage> {
  final Map<String, DateTime?> _picks = {};

  Future<void> _pickDate(BookPreviewItem book) async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final date = await showDatePicker(
      context: context,
      initialDate: _picks[book.id] ?? now.add(const Duration(days: 7)),
      firstDate: tomorrow,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _picks[book.id] = date);
  }

  void _send() {
    if (_picks.isEmpty) {
      _msg('Please select at least one book');
      return;
    }
    if (_picks.values.any((d) => d == null)) {
      _msg('Please choose a return date for each selected book');
      return;
    }
    final items = widget.books
        .where((b) => _picks.containsKey(b.id))
        .map((b) => RequestItem(b, _picks[b.id]!))
        .toList();

    requestsStore.createRequest(items, borrowerName: widget.borrowerName);
    setState(() => _picks.clear());
    _msg('Borrowing request sent successfully');
    widget.onSent();
  }

  void _msg(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: requestsStore,
      builder: (context, _) {
        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: widget.books.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final book = widget.books[index];
                  final stock = requestsStore.stockOf(book);
                  final selected = _picks.containsKey(book.id);

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        CheckboxListTile(
                          activeColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          title: Text(
                            book.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            '${book.author} • Available: $stock',
                            style: TextStyle(
                              fontSize: 13,
                              color: stock < 1
                                  ? const Color(0xFFB42318)
                                  : AppColors.textSecondary,
                            ),
                          ),
                          value: selected,
                          onChanged: stock < 1
                              ? null
                              : (v) => setState(() {
                            if (v == true) {
                              _picks[book.id] = null;
                            } else {
                              _picks.remove(book.id);
                            }
                          }),
                        ),
                        if (selected)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(
                                    color: AppColors.primary,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.event_outlined, size: 18),
                                label: Text(
                                  _picks[book.id] == null
                                      ? 'Choose return date'
                                      : 'Return: ${fmtDate(_picks[book.id]!)}',
                                ),
                                onPressed: () => _pickDate(book),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    'Send Request (${_picks.length})',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: _send,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Requirement 4: Borrower tracks order status and payment state
class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: requestsStore,
      builder: (context, _) {
        if (requestsStore.orders.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 12),
                Text(
                  'No orders yet',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: requestsStore.orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) =>
              _MyOrderCard(order: requestsStore.orders[i]),
        );
      },
    );
  }
}

class _MyOrderCard extends StatelessWidget {
  final BorrowRequest order;

  const _MyOrderCard({required this.order});

  Future<void> _openPayment(BuildContext context) async {
    final bool? submitted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          orderId: order.id,
          onLoadPaymentInfo: (orderId) async {
            // [API HOOK] GET /api/orders/$orderId/payment-info
            // Replace mock below with ShamCashPaymentInfo.fromJson(response.data)
            await Future.delayed(const Duration(milliseconds: 500));
            return ShamCashPaymentInfo(
              amount: order.totalPrice,
              accountNumber: 'SHAM-963991234567',
              qrImageUrl: '', // Backend will supply the real QR image URL
              accountName: 'University Library - Sham Cash',
            );
          },
          onSubmitReceipt: ({
            required imageBytes,
            required fileName,
          }) async {
            // [API HOOK] POST /api/orders/${order.id}/receipt (Multipart upload)
            await Future.delayed(const Duration(milliseconds: 800));
            requestsStore.submitReceipt(
              order: order,
              imageBytes: imageBytes,
              fileName: fileName,
            );
            return null;
          },
        ),
      ),
    );

    if (submitted == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Receipt submitted for Order #${order.id} — waiting for owner approval',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPay = order.payment == PaymentState.unpaid ||
        order.payment == PaymentState.rejected;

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
          Row(
            children: [
              Text(
                'Order #${order.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                fmtDate(order.createdAt),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          ...order.items.map(
                (it) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.menu_book_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      it.book.title,
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                  ),
                  Text(
                    'Return: ${fmtDate(it.returnDate)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 20, color: AppColors.border),
          Row(
            children: [
              const Text(
                'Total:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                fmtPrice(order.totalPrice),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B7F4C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _StatusBadge(
                icon: order.status.icon,
                label: 'Status: ${order.status.label}',
                color: order.status.color,
              ),
              _StatusBadge(
                icon: order.payment.icon,
                label: 'Payment: ${order.payment.label}',
                color: order.payment.color,
              ),
            ],
          ),
          if (order.payment == PaymentState.pendingApproval) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFD97706).withValues(alpha: 0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.hourglass_bottom_rounded,
                    size: 18,
                    color: Color(0xFFD97706),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Waiting for library owner approval',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFD97706),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (canPay) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openPayment(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B7F4C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18,
                ),
                label: Text(
                  order.payment == PaymentState.rejected
                      ? 'Resubmit Sham Cash Receipt'
                      : 'Pay via Sham Cash',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}