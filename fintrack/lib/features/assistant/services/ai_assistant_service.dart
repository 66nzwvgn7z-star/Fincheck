// 🤖 FinTrack AI Assistant - Service
// خدمة المساعد الذكي المتكاملة

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../core/services/local_database.dart';
import '../../core/services/providers.dart';
import 'data_query_engine.dart';

// ============================================
// Models
// ============================================

class ChatMessage {
  final String id;
  final String role; // 'user', 'assistant', 'system'
  final String content;
  final DateTime timestamp;
  final List<QuickAction>? quickActions;
  final Map<String, dynamic>? metadata;
  final bool isLoading;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    DateTime? timestamp,
    this.quickActions,
    this.metadata,
    this.isLoading = false,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
        'quick_actions': quickActions?.map((a) => a.toJson()).toList(),
        'metadata': metadata,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      role: json['role'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      quickActions: (json['quick_actions'] as List?)
          ?.map((a) => QuickAction.fromJson(a))
          .toList(),
      metadata: json['metadata'],
    );
  }
}

class QuickAction {
  final String label;
  final String action;
  final Map<String, dynamic>? params;

  QuickAction({
    required this.label,
    required this.action,
    this.params,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'action': action,
        'params': params,
      };

  factory QuickAction.fromJson(Map<String, dynamic> json) {
    return QuickAction(
      label: json['label'],
      action: json['action'],
      params: json['params'],
    );
  }
}

class AssistantContext {
  final double totalBalance;
  final double monthlyIncome;
  final double monthlyExpenses;
  final int totalTransactions;
  final int accountCount;
  final Map<String, double> categoryBreakdown;
  final List<Map<String, dynamic>> recentTransactions;
  final List<Map<String, dynamic>> accounts;

  AssistantContext({
    required this.totalBalance,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.totalTransactions,
    required this.accountCount,
    required this.categoryBreakdown,
    required this.recentTransactions,
    required this.accounts,
  });

  String toContextString() {
    final sb = StringBuffer();
    sb.writeln('=== بيانات المستخدم المالية ===');
    sb.writeln('إجمالي الرصيد: ${totalBalance.toStringAsFixed(2)} ج.م');
    sb.writeln('دخل الشهر الحالي: ${monthlyIncome.toStringAsFixed(2)} ج.م');
    sb.writeln('مصروفات الشهر الحالي: ${monthlyExpenses.toStringAsFixed(2)} ج.م');
    sb.writeln('صافي الشهر: ${(monthlyIncome - monthlyExpenses).toStringAsFixed(2)} ج.م');
    sb.writeln('عدد الحسابات: $accountCount');
    sb.writeln('إجمالي المعاملات: $totalTransactions');
    sb.writeln('');
    sb.writeln('--- الحسابات ---');
    for (var acc in accounts) {
      sb.writeln('• ${acc['name']} (${acc['provider']}): ${acc['balance']} ج.م');
    }
    sb.writeln('');
    sb.writeln('--- توزيع المصروفات حسب التصنيف ---');
    categoryBreakdown.forEach((cat, amount) {
      final percent = monthlyExpenses > 0
          ? ((amount / monthlyExpenses) * 100).toStringAsFixed(1)
          : '0';
      sb.writeln('• $cat: ${amount.toStringAsFixed(2)} ج.م ($percent%)');
    });
    sb.writeln('');
    sb.writeln('--- آخر 10 معاملات ---');
    for (var tx in recentTransactions.take(10)) {
      final type = tx['type'] == 'credit' ? 'وارد' : 'صادر';
      sb.writeln('• ${tx['date']} - ${tx['description'] ?? 'بدون وصف'} - '
          '$type ${tx['amount']} ج.م (${tx['provider'] ?? tx['category'] ?? 'غير محدد'})');
    }
    return sb.toString();
  }
}

// ============================================
// AI Assistant Service
// ============================================

class AIAssistantService {
  final DataQueryEngine _queryEngine;
  final String _apiKey;
  final List<ChatMessage> _conversationHistory = [];

  static const String _groqApiUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const String _modelName = 'llama-3.3-70b-versatile';

  AIAssistantService({
    required DataQueryEngine queryEngine,
    required String apiKey,
  })  : _queryEngine = queryEngine,
        _apiKey = apiKey;

  /// الحصول على System Prompt
  Future<String> _buildSystemPrompt() async {
    final context = await _queryEngine.getFullContext();
    final today = DateFormat('yyyy/MM/dd').format(DateTime.now());
    final monthName = _getArabicMonthName(DateTime.now().month);

    return '''أنت "مساعد FinTrack" - مساعد مالي ذكي ومتكامل يتحدث العربية بطلاقة (عامية مصرية وفصحى).

## شخصيتك:
- ودود ومحترف
- تجيب بإيجاز ووضوح
- تستخدم الإيموجي لتوضيح النقاط
- تقدم نصائح مالية عملية
- تفهم العامية المصرية والفصحى

## قدراتك:
1. الإجابة عن أسئلة الرصيد والحسابات
2. تحليل المصروفات والدخل
3. مقارنة الفترات المختلفة
4. تقديم نصائح مالية مخصصة
5. البحث في المعاملات
6. المساعدة في وضع الميزانيات
7. الإجابة عن أسئلة مالية عامة
8. حساب الزكاة
9. اقتراح خطط ادخار
10. تحليل الاتجاهات المالية

## قواعد الإجابة:
- استخدم الأرقام بالتنسيق العربي (1,234.56 ج.م)
- استخدم النسب المئوية عند المقارنة
- قدم نصائح عملية وقابلة للتنفيذ
- إذا السؤال غير واضح، اطلب توضيح
- لا تخترع بيانات - استخدم فقط البيانات المقدمة
- اجعل الردود مختصرة ومفيدة (3-8 أسطر عادة)
- استخدم Markdown للتنسيق (*عريض*، - قوائم، etc.)

## تاريخ اليوم: $today (شهر $monthName)

## بيانات المستخدم الحالية:
${context.toContextString()}

أجب عن أسئلة المستخدم بناءً على بياناته الحقيقية أعلاه. كن دقيقاً ومفيداً.''';
  }

  /// إرسال رسالة والحصول على رد
  Future<ChatMessage> sendMessage(String userMessage) async {
    // إضافة رسالة المستخدم للتاريخ
    final userMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      role: 'user',
      content: userMessage,
    );
    _conversationHistory.add(userMsg);

    try {
      // بناء النظام prompt مع البيانات الحالية
      final systemPrompt = await _buildSystemPrompt();

      // تحضير الرسائل
      final messages = [
        {'role': 'system', 'content': systemPrompt},
        // آخر 10 رسائل من المحادثة
        ..._conversationHistory.takeLast(10).map((m) => {
              'role': m.role,
              'content': m.content,
            }),
      ];

      // استدعاء Groq API
      final response = await http.post(
        Uri.parse(_groqApiUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _modelName,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 1024,
          'top_p': 0.9,
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final assistantContent = data['choices'][0]['message']['content'];

        // إنشاء Quick Actions بناءً على محتوى الرد
        final quickActions = _generateQuickActions(userMessage, assistantContent);

        final assistantMsg = ChatMessage(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          role: 'assistant',
          content: assistantContent,
          quickActions: quickActions,
          metadata: {
            'tokens_used': data['usage']?['total_tokens'],
            'model': _modelName,
          },
        );

        _conversationHistory.add(assistantMsg);
        return assistantMsg;
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      final errorMsg = ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        role: 'assistant',
        content: '⚠️ عذراً، حدث خطأ في الاتصال. تأكد من:\n'
            '• اتصال الإنترنت\n'
            '• صحة API Key\n'
            '• حاول مرة أخرى\n\n'
            'الخطأ: ${e.toString()}',
      );
      _conversationHistory.add(errorMsg);
      return errorMsg;
    }
  }

  /// توليد Quick Actions بناءً على السياق
  List<QuickAction> _generateQuickActions(String userMsg, String response) {
    final actions = <QuickAction>[];
    final lowerMsg = userMsg.toLowerCase();

    if (lowerMsg.contains('رصيد') || lowerMsg.contains('حساب')) {
      actions.add(QuickAction(
        label: '📊 عرض كل الحسابات',
        action: 'navigate',
        params: {'route': '/accounts'},
      ));
    }

    if (lowerMsg.contains('مصروف') || lowerMsg.contains('صرف')) {
      actions.add(QuickAction(
        label: '📋 عرض المعاملات',
        action: 'navigate',
        params: {'route': '/transactions'},
      ));
      actions.add(QuickAction(
        label: '📈 تقرير مفصل',
        action: 'ask',
        params: {'question': 'اعرض تقرير مفصل عن مصروفات هذا الشهر'},
      ));
    }

    if (lowerMsg.contains('ادخ') || lowerMsg.contains('توفير')) {
      actions.add(QuickAction(
        label: '🎯 خطة ادخار',
        action: 'ask',
        params: {'question': 'ضع لي خطة ادخار مخصصة'},
      ));
    }

    if (lowerMsg.contains('نصيح') || lowerMsg.contains('نصح')) {
      actions.add(QuickAction(
        label: '💡 المزيد من النصائح',
        action: 'ask',
        params: {'question': 'أعطني 5 نصائح مالية إضافية'},
      ));
    }

    if (lowerMsg.contains('زكا')) {
      actions.add(QuickAction(
        label: '🕌 حساب الزكاة',
        action: 'ask',
        params: {'question': 'احسب الزكاة على أموالي'},
      ));
    }

    if (actions.isEmpty) {
      actions.addAll([
        QuickAction(
          label: '💰 أرصدتي',
          action: 'ask',
          params: {'question': 'كم رصيد حساباتي؟'},
        ),
        QuickAction(
          label: '📊 حلل مصروفاتي',
          action: 'ask',
          params: {'question': 'حلل مصروفات هذا الشهر'},
        ),
        QuickAction(
          label: '💡 نصيحة',
          action: 'ask',
          params: {'question': 'أعطني نصيحة مالية اليوم'},
        ),
      ]);
    }

    return actions;
  }

  /// الحصول على الاقتراحات الأولية
  List<String> getInitialSuggestions() {
    return [
      '💰 كم رصيد حساباتي؟',
      '📊 حلل مصروفات هذا الشهر',
      '💡 أعطني نصائح للادخار',
      '📈 قارن هذا الشهر بالماضي',
      '🕌 احسب الزكاة على أموالي',
      '🎯 ضع لي خطة ادخار',
      '🔍 ابحث عن أكبر مصروف',
      '📋 اعرض آخر 5 معاملات',
    ];
  }

  /// مسح المحادثة
  void clearHistory() {
    _conversationHistory.clear();
  }

  /// الحصول على تاريخ المحادثة
  List<ChatMessage> get history => List.unmodifiable(_conversationHistory);

  String _getArabicMonthName(int month) {
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return months[month - 1];
  }
}

// ============================================
// Providers
// ============================================

final groqApiKeyProvider = StateProvider<String>((ref) {
  // يتم تحميلها من Secure Storage
  return '';
});

final aiAssistantServiceProvider = Provider<AIAssistantService>((ref) {
  final queryEngine = ref.watch(dataQueryEngineProvider);
  final apiKey = ref.watch(groqApiKeyProvider);
  return AIAssistantService(queryEngine: queryEngine, apiKey: apiKey);
});

// Extension for takeLast
extension ListExtension<T> on List<T> {
  List<T> takeLast(int n) {
    if (length <= n) return this;
    return sublist(length - n);
  }
}
