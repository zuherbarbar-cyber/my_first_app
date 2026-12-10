//الواجهة الاساسية لتسجيل الدخول

import 'package:flutter/material.dart';
import 'package:my_first_app/core/theme/app_colors.dart';


class LoginFormCard extends StatefulWidget {



  final Future<void> Function(String phone, String password)? onLoginSubmitted;//Api
  //function that called when you press thr button of login and make sure that the
  //field is true



  final VoidCallback? onGoToRegister;//API
  //function that called when you want to make a new account


  final bool isLoading;//API


  final String? errorMessage;//API

  const LoginFormCard({
    super.key,
    this.onLoginSubmitted,
    this.onGoToRegister,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  State<LoginFormCard> createState() => _LoginFormCardState();
}

class _LoginFormCardState extends State<LoginFormCard> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;//for hide the password like this(......)

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {//function to send a model

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    widget.onLoginSubmitted?.call(phone, password);//Api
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
      child: Form(//يجمع الحقول في حاوية واحدة غير مرئية
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Login',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'enter your mobile phone and password to access your account',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            _buildPhoneField(),
            const SizedBox(height: 14),

            _buildPasswordField(),
            const SizedBox(height: 12),

            // error message came from server
            if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty)//API
              _buildServerErrorBox(widget.errorMessage!),

            const SizedBox(height: 18),

            // login button
            _buildLoginButton(),
            const SizedBox(height: 12),

            // create a new account button
            _buildRegisterLink(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneField(){
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      textDirection: TextDirection.ltr,//left to right
      decoration: _inputDecoration(
        label: 'Phone number',
        hint: '09xxxxxxxx',
        prefixIcon: Icons.phone_android_rounded,
      ),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) {
          return 'Please enter your phone number';
        }
        if (text.length < 8) {
          return 'Your phone number is incomplete';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField(){
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      decoration: _inputDecoration(
        label: 'Password',
        hint: '••••••••',
        prefixIcon: Icons.lock_outline_rounded,
        suffixIcon: IconButton(
          onPressed: () {
            setState(() => _obscurePassword = !_obscurePassword);
          },
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.textSecondary,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        if (value.length < 6) {
          return 'The password must be ai least 6 characters';
        }
        return null;
      },
    );
  }

  Widget _buildServerErrorBox(String message) {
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
              style: const TextStyle(
                color: Color(0xFFB42318),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return ElevatedButton(
      onPressed: widget.isLoading ? null : _handleSubmit,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,//color of handwriting
        disabledBackgroundColor: AppColors.border,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: widget.isLoading
          ? const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.0,//width of the circle
          color: Colors.white,
        ),
      )
          : const Text(
        'Login',
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return TextButton(
      onPressed: widget.isLoading ? null : widget.onGoToRegister,
      child: const Text(
        "Don't have an account? Create a new account ",
        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(prefixIcon, color: AppColors.textSecondary),
      suffixIcon: suffixIcon,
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