import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_dialog.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/saerli_map.dart';
import '../../../../core/widgets/shop_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/citizen_repository.dart';

class ProductDetailsScreen extends StatefulWidget {
  final int productId;
  final ProductEntity? initialProduct;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  ProductEntity? _product;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _product = widget.initialProduct;
    _loading = widget.initialProduct == null;
    if (_loading) {
      _fetchDetails();
    }
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await sl<CitizenRepository>().getProductById(widget.productId);
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _error = f.message;
      }),
      (p) => setState(() {
        _loading = false;
        _product = p;
      }),
    );
  }

  Future<void> _openDirections(double lat, double lng) async {
    final googleUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    final appleUri = Uri.parse('https://maps.apple.com/?ll=$lat,$lng&q=$lat,$lng');
    final osmUri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=16/$lat/$lng',
    );

    final candidates = defaultTargetPlatform == TargetPlatform.iOS
        ? [appleUri, googleUri, osmUri]
        : [googleUri, osmUri];

    for (final uri in candidates) {
      if (await canLaunchUrl(uri)) {
        final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (opened) return;
      }
    }

    // In-app browser fallback if no external maps app is available (e.g. simulator)
    if (await launchUrl(googleUri, mode: LaunchMode.inAppBrowserView)) return;

    if (mounted) {
      AppFeedbackDialog.showError(context, AppStrings.openMapFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.productDetails)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _product == null
              ? AppErrorView(
                  message: _error ?? AppStrings.errUnexpected,
                  onRetry: _fetchDetails,
                )
              : _buildContent(context, _product!),
    );
  }

  Widget _buildContent(BuildContext context, ProductEntity product) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: ResponsiveContainer(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: 'product-image-${product.id}',
              child: ClipRRect(
                borderRadius: AppSpacing.borderRadiusLg,
                child: Container(
                  height: 240,
                  color: AppColors.surfaceVariant,
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.imageUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => const Icon(
                            Icons.fastfood_outlined,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.fastfood_outlined,
                          size: 72,
                          color: AppColors.primary,
                        ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentLight,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                          ),
                          child: Text(
                            AppFormatters.formatPrice(product.price),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.accentDark,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.category_outlined, size: 18),
                          label: Text(
                            '${AppStrings.categoryLabel}: ${product.categoryName}',
                          ),
                        ),
                        Chip(
                          avatar: const Icon(Icons.scale_outlined, size: 18),
                          label: Text('${AppStrings.unitPrefix} ${product.unit}'),
                        ),
                        Chip(
                          avatar: const Icon(Icons.event_available_outlined,
                              size: 18),
                          label: Text(
                            '${AppStrings.expiryPrefix} ${AppFormatters.formatDateString(product.expiryDate)}',
                          ),
                        ),
                      ],
                    ),
                    if (product.description != null &&
                        product.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.descriptionLabel,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.description!,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(AppStrings.shopInfo, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            ShopCard(
              shopName: product.merchant.shopName,
              city: product.merchant.city,
              address: product.merchant.address,
              distanceKm: product.distanceKm,
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppSpacing.borderRadiusLg,
              child: SizedBox(
                height: 240,
                child: SaerliMap(
                  lat: product.merchant.lat,
                  lng: product.merchant.lng,
                  zoom: 14.5,
                  markerTitle: product.merchant.shopName,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: AppStrings.getDirections,
              variant: AppButtonVariant.accent,
              icon: Icons.directions_rounded,
              onPressed: () =>
                  _openDirections(product.merchant.lat, product.merchant.lng),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
