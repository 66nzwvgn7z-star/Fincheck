// 🤖 Assistant Provider - إدارة حالة المساعد الذكي

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_assistant_service.dart';

// ============================================
// Chat Messages Provider
// ============================================

class ChatMessagesNotifier extends StateNotifier<List<ChatMessage>> {
  ChatMessagesNotifier() : super([]);

  void addUserMessage(String content) {
    state = [
      ...state,
      ChatMessage(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        role: 'user',
        content: content,
      ),
    ];
  }

  void addAssistantMessage(ChatMessage message) {
    state = [...state, message];
  }

  void addError(String error) {
    state = [
      ...state,
      ChatMessage(
        id: 'error_${DateTime.now().millisecondsSinceEpoch}',
        role: 'assistant',
        content: '⚠️ عذراً، حدث خطأ: $error',
      ),
    ];
  }

  void clear() {
    state = [];
  }

  void removeMessage(String id) {
    state = state.where((m) => m.id != id).toList();
  }
}

final chatMessagesProvider =
    StateNotifierProvider<ChatMessagesNotifier, List<ChatMessage>>((ref) {
  return ChatMessagesNotifier();
});

// ============================================
// Suggestions Provider
// ============================================

final suggestionsProvider = Provider<List<String>>((ref) {
  return [
    '💰 كم رصيد حساباتي؟',
    '📊 حلل مصروفات هذا الشهر',
    '💡 نصائح للادخار',
    '🕌 احسب الزكاة',
    '📈 قارن هذا الشهر بالماضي',
    '🎯 خطة ادخار 5000 جنيه',
    '🔍 أكبر مصروف هذا الشهر',
    '📋 آخر 5 معاملات',
  ];
});

// ============================================
// Chat State Provider
// ============================================

class ChatState {
  final bool isLoading;
  final bool isInitialized;
  final String? error;

  const ChatState({
    this.isLoading = false,
    this.isInitialized = false,
    this.error,
  });

  ChatState copyWith({
    bool? isLoading,
    bool? isInitialized,
    String? error,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      error: error,
    );
  }
}

class ChatStateNotifier extends StateNotifier<ChatState> {
  ChatStateNotifier() : super(const ChatState());

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setInitialized(bool initialized) {
    state = state.copyWith(isInitialized: initialized);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }
}

final chatStateProvider =
    StateNotifierProvider<ChatStateNotifier, ChatState>((ref) {
  return ChatStateNotifier();
});

// ============================================
// API Key Storage Provider
// ============================================

final apiKeyStorageProvider = Provider<ApiKeyStorage>((ref) {
  return ApiKeyStorage();
});

class ApiKeyStorage {
  static const String _key = 'groq_api_key';

  Future<void> saveApiKey(String apiKey) async {
    // في الإنتاج: استخدم flutter_secure_storage
    // final storage = FlutterSecureStorage();
    // await storage.write(key: _key, value: apiKey);
    
    // مؤقتاً: SharedPreferences
    final prefs = await _getPrefs();
    await prefs.setString(_key, apiKey);
  }

  Future<String?> getApiKey() async {
    final prefs = await _getPrefs();
    return prefs.getString(_key);
  }

  Future<void> deleteApiKey() async {
    final prefs = await _getPrefs();
    await prefs.remove(_key);
  }

  Future<dynamic> _getPrefs() async {
    // Placeholder - in production use SharedPreferences.getInstance()
    return _MockPrefs();
  }
}

// Mock for demonstration
class _MockPrefs {
  static final Map<String, String> _data = {};
  
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }
  
  String? getString(String key) => _data[key];
  
  Future<void> remove(String key) async {
    _data.remove(key);
  }
}

// ============================================
// Conversation History Provider
// ============================================

class ConversationHistory {
  final List<Conversation> conversations;

  ConversationHistory({this.conversations = const []});
}

class Conversation {
  final String id;
  final String title;
  final DateTime createdAt;
  final List<ChatMessage> messages;

  Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.messages,
  });
}

final conversationHistoryProvider =
    StateProvider<ConversationHistory>((ref) {
  return ConversationHistory();
});

// ============================================
// Assistant Settings Provider
// ============================================

class AssistantSettings {
  final String voiceName;
  final bool voiceEnabled;
  final bool autoSuggestions;
  final bool darkMode;
  final String language;

  const AssistantSettings({
    this.voiceName = 'default',
    this.voiceEnabled = false,
    this.autoSuggestions = true,
    this.darkMode = false,
    this.language = 'ar',
  });

  AssistantSettings copyWith({
    String? voiceName,
    bool? voiceEnabled,
    bool? autoSuggestions,
    bool? darkMode,
    String? language,
  }) {
    return AssistantSettings(
      voiceName: voiceName ?? this.voiceName,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      autoSuggestions: autoSuggestions ?? this.autoSuggestions,
      darkMode: darkMode ?? this.darkMode,
      language: language ?? this.language,
    );
  }
}

final assistantSettingsProvider =
    StateProvider<AssistantSettings>((ref) {
  return const AssistantSettings();
});
