# توثيق مشروع Repairo — تطبيق المستخدم (User App)

> **الإصدار:** 1.0.0+1 (`repairo_app_new`)  
> **المنصة:** Flutter (Dart SDK ^3.9.2)  
> **اللغة الافتراضية للواجهة:** العربية (RTL)  
> **آخر تحديث للتوثيق:** مايو 2026

---

## 1. نظرة عامة على المشروع وبنية النظام

### 1.1 الغرض الأساسي

**Repairo User** هو تطبيق جوال موجّه للعملاء (المستخدم النهائي) ضمن منظومة خدمات الصيانة والإصلاح المنزلية. يتيح للمستخدم:

- تسجيل الدخول عبر رقم الهاتف ورمز OTP.
- استعراض فئات الخدمات والخدمات الفرعية والعناصر.
- حجز طلبات خدمة (مع مهني محدد أو تعيين آلي من النظام).
- متابعة الطلبات، الدردشة مع المهني، دفع الفواتير، وإدارة المحفظة والعناوين.

يتصل التطبيق بـ **واجهة برمجة تطبيقات REST** على خادم Laravel (أو ما يماثله) عبر `AppConstants.baseUrl`، مع دعم إشعارات **Firebase Cloud Messaging (FCM)** وتحديثات المحادثة عبر **Pusher**.

### 1.2 البنية المعمارية (Clean Architecture — عملية)

```
┌─────────────────────────────────────────────────────────────┐
│                    presentation/                             │
│   screens · widgets · التنقل (GetX + MaterialPageRoute)     │
├─────────────────────────────────────────────────────────────┤
│                    business_logic/                           │
│   Cubits (flutter_bloc) — حالة الواجهة والأحداث              │
├─────────────────────────────────────────────────────────────┤
│                    data/                                     │
│   models · repository · web_services (http)                  │
├─────────────────────────────────────────────────────────────┤
│                    core/                                     │
│   constants · services · config · bootstrap                  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    REST API (Bearer Token)
                    Firebase (FCM + Core)
                    Pusher (قنوات الدردشة)
```

| الطبقة | المسار | المسؤولية |
|--------|--------|-----------|
| العرض | `lib/presentation/` | 40 شاشة، ويدجات مخصصة، واجهة عربية RTL |
| منطق الأعمال | `lib/business_logic/` | 27+ Cubit مع حالات (states) منفصلة |
| البيانات | `lib/data/` | نماذج JSON، مستودعات، طبقة HTTP |
| البنية التحتية | `lib/core/` | ثوابت، تخزين التوكن، Firebase، Pusher، اختيار الملفات |

### 1.3 التقنيات الرئيسية

| التقنية | الاستخدام |
|---------|-----------|
| **flutter_bloc** | إدارة الحالة (Cubit/Bloc) |
| **GetX** | التنقل (`Get.to`, `Get.toNamed`, `GetMaterialApp`) |
| **http** | جميع طلبات API (بدون استخدام `dio` رغم وجوده في `pubspec`) |
| **SharedPreferences** | `auth_token`, `fcm`, `user_name`, موقع المستخدم |
| **Firebase Core + Messaging** | إشعارات الدفع وتهيئة غير متزامنة عبر `firebase_bootstrap` |
| **Pusher Channels** | أحداث الدردشة الفورية (`chat.{roomId}`) |
| **flutter_map + OpenStreetMap** | خريطة المهنيين/الموقع |
| **location** | تحديد موقع GPS للمستخدم |
| **flutter_screenutil** | تكييف الأبعاد (تصميم 375×812) |
| **خط Cairo** | واجهة عربية |

### 1.4 نقطة النهاية والإعدادات

```dart
// lib/core/constants/app_constants.dart
static const baseaddress = '192.168.1.109';
static const baseUrl = 'http://$baseaddress:8000/api';
```

> **ملاحظة تشغيلية:** العنوان الحالي مخصّص للتطوير المحلي (LAN). يوجد عنوان إنتاج معلّق (`repairo.icu`) ومفاتيح Google/Firebase بقيم placeholder.

---

## 2. مخطط سير العمل وخط سير المشروع

### 2.1 تدفق البيانات والمصادقة

1. **الإقلاع:** `main()` → `startFirebaseBootstrap()` (تهيئة Firebase وFCM دون حجب الواجهة) → `GetMaterialApp` مع `initialRoute: 'login'`.
2. **تسجيل الدخول:** المستخدم يدخل رقم الهاتف (`IntlPhoneField`) → `POST /user/authentication/login` → الانتقال لشاشة **التحقق OTP**.
3. **التحقق:** إدخال الرمز → `verifyNumber` مع `fcm` من SharedPreferences → حفظ `auth_token` عبر `AuthTokenStorage` → `Get.offAllNamed('mainscreen')`.
4. **الطلبات اللاحقة:** كل `web_service` يقرأ `Bearer` من `SharedPreferences`.

**مسار التطوير (معطّل افتراضياً):** `enableDevOtpBypass = false` — عند تفعيله يُستخدم توكن وهمي ولن تعمل طلبات API الحقيقية.

### 2.2 تدفق حجز الخدمة (مساران)

**أ) مسار التعيين الآلي (بدون مهني مسبق):**

الرئيسية → شجرة الفئات → فئة فرعية → عناصر/خدمات → سلة (`Cart`) → **جدولة** (`SchedulePage`) → اختيار «تعيين آلي» → **إنشاء الطلب** (`CreateRequestScreen`) → انتظار مهني (حوار + مؤقت 2 دقيقة) → إشعار FCM عند القبول.

**ب) مسار مهني محدد:**

المهنيون (`FilterScreen`) أو نتائج البحث → **بيانات المهني** (`TechDataPage`) → خدماته (`ProvidedServicesScreen`) → جدولة → إنشاء طلب مع `technician_account_id`.

### 2.3 تدفق ما بعد الحجز

قائمة **الحجوزات** → **تفاصيل الطلب** → (حسب الحالة) دردشة، فاتورة، دفع، إلغاء، تقييم، إبلاغ.

### 2.4 مخطط التنقل بين الشاشات (Mermaid)

```mermaid
graph TD
    A[تشغيل التطبيق] --> B[تسجيل الدخول LoginScreen]
    B --> C[تحقق OTP Verification]
    C --> D[الشاشة الرئيسية MainScreen]

    D --> D1[الرئيسية HomeScreen]
    D --> D2[المهنيون FilterScreen]
    D --> D3[الحجوزات UserRequests]
    D --> D4[الخريطة MapScreen]
    D --> D5[حسابي ProfileScreen]

    D1 --> E1[شجرة الفئات / Allcategories]
    D1 --> E2[بحث SearchScreen]
    E1 --> F1[فئات فرعية Subcategories]
    F1 --> F2[عناصر ItemsScreen]
    F2 --> F3[خدمات ServicesScreen]
    F3 --> G[جدولة SchedulePage]
    G --> H[إنشاء طلب CreateRequestScreen]
    H --> D3

    D2 --> I[بيانات مهني TechDataPage]
    I --> J[خدمات المهني ProvidedServicesScreen]
    J --> G

    D3 --> K[تفاصيل طلب RequestDetailsScreen]
    K --> L[دردشة ChattingScreen]
    K --> M[فاتورة InvoiceDetails]
    K --> N[تقييم ServiceRatingScreen]
    K --> O[إلغاء CancellationReasons]
    K --> P[إبلاغ ReportScreen]

    D5 --> Q1[تعديل الملف EditProfile]
    D5 --> Q2[محفظة WalletPage]
    D5 --> Q3[عناوين UserLocationsScreen]
    D5 --> Q4[كوبونات CouponsPage]
    D5 --> Q5[بنوك BanksScreen]
    Q2 --> R1[شحن FillWallet]
    Q2 --> R2[طلبات شحن AllWalletRequests]
    Q5 --> S[بيانات بنك BankDataScreen]

    D5 --> B
```

### 2.5 مخطط ASCII مبسّط (التبويب السفلي)

```
┌──────────┬──────────┬──────────┬──────────┬──────────┐
│ الرئيسية │ المهنيون │ الحجوزات │  الخريطة │  حسابي   │
└────┬─────┴────┬─────┴────┬─────┴────┬─────┴────┬─────┘
     │          │          │          │          │
  HomeScreen FilterScreen UserRequests MapScreen ProfileScreen
```

---

## 3. الميزات المحققة والمفعلة بالكامل

### 3.1 المصادقة والجلسة (Auth)

| الميزة | التفاصيل |
|--------|----------|
| تسجيل الدخول بالهاتف | `LoginCubit` + `AuthWebService` → `POST .../authentication/login` مع `type_message: sms` |
| شاشة OTP | `Verification` مع مؤقت 60 ثانية، حقول `flutter_otp_text_field`، Lottie |
| التحقق من الرمز | `VerificationCubit.verify` → حفظ التوكن والاسم → الانتقال للرئيسية |
| تخزين الجلسة | `AuthTokenStorage` (`auth_token`, `user_name`) |
| تسجيل الخروج | `POST .../authentication/logout` من شاشة الملف الشخصي |
| تخطي OTP للتطوير | `devOtpCode = '0000'` (يتطلب تفعيل `enableDevOtpBypass` وتعاون الـ backend) |
| حقل هاتف دولي | `intl_phone_field` + `country_code_picker` في نموذج الدخول |

### 3.2 الشاشة الرئيسية والاكتشاف (Core / Home)

| الميزة | التفاصيل |
|--------|----------|
| بانرات ديناميكية | `HomeCubit.getBannerImages` + `PageView` + `smooth_page_indicator` |
| شجرة الفئات | `CategoriesTreeCubit` → عرض هرمي للفئات من API |
| عرض الفئات الكاملة | `Allcategories` + `AllcategoriesCubit` |
| الفئات الفرعية | `Subcategories` + `SubCategoryCubit` |
| شاشة العناصر | `ItemsScreen` + `Items` repository |
| شاشة الخدمات | `ServicesScreen` مع فيديو (`video_player`)، سلة، بحث داخلي، `scrollable_positioned_list` |
| سلة التسوق | `Cart` في `service_model.dart` — إضافة/حذف/كميات، `cart_item_widget` |
| تلميحات بحث متحركة | دوران نصوص «صيانة، تنظيف، دهان» |
| شريط بحث | فتح `SearchScreen` داخل `Navigator.push` من الرئيسية |
| Shimmer للتحميل | حالات التحميل في عدة شاشات |
| عرض اسم المستخدم والموقع | من `SharedPreferences` (`user_name`, `user_current_location`) |
| استبدال عناوين الصور المحلية | `127.0.0.1` → `AppConstants.baseaddress` للصور القادمة من السيرفر |

### 3.3 المهنيون والبحث (Technicians / Search)

| الميزة | التفاصيل |
|--------|----------|
| قائمة كل المهنيين | تبويب «المهنيون» = `FilterScreen` (`providers.dart`) |
| فلترة بالفئة | Dropdown مرتبط بـ `AllcategoriesCubit` |
| فلترة بالتقييم | `flutter_rating_stars` / منزلق تقييم |
| بحث بالكلمة | فلترة محلية على قائمة المهنيين |
| بيانات المهني | `TechDataPage` — معرض أعمال، تقييم، خدمات |
| تفاصيل عمل سابق | `WorkDetailsPage` (`tech_prevwork_details.dart`) |
| مزودو خدمة لخدمة معينة | `FilteredTechniciansScreen` (`servicesProviders.dart`) |
| بحث الخدمات | `SearchScreen` — خدمات، مهنيون، مزودون |
| نتائج بحث منفصلة | `SearchedServices`, `SearchedTechnisians` |

### 3.4 الحجز وإنشاء الطلب (Orders)

| الميزة | التفاصيل |
|--------|----------|
| جدولة الموعد | `SchedulePage` — Syncfusion DatePicker، TimePickerSpinner، خيار مهني/تعيين آلي |
| إنشاء طلب | `CreateRequestScreen` + `CreatingOrderCubit` — موقع، وصف، صور متعددة (`MultipartRequest`) |
| خدمات مهني محدد | `ProvidedServicesScreen` + `ProvidedServicesCubit` |
| رفع صور الطلب | `image_picker` متعدد + رفع عبر `CreatingOrderWebservice` |
| حوار نجاح الطلب | للمهني المحدد → انتقال مباشر؛ للتعيين الآلي → حوار «جاري البحث» |
| مؤقت عدم إيجاد مهني | `Future.delayed(2 minutes)` مع Snackbar |
| قائمة طلبات المستخدم | `UserRequests` + `UserRequestsCubit` — تبويبات/فلترة حسب الحالة |
| تفاصيل الطلب | `RequestDetailsScreen` — سجل الحالة (`bookingHistory`)، أزرار حسب الحالة |
| إلغاء الطلب | `CancellationReasons` + `CancelOrderCubit` |
| أسباب الإلغاء | شاشة مخصصة مع API |

### 3.5 الفواتير والدفع (Billing)

| الميزة | التفاصيل |
|--------|----------|
| عرض الفاتورة | `InvoiceCubit` + `InvoiceDetails` |
| دفع الفاتورة | `PayInvoiceCubit` + `PayInvoiceWebservices` |

### 3.6 الدردشة والتواصل (Chat / Real-time)

| الميزة | التفاصيل |
|--------|----------|
| فتح محادثة الطلب | من تفاصيل الطلب → `ChattingScreen` + `ChatCubit.showChat` |
| إرسال نص | `ChatCubit.sendmessage` + تحديث محلي فوري للقائمة |
| إرسال صورة | اختيار من المعرض + رفع عبر API |
| Pusher حي | `PusherConfig` — اشتراك `chat.{chatId}`، معالجة حدث `chat` |
| فقاعات رسائل RTL | `MessageBubble` مع تمييز المرسل |
| ويدجات رسائل متقدمة (كود) | `sender_message_item_widget`, `reciever_message_item_widget`, `audio_message`, `audio_player` |

### 3.7 الملف الشخصي والمحفظة (Profile / Wallet)

| الميزة | التفاصيل |
|--------|----------|
| عرض الملف | `ProfileScreen` + `ProfileCubit.getUserData` |
| تعديل الملف | `EditProfileScreen` — اسم، عنوان، صورة (`image_picker`) |
| المحفظة | `WalletPage` — رصيد من بيانات المستخدم |
| شحن المحفظة | `FillWallet` + `WalletTopupCubit` |
| طلبات الشحن | `AllWalletRequestsScreen` + تفاصيل/تعديل (`walet_request_details`, `edit_wallet_request`) |
| البنوك المتاحة | `BanksScreen` + `BankDataScreen` |
| الكوبونات | `CouponsPage` + `CopounsCubit` |
| العناوين | `UserLocationsScreen` + `UserLocationsCubit` — إضافة/تعديل مواقع |
| تقييم الخدمة | `ServiceRatingScreen` → `POST /user/review` |
| الإبلاغ عن مهني/طلب | `ReportScreen` → `POST /user/report` |

### 3.8 الخريطة والموقع (Map / Location)

| الميزة | التفاصيل |
|--------|----------|
| خريطة OSM | `flutter_map` + بلاط OpenStreetMap |
| طلب صلاحيات GPS | `location` package في `MapScreen` |
| لوحة سفلية قابلة للسحب | `DraggableScrollableController` لعرض محتوى إضافي |

### 3.9 الإشعارات (Notifications)

| الميزة | التفاصيل |
|--------|----------|
| تهيئة Firebase غير متزامنة | `firebase_bootstrap.dart` |
| FCM Token | حفظ في `SharedPreferences` مفتاح `fcm` |
| إشعارات محلية | `LocalNotifications` للمقدمة والخلفية |
| قبول مهني | معالجة `technician_accept` في `FirebaseApi` |

### 3.10 واجهة المستخدم والأصول (UI)

| الميزة | التفاصيل |
|--------|----------|
| دعم RTL | `Directionality(textDirection: TextDirection.rtl)` في الشاشات الرئيسية |
| خط Cairo | مضمّن في `pubspec` |
| أصول متنوعة | PNG, SVG, JPG, GIF, Lottie, فيديوهات |
| شاشة بداية أصلية | `flutter_native_splash` |
| أيقونة التطبيق | `flutter_launcher_icons` |
| تبويب سفلي مخصص | `google_nav_bar` (GNav) بخمس تبويبات عربية |
| `cached_network_image` | تحميل صور الشبكة مع placeholder |
| أزرار وحقول مخصصة | `custom_elevated_button`, `custom_text_form_field`, `app_text_form_field_widget` |
| مؤشرات تحميل | Shimmer, `CircularProgressIndicator`, حوارات GetX |

### 3.11 طبقة البيانات (Data Layer — مكتملة في الكود)

**مستودعات وخدمات ويب نشطة** (أمثلة):

- `home`, `categories`, `categories_tree`, `subcategories`, `services`, `Items`
- `technicians`, `technician_data`, `provided_services`
- `login`, `verification`, `profile`, `user_requests`, `request_details`
- `creating_order`, `cancel_order`, `invoice`, `pay_invoice`
- `chat`, `wallet_topup`, `wallet_request_edit`, `all_wallet_requests`
- `banks`, `bank_data`, `user_copuns`, `all_locations`

**نماذج بيانات:** أكثر من 25 نموذج (`user_model`, `request_details_model`, `chatting_model`, `invoice_model`, …).

### 3.12 Cubits المفعّلة (Business Logic)

`LoginCubit`, `VerificationCubit`, `HomeCubit`, `AllcategoriesCubit`, `CategoriesTreeCubit`, `SubCategoryCubit`, `ServiceCubit`, `ServicesCubit`, `AlltechnisianCubit`, `TechDataCubit`, `ProvidedServicesCubit`, `CreatingOrderCubit`, `UserRequestsCubit`, `RequestDetailsCubit`, `CancelOrderCubit`, `InvoiceCubit`, `PayInvoiceCubit`, `ChatCubit`, `ProfileCubit`, `UserLocationsCubit`, `CopounsCubit`, `AllbanksCubit`, `BankDataCubit`, `WalletTopupCubit`, `WalletRequestEditCubit`, `AllWalletRequestsCubit`.

---

## 4. الميزات غير المكتملة، المعطلة، أو التي تحتوي على مشاكل

### 4.1 معطّلة بالكامل أو مُعلّقة في الكود

| الميزة | الحالة | الدليل |
|--------|--------|--------|
| **شاشة الخدمات المقترحة** | معطّلة بالكامل | ملف `suggested_services_screen.dart` بالكامل داخل تعليقات `//` |
| **تبويب البحث في الشريط السفلي** | معطّل | `main_screen.dart`: `SearchScreen` معلّق؛ البحث متاح فقط من الرئيسية |
| **تسجيل حساب جديد (Signup)** | غير مكتمل | `SignupCubit.signup` يستخدم `Future.delayed` فقط؛ استدعاء API معلّق؛ لا مسار في `AppRouter` |
| **فحص الاتصال بالإنترنت** | معطّل | `network_checking_service.dart` و`flutter_offline` معلّقان في `pubspec` |
| **خدمة Pusher القديمة** | مستبدلة/معطّلة | `chat_service.dart` (pusher_client) معلّق بالكامل |
| **تعقب الموقع في MainScreen** | معطّل | كود `getLocation()` في `main_screen` معلّق |
| **علامات الخريطة للمهنيين** | معطّلة | `MarkerLayer` في `map.dart` داخل تعليق |
| **مسارات Router** | غير مسجّلة | `editprofile`, `map`, `verification`, `profile` معلّقة في `app_router.dart` |
| **ربط FCM بشاشة إنشاء الطلب** | معطّل | `FirebaseApi.onTechnicianAccepted` في `creating_order.dart` معلّق |
| **حذف طلب خدمة** | API موجود بدون UI | `DeleteServicerequestWebservice` — لا Cubit ولا شاشة تستدعيه |
| **ويدجت محادثة متقدم** | غير موصول | `MessagesListWidget` + `SendMessageWidget` (صوت/ملفات) غير مستخدمين في `ChattingScreen` النشط |

### 4.2 نصف مكتملة أو واجهة فقط

| الميزة | المشكلة |
|--------|---------|
| **الوضع الليلي** | `Switch` في الملف الشخصي يغيّر متغيراً محلياً فقط — لا `ThemeMode` ولا `Get.changeTheme` |
| **لغة التطبيق** | عنصر قائمة «لغة التطبيق» بدون `onTap` |
| **التفضيلات** | بدون معالج نقر |
| **قم بتقييمنا** | بدون رابط متجر أو `url_launcher` |
| **الشروط والأحكام / فريق الدعم** | عناصر قائمة بدون شاشات |
| **مسح QR وشحن المحفظة** | زر «مسح وشحن» في `WalletPage` — `onTap` فارغ |
| **ورقة اختيار الموقع في الرئيسية** | `onTap: () {}` فارغ في `home_screen` |
| **مكالمات في الدردشة** | أزرار اتصال/فيديو في النسخة القديمة المعلّقة فقط |
| **تسجيل صوتي في الدردشة النشطة** | `AudioRecorderWidget` موجود لكن غير مدمج في `ChattingScreen` الحالي |
| **مصادقة قنوات Pusher** | `authEndpoint` و`onAuthorizer` معلّقان — قد تفشل القنوات الخاصة على الإنتاج |
| **حالة «متصل الآن»** | نص ثابت في شريط الدردشة — ليست من Socket/Presence |

### 4.3 تبعيات غير مستخدمة (Dead Dependencies)

| الحزمة | ملاحظة |
|--------|--------|
| `dio` | مذكورة في `pubspec` — لا استخدام في `lib/` |
| `firebase_auth` | لا استخدام — المصادقة عبر API الخلفي فقط |
| `cloud_firestore` | لا استخدام |
| `geoflutterfire_plus` | لا استخدام |
| `google_places_flutter` | لا استخدام (رغم `googleMapsApiKey` placeholder) |
| `geolocator` | معلّق في `pubspec`؛ يُستخدم `location` بدلاً منه |
| `convex_bottom_bar`, `persistent_bottom_nav_bar` | غير مستخدمة في التنقل الحالي |

### 4.4 أخطاء محتملة / ديون تقنية

| المشكلة | التأثير |
|---------|---------|
| **تكرار `BlocProvider<HomeCubit>`** | في مسار `mainscreen` داخل `app_router.dart` — مزوّدان مكرران لنفس النوع |
| **عنوان API محلي ثابت** | فشل التطبيق خارج شبكة `192.168.1.109` |
| **مفاتيح API وهمية** | `YOUR_GOOGLE_MAPS_API_KEY`, `YOUR_FIREBASE_SERVER_KEY` |
| **أسرار Pusher في الكود** | `API_KEY`, `SECRET` مكشوفة في `pusher_config.dart` |
| **ملف `testt.dart`** | شاشة تجريبية لـ DraggableSheet — ليست جزءاً من التطبيق |
| **رسائل debug في الإنتاج** | `print("iiiiiiiiiiiiii")` وغيرها في `profile.dart` |
| **تسجيل خروج جزئي** | لا يمسح `SharedPreferences` بالكامل بعد الخروج |
| **تعارض تعيين آلي + FCM** | البحث عن مهني يعتمد على مؤقت 2 دقائق إذا لم يصل إشعار `technician_accept` |
| **عرض صور الدردشة المحلية** | المسار المحلي يُضاف كـ `content` — قد لا يعرض كصورة في `MessageBubble` (يتوقع `http`) |
| **إصدار معروض ثابت** | «version 1.45(3)» في الملف الشخصي لا يطابق `1.0.0+1` في `pubspec` |

---

## 5. نصائح إصلاحية ومفاهيمية

### 5.1 إصلاح الميزات المعطّلة (أولويات مقترحة)

1. **إكمال التسجيل (Signup)**  
   - إلغاء `Future.delayed` في `SignupCubit`.  
   - تفعيل `signupRepository.signup`.  
   - إضافة مسار `signup` في `AppRouter` ورابط من `LoginForm`.

2. **توحيد الدردشة**  
   - دمج `ChattingScreen` مع `MessagesListWidget` / `SendMessageWidget` لدعم الصوت والملفات.  
   - تفعيل `onAuthorizer` في `PusherConfig` مع `broadcasting/auth` على الـ backend.  
   - توحيد عرض الصور (مسار محلي vs URL من السيرفر).

3. **ربط الإشعارات بإنشاء الطلب**  
   - إعادة تفعيل `FirebaseApi.onTechnicianAccepted` في `CreateRequestScreen`.  
   - أو الاعتماد على Pusher/WebSocket لحدث `technician_accept` بدل المؤقت فقط.

4. **شاشة الخدمات المقترحة**  
   - إما حذف الملف المعلّق أو إعادة تفعيله في مسار السلة قبل `SchedulePage` لزيادة الإيرادات.

5. **حذف الطلب**  
   - إنشاء `DeleteRequestCubit` وربطه بزر في `RequestDetailsScreen` للحالات المسموح بها.

### 5.2 إدارة الحالة (State Management)

| التوصية | السبب |
|---------|--------|
| **توحيد التنقل** | الجمع بين `GetX` و`Navigator` و`onGenerateRoute` يسبب تعقيداً — يُفضّل `go_router` أو GetX بالكامل مع جدول مسارات واحد |
| **حقن التبعيات** | استخدام `get_it` أو `provider` لتوفير Repositories/Cubits بدل إنشائها داخل كل `Get.to` |
| **تجنب تكرار Cubits** | إزالة الـ `HomeCubit` المكرر في `app_router`؛ استخدام `BlocProvider.value` عند الحاجة |
| **فصل حالة الشبكة** | Cubit عام `ConnectivityCubit` بدل تعليق `NetworkCheckingService` |

### 5.3 Clean Architecture

```
presentation → domain (use cases) → data
```

- **الخطوة التالية:** إضافة طبقة `domain/` مع واجهات (`abstract class XRepository`) وتنفيذها في `data/`.  
- **DTO vs Entity:** فصل نماذج API عن كيانات العرض لتقليل ربط الواجهة بشكل JSON.  
- **عميل HTTP موحّد:** class `ApiClient` مع interceptors للـ Token والأخطاء (يمكن بناؤه على `dio` الموجود).

### 5.4 الأمان والإعدادات

- نقل `baseUrl` و مفاتيح Pusher إلى `--dart-define` أو ملف `.env` (مع `flutter_dotenv`).  
- عدم تخزين `SECRET` في التطبيق — المصادقة عبر السيرفر فقط.  
- تفعيل HTTPS لـ `repairo.icu` في الإنتاج.  
- مسح `auth_token` و`fcm` عند تسجيل الخروج.

### 5.5 تحسين قاعدة البيانات / API (من جهة العميل)

- **Pagination:** استخدام `itemsPerPage = 20` فعلياً في قوائم الطلبات والمهنيين.  
- **Cache:** تخزين شجرة الفئات والبانرات مؤقتاً (مثلاً `hive`) لتقليل الطلبات.  
- **معالجة أخطاء موحّدة:** تفعيل `ErrorHandler` المذكور في تعليقات `verification_cubit.dart` لكل الـ Cubits.

### 5.6 تجربة المستخدم

- ربط «لغة التطبيق» بـ `flutter_localizations` وملفات ARB.  
- ربط «الوضع الليلي» بـ `ThemeData` مركزي في `MyApp`.  
- إكمال الخريطة بعلامات المهنيين من API (إحداثيات + `MarkerLayer`).  
- استخدام `google_places_flutter` أو Geocoding لاختيار العنوان في `UserLocationsScreen` و`CreateRequestScreen`.

### 5.7 جودة الكود والصيانة

- حذف `testt.dart` والكود المعلّق الطويل أو نقله لفرع/archive.  
- إزالة التبعيات غير المستخدمة من `pubspec.yaml` لتسريع البناء.  
- استبدال `print` بـ `debugPrint` أو `logger`.  
- مزامنة رقم الإصدار المعروض مع `pubspec.yaml`.

---

## ملحق: مسارات API الرئيسية (مرجع سريع)

| العملية | المسار التقريبي |
|---------|-----------------|
| تسجيل الدخول | `POST /user/authentication/login` |
| التحقق | عبر `verification_webservices` |
| تسجيل الخروج | `POST /user/authentication/logout` |
| إنشاء طلب | `POST /user/service-request` (multipart) |
| حذف طلب | `DELETE /user/service-request/{id}` |
| تقييم | `POST /user/review` |
| إبلاغ | `POST /user/report` |
| مصادقة Pusher | `POST /broadcasting/auth` |

---

*هذا المستند مبني على تحليل مصدر المشروع الفعلي (`lib/`, `pubspec.yaml`). قد تختلف سلوكيات الـ backend حسب إعدادات السيرفر.*
