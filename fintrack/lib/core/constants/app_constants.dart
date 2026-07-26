// FinTrack - App Constants
class AppConstants {
  AppConstants._();

  // Supabase Configuration
  // TODO: Replace with your actual Supabase credentials
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://lhrwidnuxtyzpmtjnnmd.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxocndpZG51eHR5enBtdGpubm1kIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODUwMjQzMDQsImV4cCI6MjEwMDYwMDMwNH0.Aa2z4ojtT-j9BVz0TmwymVMd9_bLoDhHbdmtk-hePFg',
  );

  // App Info
  static const String appName = 'FinTrack';
  static const String appVersion = '1.0.0';

  // Supported Financial Providers (Egypt)
  static const Map<String, FinancialProvider> providers = {
    'vodafone_cash': FinancialProvider(
      id: 'vodafone_cash',
      nameAr: 'فودافون كاش',
      nameEn: 'Vodafone Cash',
      type: ProviderType.ewallet,
      color: 0xFFE60000,
      androidPackage: 'com.vodafone.cash',
    ),
    'etisalat_cash': FinancialProvider(
      id: 'etisalat_cash',
      nameAr: 'اتصالات كاش',
      nameEn: 'Etisalat Cash',
      type: ProviderType.ewallet,
      color: 0xFF00A651,
      androidPackage: 'com.etisalat.cash',
    ),
    'orange_cash': FinancialProvider(
      id: 'orange_cash',
      nameAr: 'أورانج كاش',
      nameEn: 'Orange Cash',
      type: ProviderType.ewallet,
      color: 0xFFFF6600,
      androidPackage: 'com.orange.cash',
    ),
    'we_pay': FinancialProvider(
      id: 'we_pay',
      nameAr: 'وي باي',
      nameEn: 'WE Pay',
      type: ProviderType.ewallet,
      color: 0xFF6C2B85,
      androidPackage: 'com.we.pay',
    ),
    'instapay': FinancialProvider(
      id: 'instapay',
      nameAr: 'إنستاباي',
      nameEn: 'InstaPay',
      type: ProviderType.ewallet,
      color: 0xFF1A73E8,
      androidPackage: 'com.instapay',
    ),
    'fawry': FinancialProvider(
      id: 'fawry',
      nameAr: 'فوري',
      nameEn: 'Fawry',
      type: ProviderType.ewallet,
      color: 0xFFFFD700,
      androidPackage: 'com.fawry.myfawry',
    ),
    'cib': FinancialProvider(
      id: 'cib',
      nameAr: 'البنك التجاري الدولي',
      nameEn: 'CIB',
      type: ProviderType.bank,
      color: 0xFFB71234,
      androidPackage: 'com.cib.mobile',
    ),
    'nbe': FinancialProvider(
      id: 'nbe',
      nameAr: 'البنك الأهلي المصري',
      nameEn: 'National Bank of Egypt',
      type: ProviderType.bank,
      color: 0xFF006233,
      androidPackage: 'com.nbe.mobile',
    ),
    'banque_misr': FinancialProvider(
      id: 'banque_misr',
      nameAr: 'بنك مصر',
      nameEn: 'Banque Misr',
      type: ProviderType.bank,
      color: 0xFF003DA5,
      androidPackage: 'com.banquemisr.mobile',
    ),
    'qnb': FinancialProvider(
      id: 'qnb',
      nameAr: 'QNB الأهلي',
      nameEn: 'QNB Alahli',
      type: ProviderType.bank,
      color: 0xFF7B1F3E,
      androidPackage: 'com.qnb.africa',
    ),
    'alex_bank': FinancialProvider(
      id: 'alex_bank',
      nameAr: 'بنك الإسكندرية',
      nameEn: 'AlexBank',
      type: ProviderType.bank,
      color: 0xFF003F87,
      androidPackage: 'com.alexbank.mobile',
    ),
    'aaib': FinancialProvider(
      id: 'aaib',
      nameAr: 'البنك العربي الأفريقي',
      nameEn: 'AAIB',
      type: ProviderType.bank,
      color: 0xFF00529B,
      androidPackage: 'com.aaib.mobile',
    ),
  };

  // Categories
  static const List<TransactionCategory> defaultCategories = [
    TransactionCategory(id: 'food', nameAr: 'طعام وشراب', nameEn: 'Food & Drinks', icon: 'restaurant', color: 0xFFFF5722),
    TransactionCategory(id: 'transport', nameAr: 'مواصلات', nameEn: 'Transportation', icon: 'directions_car', color: 0xFFFF9800),
    TransactionCategory(id: 'shopping', nameAr: 'تسوق', nameEn: 'Shopping', icon: 'shopping_bag', color: 0xFFE91E63),
    TransactionCategory(id: 'bills', nameAr: 'فواتير', nameEn: 'Bills', icon: 'receipt_long', color: 0xFF9C27B0),
    TransactionCategory(id: 'entertainment', nameAr: 'ترفيه', nameEn: 'Entertainment', icon: 'movie', color: 0xFF3F51B5),
    TransactionCategory(id: 'health', nameAr: 'صحة', nameEn: 'Health', icon: 'medical_services', color: 0xFF009688),
    TransactionCategory(id: 'education', nameAr: 'تعليم', nameEn: 'Education', icon: 'school', color: 0xFF2196F3),
    TransactionCategory(id: 'salary', nameAr: 'راتب', nameEn: 'Salary', icon: 'payments', color: 0xFF4CAF50),
    TransactionCategory(id: 'transfer_in', nameAr: 'تحويل وارد', nameEn: 'Incoming Transfer', icon: 'call_received', color: 0xFF8BC34A),
    TransactionCategory(id: 'transfer_out', nameAr: 'تحويل صادر', nameEn: 'Outgoing Transfer', icon: 'call_made', color: 0xFFF44336),
    TransactionCategory(id: 'investment', nameAr: 'استثمار', nameEn: 'Investment', icon: 'trending_up', color: 0xFF673AB7),
    TransactionCategory(id: 'other', nameAr: 'أخرى', nameEn: 'Other', icon: 'more_horiz', color: 0xFF607D8B),
  ];
}

enum ProviderType { bank, ewallet, card }

class FinancialProvider {
  final String id;
  final String nameAr;
  final String nameEn;
  final ProviderType type;
  final int color;
  final String? androidPackage;

  const FinancialProvider({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.type,
    required this.color,
    this.androidPackage,
  });
}

class TransactionCategory {
  final String id;
  final String nameAr;
  final String nameEn;
  final String icon;
  final int color;

  const TransactionCategory({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
    required this.color,
  });
}
