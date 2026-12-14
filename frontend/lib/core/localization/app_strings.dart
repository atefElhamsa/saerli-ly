/// ملف النصوص والتوطين المركزي — اللغة العربية فقط (ليبيا)
abstract final class AppStrings {
  // Brand & General
  static const String appName = 'سعرلي LY';
  static const String appEnglishName = 'Saerli LY';
  static const String currency = 'د.ل';
  static const String kmUnit = 'كم';
  static const String loading = 'جاري التحميل...';
  static const String retry = 'إعادة المحاولة';
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String confirm = 'تأكيد';
  static const String delete = 'حذف';
  static const String edit = 'تعديل';
  static const String search = 'بحث';
  static const String close = 'إغلاق';
  static const String back = 'رجوع';
  static const String next = 'التالي';
  static const String skip = 'تخطي';
  static const String startNow = 'ابدأ الآن';
  static const String all = 'الكل';
  static const String ok = 'حسناً';
  static const String feedbackSuccessTitle = 'تم بنجاح';
  static const String feedbackErrorTitle = 'حدث خطأ';
  static const String feedbackWarningTitle = 'تنبيه';

  // Splash & Onboarding
  static const String splashTagline = 'قارن أسعار المواد الغذائية في ليبيا';
  static const String onboardingTitle1 = 'قارن الأسعار بسهولة';
  static const String onboardingDesc1 =
      'ابحث عن أي منتج غذائي واعرف أرخص سعر متوفر في منطقتك فورياً.';
  static const String onboardingTitle2 = 'اعرف المسافة للمتجر';
  static const String onboardingDesc2 =
      'شاهد المسافة بينك وبين المتجر وتوجه إليه مباشرة عبر الخريطة.';
  static const String onboardingTitle3 = 'فرصة لأصحاب المتاجر';
  static const String onboardingDesc3 =
      'أضف منتجات متجرك وأسعارها وتواريخ صلاحيتها لتصل لآلاف المواطنين.';

  // Auth & Validation
  static const String loginTitle = 'تسجيل الدخول';
  static const String loginSubtitle = 'مرحباً بك مجدداً في سعرلي LY';
  static const String registerTitle = 'إنشاء حساب جديد';
  static const String registerSubtitle =
      'سجل الآن للبحث عن أرخص الأسعار أو عرض منتجات متجرك';
  static const String fullName = 'الاسم الكامل';
  static const String phoneNumber = 'رقم الهاتف';
  static const String phoneHint = '09XXXXXXXX';
  static const String password = 'كلمة المرور';
  static const String otpCode = 'رمز التحقق (OTP)';
  static const String sendOtp = 'إرسال رمز التحقق';
  static const String noAccountQuestion = 'ليس لديك حساب؟';
  static const String createNewAccount = 'إنشاء حساب جديد';
  static const String haveAccountQuestion = 'لديك حساب بالفعل؟';
  static const String logout = 'تسجيل الخروج';
  static const String logoutConfirm = 'هل تريد تسجيل الخروج من حسابك؟';
  static const String deleteAccount = 'حذف الحساب نهائياً';
  static const String deleteAccountWarning =
      'سيتم حذف حسابك وجميع بياناتك نهائياً ولا يمكن التراجع عن هذا الإجراء.';
  static const String deleteAccountConfirm = 'نعم، احذف حسابي';

  static const String errRequiredField = 'هذا الحقل مطلوب';
  static const String errInvalidPhone =
      'يرجى إدخال رقم هاتف ليبي صحيح (مثال: 0912345678)';
  static const String errShortPassword =
      'يجب أن تكون كلمة المرور 6 أحرف على الأقل';
  static const String errShortName = 'يجب أن لا يقل الاسم عن حرفين';
  static const String errInvalidPrice = 'يرجى إدخال سعر صحيح أكبر من صفر';
  static const String errNetwork =
      'تعذر الاتصال بالخادم، يرجى التحقق من اتصال الإنترنت';
  static const String errUnexpected = 'حدث خطأ غير متوقع، يرجى المحاولة لاحقاً';

  // Role Selection
  static const String chooseRoleTitle = 'اختر نوع حسابك';
  static const String chooseRoleSubtitle =
      'يمكنك تحديد دورك مرة واحدة فقط بعد التسجيل';
  static const String roleCitizenTitle = 'مواطن: أبحث عن أرخص الأسعار';
  static const String roleCitizenDesc =
      'قارن أسعار السلع الغذائية وتعرف على أقرب المتاجر إليك';
  static const String roleMerchantTitle = 'تاجر: أعرض منتجاتي';
  static const String roleMerchantDesc =
      'أدر منتجات متجرك وأسعارها واعرضها للمتسوقين في مدينتك';
  static const String confirmRole = 'متابعة';

  // Shop Setup & Profile
  static const String shopSetupTitle = 'إعداد بيانات المتجر';
  static const String shopEditTitle = 'تعديل بيانات المتجر';
  static const String shopSetupSubtitle =
      'أدخل معلومات متجرك وحدد موقعه على الخريطة ليتمكن المواطنون من الوصول إليك';
  static const String shopName = 'اسم المتجر';
  static const String city = 'المدينة';
  static const String address = 'العنوان التفصيلي';
  static const String pickLocationOnMap = 'تحديد موقع المتجر على الخريطة';
  static const String locationPicked = 'تم تحديد الموقع بنجاح';
  static const String useCurrentLocation = 'استخدام موقعي الحالي';
  static const String errPickLocation = 'يرجى تحديد موقع المتجر على الخريطة';
  static const String shopSavedSuccess = 'تم حفظ بيانات المتجر بنجاح';

  // Citizen Home & Search
  static const String citizenHomeTitle = 'ابحث عن أرخص الأسعار';
  static const String searchHint = 'ابحث عن منتج (مثال: زيت، أرز، حليب...)';
  static const String categoriesTitle = 'التصنيفات الغذائية';
  static const String recentSearches = 'عمليات البحث الأخيرة';
  static const String clearRecent = 'مسح السجل';
  static const String cheapestOffers = 'أرخص العروض المتوفرة';
  static const String sortCheapest = 'الأرخص أولاً';
  static const String sortNearest = 'الأقرب أولاً';
  static const String sortHighest = 'الأعلى سعراً';
  static const String filterDistance = 'تصفية حسب المسافة';
  static const String withinKm = 'خلال';
  static const String anyDistance = 'كل المسافات';
  static const String offlineCacheNotice =
      'تم عرض آخر نتائج محفوظة (وضع عدم الاتصال)';
  static const String noProductsFound = 'لا توجد منتجات مطابقة لبحثك حالياً';
  static const String noProductsSub =
      'جرّب تغيير كلمة البحث أو توسيع نطاق المسافة';
  static const String expiryPrefix = 'الصلاحية:';
  static const String unitPrefix = 'الوحدة:';

  // Location Permission
  static const String locationPromptTitle = 'تحديد موقعك لحساب المسافة';
  static const String locationPromptBody =
      'نحتاج إلى إذن الوصول لموقعك لنعرض لك المسافة بينك وبين كل متجر بدقة. يمكنك المتابعة بدون تفعيل الموقع في أي وقت.';
  static const String allowLocation = 'السماح بالموقع';
  static const String continueWithoutLocation = 'المتابعة بدون موقع';
  static const String locationUnavailable = 'المسافة غير محددة';

  // Product Details
  static const String productDetails = 'تفاصيل المنتج';
  static const String shopInfo = 'معلومات المتجر';
  static const String getDirections = 'الاتجاهات عبر الخريطة';
  static const String categoryLabel = 'التصنيف';
  static const String descriptionLabel = 'الوصف';
  static const String openMapFailed = 'تعذر فتح تطبيق الخرائط';

  // Merchant Dashboard & Products
  static const String merchantDashboard = 'لوحة تحكم التاجر';
  static const String subscriptionStatus = 'حالة الاشتراك';
  static const String subscriptionActive = 'الاشتراك مفعل';
  static const String subscriptionExpired = 'الاشتراك منتهي';
  static const String daysLeftLabel = 'الأيام المتبقية';
  static const String dayUnit = 'يوم';
  static const String productsCountLabel = 'عدد المنتجات';
  static const String addProduct = 'إضافة منتج جديد';
  static const String editProduct = 'تعديل المنتج';
  static const String myProducts = 'منتجاتي';
  static const String searchMyProducts = 'ابحث في منتجاتك...';
  static const String expiredBadge = 'منتهي الصلاحية';
  static const String productName = 'اسم المنتج';
  static const String productPrice = 'السعر (د.ل)';
  static const String productUnit = 'الوحدة';
  static const String productCategory = 'التصنيف';
  static const String productExpiry = 'تاريخ انتهاء الصلاحية';
  static const String productDescription = 'وصف مختصر (بحد أقصى 150 حرفاً)';
  static const String productImage = 'صورة المنتج';
  static const String pickFromGallery = 'اختيار من المعرض';
  static const String takePhoto = 'التقاط صورة';
  static const String productSaved = 'تم حفظ المنتج بنجاح';
  static const String productDeleted = 'تم حذف المنتج بنجاح';
  static const String deleteProductConfirm = 'هل أنت متأكد من حذف هذا المنتج؟';
  static const String noMerchantProducts = 'لم تقم بإضافة أي منتجات بعد';
  static const String noMerchantProductsSub =
      'اضغط على "إضافة منتج جديد" لبدء عرض أسعارك للمواطنين';

  // Merchant Blocked State (App Store compliant neutral wording)
  static const String merchantBlockedTitle =
      'اشتراكك منتهي، تواصل مع الإدارة للتجديد';
  static const String merchantBlockedDesc =
      'تم إخفاء منتجات متجرك عن المواطنين ولا يمكنك إضافة منتجات جديدة حتى يتم تفعيل حسابك من قبل الإدارة.';
  static const String contactAdminWhatsApp = 'تواصل عبر واتساب';
  static const String contactAdminPhone = 'اتصال هاتفي بالإدارة';

  // Profile, Legal & Settings
  static const String profileAndSettings = 'الحساب والإعدادات';
  static const String privacyPolicy = 'سياسة الخصوصية';
  static const String termsOfUse = 'شروط الاستخدام';
  static const String privacyPolicyContent =
      'يحترم تطبيق سعرلي LY خصوصية مستخدميه. نستخدم رقم الهاتف لإنشاء الحساب وتوثيقه، ونستخدم الموقع الجغرافي (بموافقتك فقط) لحساب المسافة بين المواطن والمتاجر القريبة. لا نشارك بياناتك الشخصية مع أطراف ثالثة لأغراض تسويقية، ويمكنك حذف حسابك وجميع بياناتك في أي وقت من داخل التطبيق.';
  static const String termsOfUseContent =
      'تطبيق سعرلي LY منصة لمقارنة أسعار المواد الغذائية في السوق الليبي. يلتزم التجار بإدخال أسعار حقيقية وتواريخ صلاحية دقيقة، وتتحمل المتاجر مسؤولية صحة البيانات المعروضة. يحق للإدارة تعطيل أي حساب تاجر يخالف شروط الجودة أو انتهت فترة تفعيله.';

  // Admin Panel (Web)
  static const String adminPanelTitle = 'لوحة إدارة سعرلي LY';
  static const String adminLoginSubtitle = 'تسجيل دخول المشرف';
  static const String adminDashboard = 'الإحصائيات العامة';
  static const String adminMerchants = 'إدارة التجار';
  static const String adminCategories = 'إدارة التصنيفات';
  static const String statTotalMerchants = 'إجمالي التجار';
  static const String statActiveMerchants = 'التجار المفعلون';
  static const String statExpiringSoon = 'تنتهي خلال 7 أيام';
  static const String statTotalProducts = 'إجمالي المنتجات';
  static const String statTotalCitizens = 'إجمالي المواطنين';
  static const String filterAll = 'الكل';
  static const String filterActive = 'مفعل';
  static const String filterExpired = 'منتهي';
  static const String activateMerchant = 'تفعيل الاشتراك';
  static const String renewMerchant = 'تجديد الاشتراك';
  static const String deactivateMerchant = 'تعطيل الاشتراك';
  static const String subscriptionHistory = 'سجل الاشتراكات';
  static const String daysCount = 'عدد الأيام';
  static const String activationNote = 'ملاحظة (اختياري)';
  static const String addCategory = 'إضافة تصنيف';
  static const String editCategory = 'تعديل التصنيف';
  static const String categoryName = 'اسم التصنيف';
  static const String merchantActivatedSuccess = 'تم تفعيل اشتراك التاجر بنجاح';
  static const String merchantDeactivatedSuccess = 'تم تعطيل التاجر بنجاح';
  static const String noSubscriptionHistory = 'لا يوجد سجل تفعيلات سابقة';
}
