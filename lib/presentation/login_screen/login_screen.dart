import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const List<String> _classes = [
    'Std 8 Div A',
    'Std 8 Div B',
    'Std 9 Div A',
    'Std 10 Div A',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rollNoController = TextEditingController(text: '01');
  final _subjectController = TextEditingController(text: 'Mathematics');
  final _parentMobileController = TextEditingController(text: '+91 ');
  final _adminCodeController = TextEditingController();

  static const String _adminAccessCode = String.fromEnvironment(
    'ADMIN_ACCESS_CODE',
    defaultValue: 'GURUKUL-ADMIN',
  );

  bool _isLoading = false;
  String? _errorMessage;
  AppUserRole _selectedRole = AppUserRole.teacher;
  bool _isNewProfile = false;
  String _selectedClass = _classes.first;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    if (SupabaseService.isInitialized) {
      _authSubscription = Supabase.instance.client.auth.onAuthStateChange
          .listen((state) {
            if (state.session != null) {
              unawaited(_routeExistingSession());
            }
          });
    }
    unawaited(_loadPreferredRole());
    unawaited(_routeExistingSession());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollNoController.dispose();
    _subjectController.dispose();
    _parentMobileController.dispose();
    _adminCodeController.dispose();
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadPreferredRole() async {
    final role = await AuthService.preferredRole();
    if (mounted) {
      setState(() => _selectedRole = role);
    }
  }

  Future<void> _routeExistingSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted || !AuthService.isSignedIn) return;

    final isSignedOut = await AuthService.isSignedOutLocally();
    if (!mounted) return;
    if (isSignedOut) {
      await AuthService.finishSignOut();
      return;
    }

    final profile = await ProfileService.completePendingOnboardingIfNeeded();
    if (!mounted || profile == null) return;

    Navigator.pushReplacementNamed(context, _routeForRole(profile.role));
  }

  String _routeForRole(AppUserRole role) {
    switch (role) {
      case AppUserRole.admin:
        return AppRoutes.adminDashboardScreen;
      case AppUserRole.student:
        return AppRoutes.studentHomeScreen;
      case AppUserRole.teacher:
        return AppRoutes.homeScreen;
    }
  }

  Future<void> _startNewProfileSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final fullName = _nameController.text.trim();
    final isDuplicateName = await ProfileService.isFullNameTaken(fullName);
    if (!mounted) return;
    if (isDuplicateName) {
      setState(() {
        _isLoading = false;
        _errorMessage =
            'A profile with this name already exists. Use Returning with the saved Gmail.';
      });
      return;
    }

    await ProfileService.savePendingOnboarding(
      OnboardingDraft(
        fullName: fullName,
        role: _selectedRole,
        className: _selectedRole == AppUserRole.admin
            ? 'Administration'
            : _selectedClass,
        rollNo: _selectedRole == AppUserRole.student
            ? _rollNoController.text.trim()
            : null,
        subject: _selectedRole == AppUserRole.teacher
            ? _subjectController.text.trim()
            : null,
        parentMobile: _selectedRole == AppUserRole.student
            ? _parentMobileController.text.trim()
            : null,
      ),
    );

    await _signInWithGoogle(completeOnboarding: true);
  }

  Future<void> _returningSignIn() async {
    await ProfileService.clearPendingOnboarding();
    await _signInWithGoogle(completeOnboarding: false);
  }

  Future<void> _signInWithGoogle({required bool completeOnboarding}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final isSignedOut = await AuthService.isSignedOutLocally();
      if (isSignedOut) {
        await AuthService.finishSignOut();
        if (!mounted) return;
      }

      if (!isSignedOut && AuthService.isSignedIn) {
        final profile = completeOnboarding
            ? await ProfileService.completePendingOnboardingIfNeeded()
            : await ProfileService.profileForCurrentUser();

        if (mounted && profile != null) {
          Navigator.pushReplacementNamed(context, _routeForRole(profile.role));
        } else if (mounted) {
          setState(() {
            _errorMessage =
                'No school profile found for this Gmail. Create a profile first.';
          });
        }
        return;
      }

      final completedInApp = await AuthService.signInWithGoogle(
        role: completeOnboarding ? _selectedRole : null,
      );
      if (completedInApp && mounted && AuthService.isSignedIn) {
        final profile = completeOnboarding
            ? await ProfileService.completePendingOnboardingIfNeeded()
            : await ProfileService.profileForCurrentUser();

        if (mounted && profile != null) {
          Navigator.pushReplacementNamed(context, _routeForRole(profile.role));
        } else if (mounted) {
          setState(() {
            _errorMessage =
                'No school profile found for this Gmail. Create a profile first.';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          if (AuthService.isCanceledSignIn(e)) {
            _errorMessage = null;
          } else if (e is AuthSetupException) {
            _errorMessage = e.message;
          } else {
            _errorMessage = 'Sign-in failed. Please try again.';
          }
          _isLoading = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildModeSwitch() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariantColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineColor),
      ),
      child: Row(
        children: [
          _modeTab(
            selected: _isNewProfile,
            icon: Icons.person_add_alt_rounded,
            label: 'New profile',
            onTap: () => setState(() => _isNewProfile = true),
          ),
          _modeTab(
            selected: !_isNewProfile,
            icon: Icons.login_rounded,
            label: 'Returning',
            onTap: () => setState(() => _isNewProfile = false),
          ),
        ],
      ),
    );
  }

  Widget _modeTab({
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: _isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected ? AppTheme.primary700 : AppTheme.mutedColor,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? AppTheme.primary700
                          : AppTheme.mutedColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Continue as',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.mutedColor,
          ),
        ),
        SizedBox(height: 1.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 430;
            final cardWidth = isWide
                ? (constraints.maxWidth - 16) / 3
                : constraints.maxWidth;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppUserRole.values
                  .map(
                    (role) => SizedBox(
                      width: cardWidth,
                      child: _roleCard(role),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _roleCard(AppUserRole role) {
    final selected = _selectedRole == role;
    final color = _roleColor(role);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isLoading
            ? null
            : () {
                setState(() => _selectedRole = role);
                unawaited(AuthService.setPreferredRole(role));
              },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? color.withAlpha(24) : AppTheme.surfaceVariantColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : AppTheme.outlineColor,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: selected ? color : AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(11),
                  border: selected
                      ? null
                      : Border.all(color: AppTheme.outlineColor),
                ),
                child: Icon(
                  _roleIcon(role),
                  size: 19,
                  color: selected ? Colors.white : color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _roleTitle(role),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textColor,
                      ),
                    ),
                    Text(
                      _roleSubtitle(role),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, size: 18, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReturningRolesPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariantColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.outlineColor),
      ),
      child: Column(
        children: AppUserRole.values
            .map((role) => _returningRoleRow(role))
            .toList(growable: false),
      ),
    );
  }

  Widget _returningRoleRow(AppUserRole role) {
    final color = _roleColor(role);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withAlpha(24),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_roleIcon(role), size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _roleTitle(role),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textColor,
                  ),
                ),
                Text(
                  _returningSubtitle(role),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: AppTheme.mutedColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _roleIcon(AppUserRole role) {
    switch (role) {
      case AppUserRole.admin:
        return Icons.admin_panel_settings_outlined;
      case AppUserRole.teacher:
        return Icons.school_outlined;
      case AppUserRole.student:
        return Icons.menu_book_outlined;
    }
  }

  String _roleTitle(AppUserRole role) {
    switch (role) {
      case AppUserRole.admin:
        return 'Admin';
      case AppUserRole.teacher:
        return 'Teacher';
      case AppUserRole.student:
        return 'Student';
    }
  }

  String _roleSubtitle(AppUserRole role) {
    switch (role) {
      case AppUserRole.admin:
        return 'School setup';
      case AppUserRole.teacher:
        return 'Class work';
      case AppUserRole.student:
        return 'Learning';
    }
  }

  String _returningSubtitle(AppUserRole role) {
    switch (role) {
      case AppUserRole.admin:
        return 'Opens the admin console';
      case AppUserRole.teacher:
        return 'Opens the teacher dashboard';
      case AppUserRole.student:
        return 'Opens the student portal';
    }
  }

  Color _roleColor(AppUserRole role) {
    switch (role) {
      case AppUserRole.admin:
        return AppTheme.primary700;
      case AppUserRole.teacher:
        return AppTheme.accent500;
      case AppUserRole.student:
        return AppTheme.success;
    }
  }

  Widget _buildOnboardingFields() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (value) {
              if ((value ?? '').trim().length < 2) {
                return 'Enter the student or teacher name';
              }
              return null;
            },
          ),
          SizedBox(height: 1.5.h),
          if (_selectedRole == AppUserRole.admin) ...[
            TextFormField(
              controller: _adminCodeController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Admin access code',
                prefixIcon: Icon(Icons.admin_panel_settings_outlined),
              ),
              validator: (value) {
                if ((value ?? '').trim() != _adminAccessCode) {
                  return 'Enter the school admin access code';
                }
                return null;
              },
            ),
          ] else ...[
            DropdownButtonFormField<String>(
              value: _selectedClass,
              decoration: const InputDecoration(
                labelText: 'Classroom',
                prefixIcon: Icon(Icons.class_outlined),
              ),
              items: _classes
                  .map(
                    (className) => DropdownMenuItem<String>(
                      value: className,
                      child: Text(className),
                    ),
                  )
                  .toList(),
              onChanged: _isLoading
                  ? null
                  : (value) => setState(() => _selectedClass = value!),
            ),
          ],
          SizedBox(height: 1.5.h),
          if (_selectedRole == AppUserRole.student) ...[
            TextFormField(
              controller: _rollNoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Roll number',
                prefixIcon: Icon(Icons.format_list_numbered_rounded),
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Enter roll number';
                }
                return null;
              },
            ),
            SizedBox(height: 1.5.h),
            TextFormField(
              controller: _parentMobileController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Parent mobile number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                final digitsOnly = (value ?? '').replaceAll(
                  RegExp(r'[^0-9]'),
                  '',
                );
                if (digitsOnly.length < 10) {
                  return 'Enter parent mobile number';
                }
                return null;
              },
            ),
          ] else if (_selectedRole == AppUserRole.teacher)
            TextFormField(
              controller: _subjectController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Subject',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Enter assigned subject';
                }
                return null;
              },
            ),
        ],
      ),
    );
  }

  Widget _buildGoogleButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.textColor,
          side: BorderSide(color: AppTheme.outlineColor, width: 1.5),
          padding: EdgeInsets.symmetric(vertical: 1.8.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          backgroundColor: Colors.white,
        ),
        child: _isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.primary700,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.network(
                    'https://www.google.com/favicon.ico',
                    width: 20,
                    height: 20,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.g_mobiledata_rounded,
                      size: 22,
                      color: AppTheme.primary700,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Flexible(
                    child: Text(
                      label,
                      style: GoogleFonts.manrope(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final logoSize = min(72.0, max(56.0, screenWidth * 0.16));

    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                // Logo / Icon
                Container(
                  width: logoSize,
                  height: logoSize,
                  decoration: BoxDecoration(
                    color: AppTheme.primary700,
                    borderRadius: BorderRadius.circular(18.0),
                  ),
                  child: Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: logoSize * 0.52,
                  ),
                ),
                SizedBox(height: 3.h),

                // App name
                Text(
                  'TeacherDesk',
                  style: GoogleFonts.manrope(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  'Smart school management platform',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.sp,
                    color: AppTheme.mutedColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 6.h),

                // Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(5.w),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(20.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(12),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isNewProfile ? 'Create school profile' : 'Welcome back',
                        style: GoogleFonts.manrope(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textColor,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        _isNewProfile
                            ? 'Tell us who you are, then verify with Gmail'
                            : 'Use your Gmail. We will detect your school role automatically.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.sp,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      _buildModeSwitch(),
                      SizedBox(height: 3.h),
                      if (_isNewProfile) ...[
                        _buildRoleSelector(),
                        SizedBox(height: 2.h),
                        _buildOnboardingFields(),
                        SizedBox(height: 3.h),
                      ] else ...[
                        _buildReturningRolesPanel(),
                        SizedBox(height: 3.h),
                      ],

                      // Error message
                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: AppTheme.dangerContainer,
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                color: AppTheme.danger,
                                size: 16,
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.sp,
                                    color: AppTheme.danger,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 2.h),
                      ],

                      _buildGoogleButton(
                        label: _isNewProfile
                            ? 'Save & continue with Google'
                            : 'Continue with saved Gmail',
                        onPressed: _isNewProfile
                            ? _startNewProfileSignIn
                            : _returningSignIn,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 4.h),
                Text(
                  'By signing in, you agree to our Terms of Service\nand Privacy Policy',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.sp,
                    color: AppTheme.mutedColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
