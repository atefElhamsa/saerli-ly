import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_dialog.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/admin_entities.dart';
import '../cubit/admin_cubit.dart';

class AdminMerchantDetailsDialog extends StatefulWidget {
  final int merchantId;

  const AdminMerchantDetailsDialog({super.key, required this.merchantId});

  @override
  State<AdminMerchantDetailsDialog> createState() =>
      _AdminMerchantDetailsDialogState();
}

class _AdminMerchantDetailsDialogState
    extends State<AdminMerchantDetailsDialog> {
  AdminMerchantEntity? _details;
  bool _loading = true;
  final _daysCtrl = TextEditingController(text: '30');
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res =
        await context.read<AdminCubit>().getMerchantDetails(widget.merchantId);
    if (!mounted) return;
    setState(() {
      _details = res;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _daysCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _activateOrRenew({required bool renew}) async {
    final days = int.tryParse(_daysCtrl.text.trim()) ?? 30;
    if (days < 1) return;
    final ok = await context.read<AdminCubit>().activateMerchant(
          widget.merchantId,
          days: days,
          note: _noteCtrl.text.trim(),
          renew: renew,
        );
    if (ok && mounted) {
      await AppFeedbackDialog.showSuccess(
        context,
        AppStrings.merchantActivatedSuccess,
      );
      if (mounted) await _load();
    }
  }

  Future<void> _deactivate() async {
    final ok =
        await context.read<AdminCubit>().deactivateMerchant(widget.merchantId);
    if (ok && mounted) {
      await AppFeedbackDialog.showWarning(
        context,
        AppStrings.merchantDeactivatedSuccess,
      );
      if (mounted) await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: _loading
            ? const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              )
            : _details == null
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text(AppStrings.errUnexpected),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _details!.shopName,
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${_details!.owner.name} • ${_details!.owner.phone}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          '${_details!.city} - ${_details!.address}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          children: [
                            Chip(
                              backgroundColor: _details!.isActive
                                  ? AppColors.primaryLight
                                  : AppColors.errorLight,
                              label: Text(
                                _details!.isActive
                                    ? '${AppStrings.subscriptionActive} (${_details!.daysLeft} ${AppStrings.dayUnit})'
                                    : AppStrings.subscriptionExpired,
                              ),
                            ),
                            Chip(
                              label: Text(
                                '${AppStrings.productsCountLabel}: ${_details!.productsCount}',
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                controller: _daysCtrl,
                                label: AppStrings.daysCount,
                                keyboardType: TextInputType.number,
                                textDirection: TextDirection.ltr,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              flex: 2,
                              child: AppTextField(
                                controller: _noteCtrl,
                                label: AppStrings.activationNote,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final activateBtn = AppButton(
                              label: _details!.isActive
                                  ? AppStrings.renewMerchant
                                  : AppStrings.activateMerchant,
                              icon: Icons.verified_outlined,
                              onPressed: () =>
                                  _activateOrRenew(renew: _details!.isActive),
                            );
                            final deactivateBtn = AppButton(
                              label: AppStrings.deactivateMerchant,
                              variant: AppButtonVariant.danger,
                              icon: Icons.block_rounded,
                              onPressed: _deactivate,
                            );

                            if (!_details!.isActive) {
                              return activateBtn;
                            }
                            if (constraints.maxWidth < 400) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  activateBtn,
                                  const SizedBox(height: AppSpacing.xs),
                                  deactivateBtn,
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: activateBtn),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(child: deactivateBtn),
                              ],
                            );
                          },
                        ),
                        const Divider(height: AppSpacing.lg),
                        Text(
                          AppStrings.subscriptionHistory,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        if (_details!.subscriptions.isEmpty)
                          Text(
                            AppStrings.noSubscriptionHistory,
                            style: Theme.of(context).textTheme.bodySmall,
                          )
                        else
                          ..._details!.subscriptions.map(
                            (sub) => Card(
                              margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: ListTile(
                                dense: true,
                                leading: const Icon(
                                  Icons.history_rounded,
                                  color: AppColors.primary,
                                ),
                                title: Text(
                                  '${AppFormatters.formatDateString(sub.startsAt)} ← ${AppFormatters.formatDateString(sub.endsAt)}',
                                ),
                                subtitle: Text(
                                  'بواسطة: ${sub.activatedByName}${sub.note != null ? ' • ${sub.note}' : ''}',
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
