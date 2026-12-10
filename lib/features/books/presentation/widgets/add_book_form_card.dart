import 'package:flutter/material.dart';
import 'package:my_first_app/core/theme/app_colors.dart';

/// بيانات الكتاب الجديد التي يجمعها نموذج الإضافة لتمريرها إلى طبقة الربط/API
class NewBookDraft {
  final String title;
  final String category;
  final String author;
  final int availableCount;
  final double price;
  final String description;

  const NewBookDraft({
    required this.title,
    required this.category,
    required this.author,
    required this.availableCount,
    required this.price,
    required this.description,
  });
}

/// واجهة إضافة كتاب جديد لصاحب المكتبة (UI فقط - جاهزة لربط الـ API)
class AddBookFormCard extends StatefulWidget {
  /// قائمة التصنيفات المتاحة للاختيار (يمكن تمريرها من الـ API لاحقاً أو من قائمة جاهزة)
  final List<String> categories;//API

  /// [API HOOK - نقطة ربط الـ API]
  /// يستدعيها زميلك بعد التحقق من صحة جميع الحقول لإرسال بيانات الكتاب الجديد إلى الخادم.
  final Future<void> Function(NewBookDraft draft)? onBookSubmitted;//API

  /// حالة التحميل الخارجية أثناء انتظار رد الخادم.
  final bool isLoading;//API

  /// رسالة خطأ قادمة من الخادم (مثلاً: فشل حفظ الكتاب).
  final String? errorMessage;//API

  const AddBookFormCard({
    super.key,
    this.categories = const [
      'برمجة وهندسة برمجيات',
      'شبكات وحواسيب',
      'أدب ورواية',
      'علوم ورياضيات',
      'تاريخ وفلسفة',
    ],
    this.onBookSubmitted,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  State<AddBookFormCard> createState() => _AddBookFormCardState();
}

class _AddBookFormCardState extends State<AddBookFormCard> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    if (widget.categories.isNotEmpty) {
      _selectedCategory = widget.categories.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSaveBook() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _selectedCategory == null) return;

    final int quantity = int.parse(_quantityController.text.trim());//quantity >> from string to integer
    final double price = double.parse(_priceController.text.trim());//price >> from string to integer

    final draft = NewBookDraft(
      title: _titleController.text.trim(),
      category: _selectedCategory!,
      author: _authorController.text.trim(),
      availableCount: quantity,
      price: price,
      description: _descriptionController.text.trim(),
    );

    // [API HOOK - تمرير بيانات الكتاب الجديد لزميلك لإرسال POST Request للخادم]
    widget.onBookSubmitted?.call(draft);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'إضافة كتاب جديد',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'أدخل تفاصيل الكتاب ليصبح متاحاً للبحث والاستعارة في المكتبة',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            // a. اسم الكتاب
            _buildTitleField(),
            const SizedBox(height: 14),

            // b. التصنيف
            _buildCategoryDropdown(),
            const SizedBox(height: 14),

            // c. اسم المؤلف
            _buildAuthorField(),
            const SizedBox(height: 14),

            // d. الكمية المتوفرة + e. السعر في صف واحد مرتب
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildQuantityField()),
                const SizedBox(width: 12),
                Expanded(child: _buildPriceField()),
              ],
            ),
            const SizedBox(height: 14),

            // f. إضافة وصف عن الكتاب
            _buildDescriptionField(),
            const SizedBox(height: 12),

            // [API HOOK - عرض رسالة الخطأ القادمة من الخادم]
            if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty)
              _buildErrorBox(widget.errorMessage!),

            const SizedBox(height: 18),

            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: _fieldDecoration(
        label: 'اسم الكتاب',
        hint: 'مثال: Clean Code',
        icon: Icons.book_outlined,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'يرجى إدخال اسم الكتاب';
        }
        return null;
      },
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      isExpanded: true,
      decoration: _fieldDecoration(
        label: 'التصنيف',
        hint: 'اختر تصنيف الكتاب',
        icon: Icons.category_outlined,
      ),
      items: widget.categories.map((category) {
        return DropdownMenuItem<String>(
          value: category,
          child: Text(
            category,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        );
      }).toList(),
      onChanged: widget.isLoading
          ? null
          : (value) => setState(() => _selectedCategory = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى اختيار التصنيف';
        }
        return null;
      },
    );
  }

  Widget _buildAuthorField() {
    return TextFormField(
      controller: _authorController,
      decoration: _fieldDecoration(
        label: 'اسم المؤلف',
        hint: 'مثال: Robert C. Martin',
        icon: Icons.person_outline_rounded,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'يرجى إدخال اسم المؤلف';
        }
        return null;
      },
    );
  }

  Widget _buildQuantityField() {
    return TextFormField(
      controller: _quantityController,
      keyboardType: TextInputType.number,
      decoration: _fieldDecoration(
        label: 'الكمية المتوفرة',
        hint: 'مثال: 5',
        icon: Icons.inventory_2_outlined,
      ),
      validator: (value) {
        final int? qty = int.tryParse(value?.trim() ?? '');
        if (qty == null || qty < 0) {
          return 'أدخل رقماً صحيحاً';
        }
        return null;
      },
    );
  }

  Widget _buildPriceField() {
    return TextFormField(
      controller: _priceController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: _fieldDecoration(
        label: 'السعر',
        hint: 'مثال: 15.0',
        icon: Icons.payments_outlined,
      ),
      validator: (value) {
        final double? price = double.tryParse(value?.trim() ?? '');
        if (price == null || price < 0) {
          return 'أدخل سعراً صحيحاً';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 3,
      decoration: _fieldDecoration(
        label: 'وصف عن الكتاب',
        hint: 'اكتب نبذة مختصرة عن محتوى الكتاب...',
        icon: Icons.description_outlined,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'يرجى إضافة وصف عن الكتاب';
        }
        return null;
      },
    );
  }

  Widget _buildErrorBox(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF3B7B7)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFB42318), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFFB42318), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton.icon(
      onPressed: widget.isLoading ? null : _handleSaveBook,
      icon: widget.isLoading
          ? const SizedBox(
        height: 18,
        width: 18,
        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
      )
          : const Icon(Icons.add_circle_outline_rounded),
      label: Text(
        widget.isLoading ? 'جاري الإضافة...' : 'إضافة الكتاب إلى المكتبة',
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.border,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}