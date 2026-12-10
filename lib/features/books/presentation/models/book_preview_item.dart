import 'package:flutter/material.dart';
import '../../../../features/books/presentation/models/book_preview_item.dart';

/// نموذج بيانات مؤقت للعرض فقط ريثما يربط زميلك مع الـ API
class BookPreviewItem {
  final String id;
  final String title;
  final String author;
  final int availableCount;
  final String category;
  final double price;
  final String description;

  const BookPreviewItem({
    required this.id,
    required this.title,
    required this.author,
    required this.availableCount,
    this.category = 'public',
    this.price = 0.0,
    this.description='no description for this book now'
  });
}

/// واجهة زر استعارة الكتب مع قائمة منسدلة لاختيار الكتاب