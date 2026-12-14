import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_dialog.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../domain/entities/merchant_profile_entity.dart';
import '../cubit/merchant_cubit.dart';
import '../cubit/merchant_state.dart';

class ProductFormScreen extends StatefulWidget {
  final MerchantProductEntity? existingProduct;

  const ProductFormScreen({super.key, this.existingProduct});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();

  static const _units = ['كجم', 'لتر', 'علبة', 'حبة'];
  String _selectedUnit = _units.first;
  int? _selectedCategoryId;
  DateTime? _expiryDate;
  XFile? _pickedImage;
  Uint8List? _pickedBytes;

  bool get isEdit => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProduct;
    if (p != null) {
      _nameCtrl.text = p.name;
      _priceCtrl.text = p.price.toString();
      _descCtrl.text = p.description ?? '';
      _selectedUnit = _units.contains(p.unit) ? p.unit : _units.first;
      _selectedCategoryId = p.categoryId;
      _expiryDate = DateTime.tryParse(p.expiryDate);
      if (_expiryDate != null) {
        _expiryCtrl.text = AppFormatters.formatDate(_expiryDate!);
      }
    } else {
      final cats = context.read<MerchantCubit>().state.categories;
      if (cats.isNotEmpty) {
        _selectedCategoryId = cats.first.id;
      }
      _expiryDate = DateTime.now().add(const Duration(days: 90));
      _expiryCtrl.text = AppFormatters.formatDate(_expiryDate!);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    _expiryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 1200,
      imageQuality: 82,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedImage = file;
      _pickedBytes = bytes;
    });
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 30)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() {
        _expiryDate = picked;
        _expiryCtrl.text = AppFormatters.formatDate(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null || _expiryDate == null) return;

    final isoDate = _expiryDate!.toIso8601String().split('T').first;
    final ok = await context.read<MerchantCubit>().saveProduct(
          existingId: widget.existingProduct?.id,
          name: _nameCtrl.text.trim(),
          price: double.parse(_priceCtrl.text.trim()),
          unit: _selectedUnit,
          categoryId: _selectedCategoryId!,
          expiryDate: isoDate,
          pickedImage: _pickedImage,
          currentImageUrl: widget.existingProduct?.imageUrl,
          description: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
        );

    if (ok && mounted) {
      await AppFeedbackDialog.showSuccess(context, AppStrings.productSaved);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? AppStrings.editProduct : AppStrings.addProduct),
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
          final cats = state.categories;
          if (_selectedCategoryId == null && cats.isNotEmpty) {
            _selectedCategoryId = cats.first.id;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ResponsiveContainer(
              maxWidth: 620,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image Picker Preview
                    GestureDetector(
                      onTap: () => _showImagePickerSheet(),
                      child: Container(
                        height: 170,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: AppSpacing.borderRadiusLg,
                          border: Border.all(color: AppColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _pickedBytes != null
                            ? Image.memory(_pickedBytes!, fit: BoxFit.cover)
                            : (widget.existingProduct?.imageUrl != null &&
                                    widget.existingProduct!.imageUrl!.isNotEmpty)
                                ? CachedNetworkImage(
                                    imageUrl: widget.existingProduct!.imageUrl!,
                                    fit: BoxFit.cover,
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.add_a_photo_outlined,
                                        size: 40,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        AppStrings.productImage,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                  ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _nameCtrl,
                      label: AppStrings.productName,
                      prefixIcon: Icons.shopping_bag_outlined,
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? AppStrings.errRequiredField
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: AppTextField(
                            controller: _priceCtrl,
                            label: AppStrings.productPrice,
                            prefixIcon: Icons.payments_outlined,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textDirection: TextDirection.ltr,
                            validator: (v) {
                              final parsed = double.tryParse((v ?? '').trim());
                              if (parsed == null || parsed <= 0) {
                                return AppStrings.errInvalidPrice;
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _selectedUnit,
                            decoration: const InputDecoration(
                              labelText: AppStrings.productUnit,
                            ),
                            items: _units
                                .map((u) => DropdownMenuItem(
                                      value: u,
                                      child: Text(u),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedUnit = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: AppStrings.productCategory,
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: cats
                          .map((c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(c.name),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategoryId = v),
                      validator: (v) =>
                          v == null ? AppStrings.errRequiredField : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _expiryCtrl,
                      label: AppStrings.productExpiry,
                      prefixIcon: Icons.calendar_month_outlined,
                      readOnly: true,
                      onTap: _pickExpiryDate,
                      validator: (v) => (v == null || v.isEmpty)
                          ? AppStrings.errRequiredField
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _descCtrl,
                      label: AppStrings.productDescription,
                      maxLines: 3,
                      maxLength: 150,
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

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.pickFromGallery),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text(AppStrings.takePhoto),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}
