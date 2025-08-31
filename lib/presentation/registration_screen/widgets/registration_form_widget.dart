import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RegistrationFormWidget extends StatefulWidget {
  final Function(Map<String, String>) onFormSubmit;
  final bool isLoading;

  const RegistrationFormWidget({
    super.key,
    required this.onFormSubmit,
    required this.isLoading,
  });

  @override
  State<RegistrationFormWidget> createState() => _RegistrationFormWidgetState();
}

class _RegistrationFormWidgetState extends State<RegistrationFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _acceptTerms = false;

  // Validation states
  bool _isFullNameValid = false;
  bool _isEmailValid = false;
  bool _isPhoneValid = false;
  bool _isPasswordValid = false;
  bool _isConfirmPasswordValid = false;

  // Password strength
  int _passwordStrength = 0;

  @override
  void initState() {
    super.initState();
    _setupValidationListeners();
  }

  void _setupValidationListeners() {
    _fullNameController.addListener(() {
      setState(() {
        _isFullNameValid = _validateFullName(_fullNameController.text);
      });
    });

    _emailController.addListener(() {
      setState(() {
        _isEmailValid = _validateEmail(_emailController.text);
      });
    });

    _phoneController.addListener(() {
      setState(() {
        _isPhoneValid = _validatePhone(_phoneController.text);
      });
    });

    _passwordController.addListener(() {
      setState(() {
        _isPasswordValid = _validatePassword(_passwordController.text);
        _passwordStrength =
            _calculatePasswordStrength(_passwordController.text);
        _isConfirmPasswordValid = _validateConfirmPassword(
          _passwordController.text,
          _confirmPasswordController.text,
        );
      });
    });

    _confirmPasswordController.addListener(() {
      setState(() {
        _isConfirmPasswordValid = _validateConfirmPassword(
          _passwordController.text,
          _confirmPasswordController.text,
        );
      });
    });
  }

  bool _validateFullName(String value) {
    return value.trim().length >= 2 && value.trim().contains(' ');
  }

  bool _validateEmail(String value) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value);
  }

  bool _validatePhone(String value) {
    return RegExp(r'^(\+254|0)[17]\d{8}$').hasMatch(value);
  }

  bool _validatePassword(String value) {
    return value.length >= 8 &&
        RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(value);
  }

  bool _validateConfirmPassword(String password, String confirmPassword) {
    return password.isNotEmpty && password == confirmPassword;
  }

  int _calculatePasswordStrength(String password) {
    int strength = 0;
    if (password.length >= 8) strength++;
    if (RegExp(r'[a-z]').hasMatch(password)) strength++;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength++;
    if (RegExp(r'\d').hasMatch(password)) strength++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength++;
    return strength;
  }

  bool get _isFormValid {
    return _isFullNameValid &&
        _isEmailValid &&
        _isPhoneValid &&
        _isPasswordValid &&
        _isConfirmPasswordValid &&
        _acceptTerms;
  }

  void _submitForm() {
    if (_isFormValid && !widget.isLoading) {
      final formData = {
        'fullName': _fullNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'password': _passwordController.text,
      };
      widget.onFormSubmit(formData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFullNameField(),
          SizedBox(height: 3.h),
          _buildEmailField(),
          SizedBox(height: 3.h),
          _buildPhoneField(),
          SizedBox(height: 3.h),
          _buildPasswordField(),
          SizedBox(height: 1.h),
          _buildPasswordStrengthIndicator(),
          SizedBox(height: 3.h),
          _buildConfirmPasswordField(),
          SizedBox(height: 4.h),
          _buildTermsCheckbox(),
          SizedBox(height: 4.h),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildFullNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _fullNameController,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Full Name',
            hintText: 'Enter your full name',
            suffixIcon: _fullNameController.text.isNotEmpty
                ? CustomIconWidget(
                    iconName: _isFullNameValid ? 'check_circle' : 'error',
                    color: _isFullNameValid
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.error,
                    size: 20,
                  )
                : null,
          ),
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        if (_fullNameController.text.isNotEmpty && !_isFullNameValid)
          Padding(
            padding: EdgeInsets.only(top: 0.5.h, left: 2.w),
            child: Text(
              'Please enter your full name (first and last name)',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Email Address',
            hintText: 'Enter your email address',
            suffixIcon: _emailController.text.isNotEmpty
                ? CustomIconWidget(
                    iconName: _isEmailValid ? 'check_circle' : 'error',
                    color: _isEmailValid
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.error,
                    size: 20,
                  )
                : null,
          ),
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        if (_emailController.text.isNotEmpty && !_isEmailValid)
          Padding(
            padding: EdgeInsets.only(top: 0.5.h, left: 2.w),
            child: Text(
              'Please enter a valid email address',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Phone Number',
            hintText: '+254 or 07/01 format',
            suffixIcon: _phoneController.text.isNotEmpty
                ? CustomIconWidget(
                    iconName: _isPhoneValid ? 'check_circle' : 'error',
                    color: _isPhoneValid
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.error,
                    size: 20,
                  )
                : null,
          ),
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        if (_phoneController.text.isNotEmpty && !_isPhoneValid)
          Padding(
            padding: EdgeInsets.only(top: 0.5.h, left: 2.w),
            child: Text(
              'Please enter a valid Kenyan phone number',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _passwordController,
          obscureText: !_isPasswordVisible,
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: 'Create a strong password',
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_passwordController.text.isNotEmpty)
                  CustomIconWidget(
                    iconName: _isPasswordValid ? 'check_circle' : 'error',
                    color: _isPasswordValid
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.error,
                    size: 20,
                  ),
                SizedBox(width: 1.w),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                  icon: CustomIconWidget(
                    iconName:
                        _isPasswordVisible ? 'visibility_off' : 'visibility',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        if (_passwordController.text.isNotEmpty && !_isPasswordValid)
          Padding(
            padding: EdgeInsets.only(top: 0.5.h, left: 2.w),
            child: Text(
              'Password must be 8+ characters with uppercase, lowercase, and number',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator() {
    if (_passwordController.text.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (index) {
            return Expanded(
              child: Container(
                height: 0.5.h,
                margin: EdgeInsets.only(right: index < 4 ? 1.w : 0),
                decoration: BoxDecoration(
                  color: index < _passwordStrength
                      ? _getStrengthColor(_passwordStrength)
                      : AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 0.5.h),
        Text(
          _getStrengthText(_passwordStrength),
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: _getStrengthColor(_passwordStrength),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getStrengthColor(int strength) {
    switch (strength) {
      case 0:
      case 1:
        return AppTheme.lightTheme.colorScheme.error;
      case 2:
      case 3:
        return const Color(0xFFF59E0B);
      case 4:
      case 5:
        return AppTheme.lightTheme.colorScheme.tertiary;
      default:
        return AppTheme.lightTheme.colorScheme.outline;
    }
  }

  String _getStrengthText(int strength) {
    switch (strength) {
      case 0:
      case 1:
        return 'Weak password';
      case 2:
      case 3:
        return 'Medium password';
      case 4:
      case 5:
        return 'Strong password';
      default:
        return '';
    }
  }

  Widget _buildConfirmPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: !_isConfirmPasswordVisible,
          decoration: InputDecoration(
            labelText: 'Confirm Password',
            hintText: 'Re-enter your password',
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_confirmPasswordController.text.isNotEmpty)
                  CustomIconWidget(
                    iconName:
                        _isConfirmPasswordValid ? 'check_circle' : 'error',
                    color: _isConfirmPasswordValid
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.error,
                    size: 20,
                  ),
                SizedBox(width: 1.w),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    });
                  },
                  icon: CustomIconWidget(
                    iconName: _isConfirmPasswordVisible
                        ? 'visibility_off'
                        : 'visibility',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          style: AppTheme.lightTheme.textTheme.bodyLarge,
        ),
        if (_confirmPasswordController.text.isNotEmpty &&
            !_isConfirmPasswordValid)
          Padding(
            padding: EdgeInsets.only(top: 0.5.h, left: 2.w),
            child: Text(
              'Passwords do not match',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _acceptTerms,
          onChanged: (value) {
            setState(() {
              _acceptTerms = value ?? false;
            });
          },
        ),
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _acceptTerms = !_acceptTerms;
              });
            },
            child: Padding(
              padding: EdgeInsets.only(top: 1.5.h),
              child: RichText(
                text: TextSpan(
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                  children: [
                    const TextSpan(text: 'I agree to the '),
                    TextSpan(
                      text: 'Terms of Service',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const TextSpan(
                        text: ' of Maranatha Christians Chapel Int\'l'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 7.h,
      child: ElevatedButton(
        onPressed: _isFormValid && !widget.isLoading ? _submitForm : null,
        child: widget.isLoading
            ? SizedBox(
                width: 5.w,
                height: 5.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.lightTheme.colorScheme.onPrimary,
                  ),
                ),
              )
            : Text(
                'Create Account',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
