import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_dialog.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/saerli_logo.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(bool otpEnabled) async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthCubit>().register(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          password: _passwordCtrl.text,
          otpCode: otpEnabled ? _otpCtrl.text.trim() : null,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.registerTitle)),
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              final msg = state.errorMessage!;
              context.read<AuthCubit>().clearError();
              AppFeedbackDialog.showError(context, msg);
            }
          },
          builder: (context, state) {
            final otpEnabled = state.publicConfig.otpEnabled;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ResponsiveContainer(
                  maxWidth: 460,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SaerliLogo(size: 56, showWordmark: false),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          AppStrings.registerSubtitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _nameCtrl,
                          label: AppStrings.fullName,
                          prefixIcon: Icons.person_outline_rounded,
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return AppStrings.errRequiredField;
                            }
                            if (v.trim().length < 2) {
                              return AppStrings.errShortName;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _phoneCtrl,
                          label: AppStrings.phoneNumber,
                          hint: AppStrings.phoneHint,
                          prefixIcon: Icons.phone_android_rounded,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          textDirection: TextDirection.ltr,
                          validator: AppFormatters.validateLibyanPhone,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _passwordCtrl,
                          label: AppStrings.password,
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: true,
                          textInputAction: otpEnabled
                              ? TextInputAction.next
                              : TextInputAction.done,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return AppStrings.errRequiredField;
                            }
                            if (v.length < 6) return AppStrings.errShortPassword;
                            return null;
                          },
                        ),
                        if (otpEnabled) ...[
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _otpCtrl,
                                  label: AppStrings.otpCode,
                                  prefixIcon: Icons.sms_outlined,
                                  keyboardType: TextInputType.number,
                                  validator: (v) =>
                                      (v == null || v.trim().length < 4)
                                          ? AppStrings.errRequiredField
                                          : null,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              SizedBox(
                                width: 120,
                                child: AppButton(
                                  label: AppStrings.sendOtp,
                                  variant: AppButtonVariant.outlined,
                                  onPressed: state.isActionLoading
                                      ? null
                                      : () {
                                          if (AppFormatters.validateLibyanPhone(
                                                  _phoneCtrl.text) ==
                                              null) {
                                            context
                                                .read<AuthCubit>()
                                                .sendOtp(_phoneCtrl.text.trim());
                                          }
                                        },
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        AppButton(
                          label: AppStrings.registerTitle,
                          variant: AppButtonVariant.accent,
                          isLoading: state.isActionLoading,
                          onPressed: () => _submit(otpEnabled),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.xs,
                          children: [
                            Text(
                              AppStrings.haveAccountQuestion,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Semantics(
                              button: true,
                              label: AppStrings.loginTitle,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => context.go('/login'),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.sm,
                                    horizontal: AppSpacing.xxs,
                                  ),
                                  child: Text(
                                    AppStrings.loginTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                          decoration: TextDecoration.underline,
                                          decorationColor: AppColors.primary,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
