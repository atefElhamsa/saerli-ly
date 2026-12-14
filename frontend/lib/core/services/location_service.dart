import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../localization/app_strings.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';

class UserCoordinates {
  final double lat;
  final double lng;

  const UserCoordinates({required this.lat, required this.lng});
}

class LocationService {
  /// يطلب إذن الموقع مع شرح ودي بالعربية، ويعمل التطبيق بشكل طبيعي إذا تم الرفض
  Future<UserCoordinates?> getUserLocationWithPrompt(
    BuildContext context, {
    bool showPromptIfDenied = true,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && showPromptIfDenied) {
        if (!context.mounted) return null;
        final shouldAsk = await _showFriendlyPermissionDialog(context);
        if (!shouldAsk) return null;
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      try {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 6),
          ),
        );
        return UserCoordinates(lat: pos.latitude, lng: pos.longitude);
      } catch (_) {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          return UserCoordinates(lat: last.latitude, lng: last.longitude);
        }
        return null;
      }
    } catch (_) {
      return null;
    }
  }

  Future<UserCoordinates?> getCurrentLocationSilently() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
      return UserCoordinates(lat: pos.latitude, lng: pos.longitude);
    } catch (_) {
      try {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          return UserCoordinates(lat: last.latitude, lng: last.longitude);
        }
      } catch (_) {}
      return null;
    }
  }

  Future<bool> _showFriendlyPermissionDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.location_on_rounded,
          color: AppColors.primary,
          size: 40,
        ),
        title: const Text(AppStrings.locationPromptTitle),
        content: const Text(
          AppStrings.locationPromptBody,
          textAlign: TextAlign.center,
        ),
        actions: [
          AppButton(
            label: AppStrings.allowLocation,
            onPressed: () => Navigator.pop(ctx, true),
          ),
          const SizedBox(height: 8),
          AppButton(
            label: AppStrings.continueWithoutLocation,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(ctx, false),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
