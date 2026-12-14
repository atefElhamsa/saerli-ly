import 'package:equatable/equatable.dart';

/// نتيجة موحدة (Either) للتعامل النظيف مع الأخطاء والنجاح
sealed class Either<L, R> {
  const Either();

  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;

  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return switch (this) {
      Left<L, R>(value: final l) => onLeft(l),
      Right<L, R>(value: final r) => onRight(r),
    };
  }
}

final class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);
}

final class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);
}

sealed class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

final class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {super.code, this.statusCode});

  @override
  List<Object?> get props => [message, code, statusCode];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'تعذر الاتصال بالشبكة، يرجى التحقق من الإنترنت']);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'تعذر قراءة البيانات المحفوظة محلياً']);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً']);
}

final class SubscriptionExpiredFailure extends Failure {
  const SubscriptionExpiredFailure([
    super.message = 'اشتراكك منتهي، تواصل مع الإدارة للتجديد',
  ]) : super(code: 'SUBSCRIPTION_EXPIRED');
}
