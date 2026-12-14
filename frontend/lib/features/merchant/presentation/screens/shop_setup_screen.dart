import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_dialog.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/saerli_map.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/merchant_cubit.dart';
import '../cubit/merchant_state.dart';

class ShopSetupScreen extends StatefulWidget {
  final bool isEditing;

  const ShopSetupScreen({super.key, this.isEditing = false});

  @override
  State<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends State<ShopSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  static const _libyanCities = [
    (name: 'طرابلس', lat: 32.8872, lng: 13.1913),
    (name: 'بنغازي', lat: 32.0948, lng: 20.0872),
    (name: 'مصراتة', lat: 32.3754, lng: 15.0925),
    (name: 'الزاوية', lat: 32.7571, lng: 12.7276),
    (name: 'سبها', lat: 27.0377, lng: 14.4283),
  ];

  // Default to Tripoli center (32.8872, 13.1913)
  double _lat = 32.8872;
  double _lng = 13.1913;
  bool _locationPicked = true;

  @override
  void initState() {
    super.initState();
    final existing = context.read<AuthCubit>().state.user?.merchant;
    if (existing != null) {
      _shopNameCtrl.text = existing.shopName;
      _cityCtrl.text = existing.city;
      _addressCtrl.text = existing.address;
      _lat = existing.lat;
      _lng = existing.lng;
      _locationPicked = true;
    }
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    final coords = await sl<LocationService>().getUserLocationWithPrompt(context);
    if (!mounted) return;
    if (coords == null) {
      await AppFeedbackDialog.showWarning(
        context,
        'تعذر جلب موقعك الحالي، يمكنك النقر مباشرة على الخريطة لتحديد الموقع',
      );
      return;
    }
    setState(() {
      _lat = coords.lat;
      _lng = coords.lng;
      _locationPicked = true;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_locationPicked) {
      await AppFeedbackDialog.showError(context, AppStrings.errPickLocation);
      return;
    }

    final summary = await context.read<MerchantCubit>().saveShopInfo(
          shopName: _shopNameCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          lat: _lat,
          lng: _lng,
        );

    if (!mounted || summary == null) return;
    context.read<AuthCubit>().updateMerchantSummary(summary);
    await AppFeedbackDialog.showSuccess(context, AppStrings.shopSavedSuccess);
    if (widget.isEditing && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? AppStrings.shopEditTitle : AppStrings.shopSetupTitle,
        ),
      ),
      body: BlocConsumer<MerchantCubit, MerchantState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            final msg = state.errorMessage!;
            context.read<MerchantCubit>().clearError();
            AppFeedbackDialog.showError(context, msg);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ResponsiveContainer(
              maxWidth: 640,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.shopSetupSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _shopNameCtrl,
                      label: AppStrings.shopName,
                      prefixIcon: Icons.storefront_outlined,
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? AppStrings.errRequiredField
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _cityCtrl,
                      label: AppStrings.city,
                      hint: 'طرابلس، بنغازي، مصراتة...',
                      prefixIcon: Icons.location_city_outlined,
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? AppStrings.errRequiredField
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: _libyanCities.map((c) {
                        return ActionChip(
                          label: Text(c.name),
                          onPressed: () {
                            setState(() {
                              _cityCtrl.text = c.name;
                              _lat = c.lat;
                              _lng = c.lng;
                              _locationPicked = true;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _addressCtrl,
                      label: AppStrings.address,
                      prefixIcon: Icons.place_outlined,
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? AppStrings.errRequiredField
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.pickLocationOnMap,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _useCurrentLocation,
                          icon: const Icon(Icons.my_location_rounded, size: 18),
                          label: const Text(AppStrings.useCurrentLocation),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: AppSpacing.borderRadiusLg,
                      child: SizedBox(
                        height: 260,
                        child: SaerliMap(
                          lat: _lat,
                          lng: _lng,
                          zoom: 13.5,
                          onLocationSelected: (pos) {
                            setState(() {
                              _lat = pos.lat;
                              _lng = pos.lng;
                              _locationPicked = true;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          _locationPicked
                              ? Icons.check_circle_rounded
                              : Icons.info_outline_rounded,
                          size: 18,
                          color: _locationPicked
                              ? AppColors.success
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${AppStrings.locationPicked} (${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}) — اضغط على الخريطة لتغيير الدبوس',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: AppStrings.save,
                      isLoading: state.isActionLoading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
