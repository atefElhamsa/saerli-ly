export class AppError extends Error {
  public readonly statusCode: number;
  public readonly code: string;
  public readonly details?: unknown;

  constructor(
    statusCode: number,
    code: string,
    message: string,
    details?: unknown
  ) {
    super(message);
    this.statusCode = statusCode;
    this.code = code;
    this.details = details;
    Object.setPrototypeOf(this, AppError.prototype);
  }
}

export const Errors = {
  badRequest: (message: string, details?: unknown) =>
    new AppError(400, 'BAD_REQUEST', message, details),
  unauthorized: (message = 'يرجى تسجيل الدخول للمتابعة') =>
    new AppError(401, 'UNAUTHORIZED', message),
  forbidden: (message = 'ليس لديك صلاحية للقيام بهذا الإجراء') =>
    new AppError(403, 'FORBIDDEN', message),
  subscriptionExpired: (
    message = 'اشتراكك منتهي، تواصل مع الإدارة للتجديد'
  ) => new AppError(403, 'SUBSCRIPTION_EXPIRED', message),
  notFound: (message = 'العنصر المطلوب غير موجود') =>
    new AppError(404, 'NOT_FOUND', message),
  conflict: (message: string) => new AppError(409, 'CONFLICT', message),
  validation: (details: unknown, message = 'يرجى التحقق من البيانات المدخلة') =>
    new AppError(422, 'VALIDATION_ERROR', message, details),
  tooManyRequests: (
    message = 'تم إرسال طلبات كثيرة جداً، يرجى المحاولة لاحقاً'
  ) => new AppError(429, 'RATE_LIMIT_EXCEEDED', message),
  internal: (message = 'حدث خطأ غير متوقع في الخادم') =>
    new AppError(500, 'INTERNAL_ERROR', message),
};
