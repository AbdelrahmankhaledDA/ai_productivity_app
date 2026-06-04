import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const Locale english = Locale('en');
  static const Locale arabic = Locale('ar');

  static const List<Locale> supportedLocales = [english, arabic];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(localizations != null, 'AppLocalizations not found in context');
    return localizations!;
  }

  bool get isArabic => locale.languageCode == arabic.languageCode;

  String get appTitle => _t('appTitle');
  String get welcomeMessage => _t('welcomeMessage');
  String get login => _t('login');
  String get register => _t('register');
  String get tasks => _t('tasks');
  String get notes => _t('notes');
  String get settings => _t('settings');
  String get profile => _t('profile');
  String get premiumTheme => _t('premiumTheme');
  String get aiAssistant => _t('aiAssistant');
  String get themeLight => _t('themeLight');
  String get themeDark => _t('themeDark');
  String get themeSystem => _t('themeSystem');
  String get languageEnglish => _t('languageEnglish');
  String get languageArabic => _t('languageArabic');
  String get errorGeneric => _t('errorGeneric');
  String get errorNetwork => _t('errorNetwork');
  String get errorDatabase => _t('errorDatabase');
  String get errorAuth => _t('errorAuth');
  String get loading => _t('loading');
  String get email => _t('email');
  String get password => _t('password');
  String get name => _t('name');
  String get rememberMe => _t('rememberMe');
  String get signIn => _t('signIn');
  String get signInWithGoogle => _t('signInWithGoogle');
  String get signUp => _t('signUp');
  String get createAccount => _t('createAccount');
  String get alreadyHaveAccount => _t('alreadyHaveAccount');
  String get dontHaveAccount => _t('dontHaveAccount');
  String get welcomeBack => _t('welcomeBack');
  String get joinToday => _t('joinToday');
  String get homeGreeting => _t('homeGreeting');
  String get nameRequired => _t('nameRequired');

  String _t(String key) {
    final languageCode = locale.languageCode;
    final localized = _localizedStrings[languageCode]?[key] ??
        _localizedStrings[english.languageCode]![key];
    return localized ?? key;
  }

  static const Map<String, Map<String, String>> _localizedStrings = {
    'en': {
      'appTitle': 'AI Productivity',
      'welcomeMessage': 'Welcome to your premium productivity hub',
      'login': 'Login',
      'register': 'Register',
      'tasks': 'Tasks',
      'notes': 'Notes',
      'settings': 'Settings',
      'profile': 'Profile',
      'premiumTheme': 'Premium Theme',
      'aiAssistant': 'AI Assistant',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'themeSystem': 'System',
      'languageEnglish': 'English',
      'languageArabic': 'Arabic',
      'errorGeneric': 'Something went wrong. Please try again.',
      'errorNetwork': 'Network error. Check your connection.',
      'errorDatabase': 'Local storage error. Please retry.',
      'errorAuth': 'Authentication failed. Please sign in again.',
      'loading': 'Loading',
      'email': 'Email',
      'password': 'Password',
      'name': 'Full name',
      'rememberMe': 'Remember me',
      'signIn': 'Sign In',
      'signInWithGoogle': 'Sign In with Google',
      'signUp': 'Sign Up',
      'createAccount': 'Create Account',
      'alreadyHaveAccount': 'Already have an account?',
      'dontHaveAccount': "Don't have an account?",
      'welcomeBack': 'Welcome back',
      'joinToday': 'Join your productivity journey',
      'homeGreeting': 'Ready to accomplish more today?',
      'nameRequired': 'Name is required',
    },
    'ar': {
      'appTitle': 'إنتاجية الذكاء الاصطناعي',
      'welcomeMessage': 'مرحباً بك في مركز إنتاجيتك الفاخر',
      'login': 'تسجيل الدخول',
      'register': 'إنشاء حساب',
      'tasks': 'المهام',
      'notes': 'الملاحظات',
      'settings': 'الإعدادات',
      'profile': 'الملف الشخصي',
      'premiumTheme': 'السمة الفاخرة',
      'aiAssistant': 'مساعد الذكاء الاصطناعي',
      'themeLight': 'فاتح',
      'themeDark': 'داكن',
      'themeSystem': 'النظام',
      'languageEnglish': 'الإنجليزية',
      'languageArabic': 'العربية',
      'errorGeneric': 'حدث خطأ ما. حاول مرة أخرى.',
      'errorNetwork': 'خطأ في الشبكة. تحقق من اتصالك.',
      'errorDatabase': 'خطأ في التخزين المحلي. أعد المحاولة.',
      'errorAuth': 'فشل المصادقة. سجّل الدخول مجدداً.',
      'loading': 'جاري التحميل',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'name': 'الاسم الكامل',
      'rememberMe': 'تذكرني',
      'signIn': 'تسجيل الدخول',
      'signInWithGoogle': 'تسجيل الدخول عبر Google',
      'signUp': 'إنشاء حساب',
      'createAccount': 'إنشاء حساب جديد',
      'alreadyHaveAccount': 'لديك حساب بالفعل؟',
      'dontHaveAccount': 'ليس لديك حساب؟',
      'welcomeBack': 'مرحباً بعودتك',
      'joinToday': 'انضم إلى رحلة إنتاجيتك اليوم',
      'homeGreeting': 'هل أنت مستعد لإنجاز المزيد اليوم؟',
      'nameRequired': 'الاسم مطلوب',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .any((supported) => supported.languageCode == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    final normalized = _normalize(locale);
    return SynchronousFuture(AppLocalizations(normalized));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;

  Locale _normalize(Locale locale) {
    if (locale.languageCode == AppLocalizations.arabic.languageCode) {
      return AppLocalizations.arabic;
    }
    return AppLocalizations.english;
  }
}

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
