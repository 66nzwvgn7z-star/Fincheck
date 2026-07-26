# 🎛️ نظام التحكم المتقدم - Advanced Control System

## نظرة عامة

نظام تحكم متكامل يمنح المدير/المطور تحكماً كاملاً في التطبيق عن بُعد دون الحاجة لتحديث من المتجر.

---

## 📋 المميزات الرئيسية

### 1. **Feature Flags** 🚩
تفعيل/تعطيل الميزات عن بُعد

### 2. **Remote Config** ⚙️
تغيير إعدادات التطبيق دون تحديث

### 3. **User Management Advanced** 👥
إدارة متقدمة للمستخدمين والصلاحيات

### 4. **Analytics Dashboard** 📊
لوحة تحليلات شاملة

### 5. **Logs Viewer** 📋
عرض سجلات التطبيق والأخطاء

### 6. **Maintenance Mode** 🔧
وضع الصيانة مع رسالة مخصصة

### 7. **Force Update** ⬆️
إجبار المستخدمين على التحديث

### 8. **Content Moderation** 🛡️
مراجعة وإدارة المحتوى

### 9. **A/B Testing** 🧪
اختبار نسخ مختلفة من الميزات

### 10. **User Segments** 🎯
تقسيم المستخدمين وتخصيص التجربة

---

## 🗄️ Database Schema للتحكم المتقدم

```sql
-- Feature Flags Table
CREATE TABLE feature_flags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  enabled BOOLEAN DEFAULT false,
  rollout_percentage INTEGER DEFAULT 100, -- 0-100
  target_segments TEXT[], -- user segments
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  created_by UUID REFERENCES profiles(id)
);

-- Remote Config Table
CREATE TABLE remote_config (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key TEXT UNIQUE NOT NULL,
  value JSONB NOT NULL,
  type TEXT NOT NULL, -- string, number, boolean, json
  description TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  updated_by UUID REFERENCES profiles(id)
);

-- App Versions Table
CREATE TABLE app_versions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  version TEXT NOT NULL,
  platform TEXT NOT NULL, -- android, ios
  min_required_version TEXT,
  force_update BOOLEAN DEFAULT false,
  update_message TEXT,
  store_url TEXT,
  is_active BOOLEAN DEFAULT true,
  released_at TIMESTAMPTZ DEFAULT NOW(),
  created_by UUID REFERENCES profiles(id)
);

-- Maintenance Mode Table
CREATE TABLE maintenance_mode (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  is_active BOOLEAN DEFAULT false,
  title TEXT,
  message TEXT,
  estimated_duration TEXT,
  started_at TIMESTAMPTZ,
  ended_at TIMESTAMPTZ,
  created_by UUID REFERENCES profiles(id)
);

-- User Segments Table
CREATE TABLE user_segments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  criteria JSONB NOT NULL, -- rules for segment
  user_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  created_by UUID REFERENCES profiles(id)
);

-- User Segment Memberships
CREATE TABLE user_segment_memberships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  segment_id UUID REFERENCES user_segments(id) ON DELETE CASCADE,
  joined_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, segment_id)
);

-- A/B Tests Table
CREATE TABLE ab_tests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  status TEXT DEFAULT 'draft', -- draft, running, paused, completed
  start_date TIMESTAMPTZ,
  end_date TIMESTAMPTZ,
  variants JSONB NOT NULL, -- array of variants
  target_segment_id UUID REFERENCES user_segments(id),
  winner_variant TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  created_by UUID REFERENCES profiles(id)
);

-- A/B Test Assignments
CREATE TABLE ab_test_assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  test_id UUID REFERENCES ab_tests(id) ON DELETE CASCADE,
  variant TEXT NOT NULL,
  assigned_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, test_id)
);

-- App Logs Table
CREATE TABLE app_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id),
  device_id TEXT,
  app_version TEXT,
  platform TEXT,
  log_level TEXT NOT NULL, -- info, warning, error, fatal
  category TEXT NOT NULL, -- auth, transaction, parser, sync, etc.
  message TEXT NOT NULL,
  details JSONB,
  stack_trace TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- User Actions Audit Log
CREATE TABLE user_actions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id),
  action TEXT NOT NULL,
  resource_type TEXT,
  resource_id TEXT,
  metadata JSONB,
  ip_address INET,
  user_agent TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Push Notifications Campaigns
CREATE TABLE notification_campaigns (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  target_segment_id UUID REFERENCES user_segments(id),
  target_user_ids UUID[],
  sent_at TIMESTAMPTZ,
  delivered_count INTEGER DEFAULT 0,
  opened_count INTEGER DEFAULT 0,
  status TEXT DEFAULT 'draft', -- draft, scheduled, sent, cancelled
  scheduled_at TIMESTAMPTZ,
  created_by UUID REFERENCES profiles(id)
);

-- Content Moderation Queue
CREATE TABLE moderation_queue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  content_type TEXT NOT NULL, -- transaction_description, user_name, etc.
  content_id UUID NOT NULL,
  content_text TEXT,
  flagged_by TEXT, -- auto, user_report, admin
  reason TEXT,
  status TEXT DEFAULT 'pending', -- pending, approved, rejected
  reviewed_by UUID REFERENCES profiles(id),
  reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for Performance
CREATE INDEX idx_feature_flags_key ON feature_flags(key);
CREATE INDEX idx_remote_config_key ON remote_config(key);
CREATE INDEX idx_app_logs_user_id ON app_logs(user_id);
CREATE INDEX idx_app_logs_created_at ON app_logs(created_at DESC);
CREATE INDEX idx_user_actions_user_id ON user_actions(user_id);
CREATE INDEX idx_user_actions_created_at ON user_actions(created_at DESC);
CREATE INDEX idx_moderation_queue_status ON moderation_queue(status);
```

---

## 🚀 التنفيذ العملي

### 1. Feature Flags Service

```dart
// lib/core/services/feature_flags_service.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FeatureFlag {
  final String key;
  final String name;
  final bool enabled;
  final int rolloutPercentage;
  final List<String> targetSegments;

  FeatureFlag({
    required this.key,
    required this.name,
    required this.enabled,
    this.rolloutPercentage = 100,
    this.targetSegments = const [],
  });

  factory FeatureFlag.fromJson(Map<String, dynamic> json) {
    return FeatureFlag(
      key: json['key'],
      name: json['name'],
      enabled: json['enabled'] ?? false,
      rolloutPercentage: json['rollout_percentage'] ?? 100,
      targetSegments: List<String>.from(json['target_segments'] ?? []),
    );
  }
}

class FeatureFlagsService {
  final SupabaseClient _supabase;
  Map<String, FeatureFlag> _flags = {};
  
  FeatureFlagsService(this._supabase);

  /// تحميل جميع Feature Flags
  Future<void> loadFlags() async {
    try {
      final response = await _supabase
          .from('feature_flags')
          .select()
          .eq('enabled', true);
      
      _flags = {
        for (var flag in response)
          flag['key']: FeatureFlag.fromJson(flag)
      };
    } catch (e) {
      print('Error loading feature flags: $e');
    }
  }

  /// التحقق من تفعيل ميزة معينة
  bool isEnabled(String key, {String? userId}) {
    final flag = _flags[key];
    if (flag == null || !flag.enabled) return false;
    
    // Rollout percentage check
    if (flag.rolloutPercentage < 100 && userId != null) {
      final hash = userId.hashCode % 100;
      if (hash >= flag.rolloutPercentage) return false;
    }
    
    return true;
  }

  /// الحصول على قيمة ميزة (مع fallback)
  bool get(String key, {bool defaultValue = false, String? userId}) {
    return isEnabled(key, userId: userId) ? true : defaultValue;
  }

  /// تحديث ميزة (للمديرين فقط)
  Future<void> updateFlag(String key, bool enabled) async {
    await _supabase
        .from('feature_flags')
        .update({'enabled': enabled, 'updated_at': DateTime.now().toIso8601String()})
        .eq('key', key);
    
    await loadFlags(); // إعادة التحميل
  }

  /// إضافة ميزة جديدة
  Future<void> addFlag({
    required String key,
    required String name,
    String? description,
    bool enabled = false,
    int rolloutPercentage = 100,
  }) async {
    await _supabase.from('feature_flags').insert({
      'key': key,
      'name': name,
      'description': description,
      'enabled': enabled,
      'rollout_percentage': rolloutPercentage,
    });
    
    await loadFlags();
  }
}

// Provider
final featureFlagsServiceProvider = Provider<FeatureFlagsService>((ref) {
  final supabase = Supabase.instance.client;
  return FeatureFlagsService(supabase);
});

// Usage Example
final showAIInsightsProvider = Provider<bool>((ref) {
  final service = ref.watch(featureFlagsServiceProvider);
  return service.get('ai_insights', defaultValue: false);
});
```

### 2. Remote Config Service

```dart
// lib/core/services/remote_config_service.dart
class RemoteConfigService {
  final SupabaseClient _supabase;
  Map<String, dynamic> _config = {};
  
  RemoteConfigService(this._supabase);

  /// تحميل الإعدادات
  Future<void> loadConfig() async {
    try {
      final response = await _supabase
          .from('remote_config')
          .select()
          .eq('is_active', true);
      
      _config = {
        for (var item in response)
          item['key']: _parseValue(item['value'], item['type'])
      };
    } catch (e) {
      print('Error loading remote config: $e');
    }
  }

  dynamic _parseValue(dynamic value, String type) {
    switch (type) {
      case 'number':
        return num.parse(value.toString());
      case 'boolean':
        return value == true || value == 'true';
      case 'json':
        return value;
      default:
        return value.toString();
    }
  }

  /// الحصول على قيمة إعداد
  T get<T>(String key, {required T defaultValue}) {
    final value = _config[key];
    if (value == null) return defaultValue;
    
    try {
      return value as T;
    } catch (e) {
      return defaultValue;
    }
  }

  /// تحديث إعداد (للمديرين فقط)
  Future<void> updateConfig(String key, dynamic value, String type) async {
    await _supabase
        .from('remote_config')
        .upsert({
          'key': key,
          'value': value,
          'type': type,
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'key');
    
    await loadConfig();
  }

  // أمثلة على الإعدادات الشائعة
  int get maxAccountsPerUser => get('max_accounts_per_user', defaultValue: 5);
  double get premiumPrice => get('premium_price', defaultValue: 49.0);
  String get supportEmail => get('support_email', defaultValue: 'support@fintrack.app');
  bool get enableAds => get('enable_ads', defaultValue: true);
  int get transactionHistoryLimit => get('transaction_history_limit', defaultValue: 1000);
}

// Provider
final remoteConfigServiceProvider = Provider<RemoteConfigService>((ref) {
  final supabase = Supabase.instance.client;
  return RemoteConfigService(supabase);
});
```

### 3. App Version Manager (Force Update)

```dart
// lib/core/services/app_version_service.dart
import 'package:package_info_plus/package_info_plus.dart';

class AppVersionService {
  final SupabaseClient _supabase;
  
  AppVersionService(this._supabase);

  /// التحقق من وجود تحديث إجباري
  Future<UpdateCheckResult> checkForUpdates() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final platform = Platform.isAndroid ? 'android' : 'ios';
      
      final response = await _supabase
          .from('app_versions')
          .select()
          .eq('platform', platform)
          .eq('is_active', true)
          .order('released_at', ascending: false)
          .limit(1)
          .single();
      
      final latestVersion = response['version'];
      final minRequiredVersion = response['min_required_version'];
      final forceUpdate = response['force_update'] ?? false;
      final updateMessage = response['update_message'];
      final storeUrl = response['store_url'];
      
      final needsUpdate = _compareVersions(currentVersion, latestVersion) < 0;
      final mustUpdate = minRequiredVersion != null && 
                         _compareVersions(currentVersion, minRequiredVersion) < 0;
      
      return UpdateCheckResult(
        needsUpdate: needsUpdate,
        forceUpdate: forceUpdate && mustUpdate,
        currentVersion: currentVersion,
        latestVersion: latestVersion,
        updateMessage: updateMessage,
        storeUrl: storeUrl,
      );
    } catch (e) {
      print('Error checking for updates: $e');
      return UpdateCheckResult(needsUpdate: false, forceUpdate: false);
    }
  }

  int _compareVersions(String v1, String v2) {
    final parts1 = v1.split('.').map(int.parse).toList();
    final parts2 = v2.split('.').map(int.parse).toList();
    
    for (int i = 0; i < 3; i++) {
      if (parts1[i] > parts2[i]) return 1;
      if (parts1[i] < parts2[i]) return -1;
    }
    return 0;
  }
}

class UpdateCheckResult {
  final bool needsUpdate;
  final bool forceUpdate;
  final String? currentVersion;
  final String? latestVersion;
  final String? updateMessage;
  final String? storeUrl;

  UpdateCheckResult({
    required this.needsUpdate,
    required this.forceUpdate,
    this.currentVersion,
    this.latestVersion,
    this.updateMessage,
    this.storeUrl,
  });
}
```

### 4. Maintenance Mode Service

```dart
// lib/core/services/maintenance_service.dart
class MaintenanceService {
  final SupabaseClient _supabase;
  
  MaintenanceService(this._supabase);

  /// التحقق من وضع الصيانة
  Future<MaintenanceStatus> checkMaintenanceMode() async {
    try {
      final response = await _supabase
          .from('maintenance_mode')
          .select()
          .eq('is_active', true)
          .limit(1)
          .maybeSingle();
      
      if (response == null) {
        return MaintenanceStatus(isActive: false);
      }
      
      return MaintenanceStatus(
        isActive: true,
        title: response['title'] ?? 'جاري الصيانة',
        message: response['message'] ?? 'نعتذر، التطبيق قيد الصيانة حالياً',
        estimatedDuration: response['estimated_duration'],
      );
    } catch (e) {
      return MaintenanceStatus(isActive: false);
    }
  }
}

class MaintenanceStatus {
  final bool isActive;
  final String? title;
  final String? message;
  final String? estimatedDuration;

  MaintenanceStatus({
    required this.isActive,
    this.title,
    this.message,
    this.estimatedDuration,
  });
}
```

### 5. User Segments Service

```dart
// lib/core/services/user_segments_service.dart
class UserSegmentsService {
  final SupabaseClient _supabase;
  
  UserSegmentsService(this._supabase);

  /// تقسيم المستخدمين بناءً على معايير
  Future<void> updateSegmentMemberships() async {
    final segments = await _supabase.from('user_segments').select();
    
    for (var segment in segments) {
      final criteria = segment['criteria'] as Map<String, dynamic>;
      final matchingUsers = await _findMatchingUsers(criteria);
      
      // حذف العضويات القديمة
      await _supabase
          .from('user_segment_memberships')
          .delete()
          .eq('segment_id', segment['id']);
      
      // إضافة العضويات الجديدة
      if (matchingUsers.isNotEmpty) {
        await _supabase.from('user_segment_memberships').insert(
          matchingUsers.map((userId) => {
            'user_id': userId,
            'segment_id': segment['id'],
          }).toList()
        );
      }
      
      // تحديث عدد المستخدمين
      await _supabase
          .from('user_segments')
          .update({'user_count': matchingUsers.length})
          .eq('id', segment['id']);
    }
  }

  Future<List<String>> _findMatchingUsers(Map<String, dynamic> criteria) async {
    var query = _supabase.from('profiles').select('id');
    
    // تطبيق المعايير
    if (criteria.containsKey('min_transactions')) {
      // users with at least X transactions
    }
    
    if (criteria.containsKey('role')) {
      query = query.eq('role', criteria['role']);
    }
    
    if (criteria.containsKey('created_after')) {
      query = query.gte('created_at', criteria['created_after']);
    }
    
    final response = await query;
    return response.map((u) => u['id'] as String).toList();
  }
}
```

### 6. Analytics & Logging Service

```dart
// lib/core/services/analytics_service.dart
class AnalyticsService {
  final SupabaseClient _supabase;
  
  AnalyticsService(this._supabase);

  /// تسجيل حدث
  Future<void> logEvent({
    required String category,
    required String action,
    String? label,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      
      await _supabase.from('user_actions').insert({
        'user_id': user?.id,
        'action': action,
        'resource_type': category,
        'metadata': {
          'label': label,
          ...?metadata,
        },
      });
    } catch (e) {
      print('Error logging event: $e');
    }
  }

  /// تسجيل خطأ
  Future<void> logError({
    required String message,
    required String category,
    String? stackTrace,
    Map<String, dynamic>? details,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      final packageInfo = await PackageInfo.fromPlatform();
      
      await _supabase.from('app_logs').insert({
        'user_id': user?.id,
        'app_version': packageInfo.version,
        'platform': Platform.isAndroid ? 'android' : 'ios',
        'log_level': 'error',
        'category': category,
        'message': message,
        'details': details,
        'stack_trace': stackTrace,
      });
    } catch (e) {
      print('Error logging error: $e');
    }
  }

  /// الحصول على إحصائيات
  Future<AnalyticsDashboard> getDashboardStats() async {
    final totalUsers = await _supabase
        .from('profiles')
        .select('id')
        .eq('is_active', true);
    
    final totalTransactions = await _supabase
        .from('transactions')
        .select('id');
    
    final activeUsersToday = await _supabase
        .from('user_actions')
        .select('user_id')
        .gte('created_at', DateTime.now().subtract(Duration(days: 1)).toIso8601String());
    
    return AnalyticsDashboard(
      totalUsers: totalUsers.length,
      totalTransactions: totalTransactions.length,
      activeUsersToday: activeUsersToday.map((u) => u['user_id']).toSet().length,
    );
  }
}

class AnalyticsDashboard {
  final int totalUsers;
  final int totalTransactions;
  final int activeUsersToday;

  AnalyticsDashboard({
    required this.totalUsers,
    required this.totalTransactions,
    required this.activeUsersToday,
  });
}
```

---

## 🎛️ Admin Control Panel UI

### شاشة Feature Flags

```dart
// lib/features/admin/screens/feature_flags_screen.dart
class FeatureFlagsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(featureFlagsProvider);
    
    return Scaffold(
      appBar: AppBar(title: Text('Feature Flags')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFlagDialog(context),
        child: Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: flags.length,
        itemBuilder: (context, index) {
          final flag = flags[index];
          return SwitchListTile(
            title: Text(flag.name),
            subtitle: Text(flag.description ?? ''),
            value: flag.enabled,
            onChanged: (value) async {
              await ref.read(featureFlagsServiceProvider).updateFlag(flag.key, value);
            },
            secondary: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: flag.enabled ? Colors.green : Colors.grey,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                flag.enabled ? 'ON' : 'OFF',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          );
        },
      ),
    );
  }
}
```

### شاشة Remote Config

```dart
// lib/features/admin/screens/remote_config_screen.dart
class RemoteConfigScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configs = ref.watch(remoteConfigListProvider);
    
    return Scaffold(
      appBar: AppBar(title: Text('Remote Config')),
      body: ListView.builder(
        itemCount: configs.length,
        itemBuilder: (context, index) {
          final config = configs[index];
          return ListTile(
            title: Text(config.key),
            subtitle: Text('${config.type}: ${config.value}'),
            trailing: IconButton(
              icon: Icon(Icons.edit),
              onPressed: () => _showEditConfigDialog(context, config),
            ),
          );
        },
      ),
    );
  }
}
```

### شاشة Analytics Dashboard

```dart
// lib/features/admin/screens/analytics_dashboard_screen.dart
class AnalyticsDashboardScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(analyticsStatsProvider);
    
    return Scaffold(
      appBar: AppBar(title: Text('Analytics Dashboard')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Stats Cards
            Row(
              children: [
                _StatCard('Total Users', stats.totalUsers.toString(), Icons.people),
                SizedBox(width: 16),
                _StatCard('Transactions', stats.totalTransactions.toString(), Icons.swap_horiz),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                _StatCard('Active Today', stats.activeUsersToday.toString(), Icons.trending_up),
                SizedBox(width: 16),
                _StatCard('Revenue', '49,000 EGP', Icons.attach_money),
              ],
            ),
            SizedBox(height: 24),
            
            // Charts
            Text('User Growth', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Container(height: 200, child: UserGrowthChart()),
            
            SizedBox(height: 24),
            Text('Transaction Volume', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Container(height: 200, child: TransactionVolumeChart()),
          ],
        ),
      ),
    );
  }
}
```

---

## 📊 استخدام النظام

### مثال 1: تفعيل ميزة جديدة تدريجياً

```dart
// في main.dart
await ref.read(featureFlagsServiceProvider).loadFlags();

// في أي شاشة
final showNewFeature = ref.watch(showNewFeatureProvider);

if (showNewFeature) {
  // عرض الميزة الجديدة
  NewFeatureWidget();
}
```

### مثال 2: تغيير سعر الاشتراك عن بُعد

```dart
// في شاشة الاشتراك
final price = ref.watch(remoteConfigServiceProvider).premiumPrice;

Text('$price ج.م/شهر', style: TextStyle(fontSize: 24));
```

### مثال 3: التحقق من التحديث الإجباري

```dart
// في splash screen
final versionService = ref.read(appVersionServiceProvider);
final result = await versionService.checkForUpdates();

if (result.forceUpdate) {
  // عرض شاشة التحديث الإجباري
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => ForceUpdateDialog(
      message: result.updateMessage,
      storeUrl: result.storeUrl,
    ),
  );
}
```

### مثال 4: وضع الصيانة

```dart
// في main.dart
final maintenanceService = ref.read(maintenanceServiceProvider);
final status = await maintenanceService.checkMaintenanceMode();

if (status.isActive) {
  runApp(MaintenanceScreen(
    title: status.title,
    message: status.message,
  ));
  return;
}
```

---

## 🎯 فوائد النظام

1. **مرونة عالية**: تغيير الميزات دون تحديث من المتجر
2. **تقليل المخاطر**: rollout تدريجي للميزات الجديدة
3. **تحكم كامل**: إيقاف أي ميزة فوراً عند اكتشاف مشكلة
4. **تجربة مخصصة**: تخصيص التجربة لمجموعات مختلفة
5. **بيانات أفضل**: تتبع كل شيء وفهم سلوك المستخدمين
6. **صيانة أسهل**: وضع صيانة مع رسالة واضحة
7. **أمان محسن**: force update لإصلاحات الأمان

---

**النظام جاهز للتنفيذ! 🎛️**

هل تريد البدء بتنفيذ جزء معين من نظام التحكم؟
