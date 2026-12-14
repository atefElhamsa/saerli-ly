import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_dialog.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/saerli_logo.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthCubit>();
    final ok = await auth.login(
      phone: _phoneCtrl.text.trim(),
      password: _passwordCtrl.text,
    );
    if (!ok || !mounted) return;

    if (auth.state.user?.role != UserRole.admin) {
      await auth.logout();
      if (!mounted) return;
      await AppFeedbackDialog.showError(
        context,
        'هذا الحساب لا يملك صلاحيات المشرف',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            final msg = state.errorMessage!;
            context.read<AuthCubit>().clearError();
            AppFeedbackDialog.showError(context, msg);
          }
        },
        builder: (context, state) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SaerliLogo(size: 72),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            AppStrings.adminPanelTitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.adminLoginSubtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppTextField(
                            controller: _phoneCtrl,
                            label: AppStrings.phoneNumber,
                            hint: AppStrings.phoneHint,
                            prefixIcon: Icons.admin_panel_settings_outlined,
                            textDirection: TextDirection.ltr,
                            validator: AppFormatters.validateLibyanPhone,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            controller: _passwordCtrl,
                            label: AppStrings.password,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: true,
                            onSubmitted: (_) => _submit(),
                            validator: (v) => (v == null || v.length < 6)
                                ? AppStrings.errShortPassword
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppButton(
                            label: AppStrings.loginTitle,
                            isLoading: state.isActionLoading,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
