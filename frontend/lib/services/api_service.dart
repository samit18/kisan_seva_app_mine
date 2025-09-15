import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/message.dart';
import '../models/api_response.dart';

class ApiService extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  /// Health check endpoint
  Future<bool> checkHealth() async {
    try {
      _setError(null);
      final response = await http.get(
        Uri.parse('${AppConfig.apiBaseUrl}/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: 10));
      
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Health check failed: $e');
      return false;
    }
  }

  /// Send text message to AI
  Future<ChatResponse?> sendTextMessage({
    required String userId,
    required String message,
    String language = 'kn',
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      final response = await http.post(
        Uri.parse('${AppConfig.apiBaseUrl}/api/chat/text'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'message': message,
          'language': language,
        }),
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ChatResponse.fromJson(data);
      } else {
       _setError('സർവർ പിശക്: ${response.statusCode}');

      }
      return null;
    } catch (e) {
      debugPrint('Text message error: $e');
     _setError('സന്ദേശം അയയ്ക്കുന്നതിൽ പിഴവ്');

      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Send voice message to AI (simulated for demo)
  Future<VoiceResponse?> sendVoiceMessage({
    required String userId,
    required File audioFile,
    String language = 'kn-IN',
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      // Simulate processing delay
      await Future.delayed(Duration(seconds: 2));
      
      // Return demo response
      return VoiceResponse(
       transcript: 'നന്ദി, നിങ്ങളുടെ ശബ്ദ സന്ദേശം സ്വീകരിച്ചു',
response: 'നമസ്കാരം! കൃഷി സംബന്ധിച്ച ഏത് സഹായത്തിനും ഞാൻ ഇവിടെ ഉണ്ടായിരുന്നു.',

        conversationId: 'demo_conversation_${DateTime.now().millisecondsSinceEpoch}',
        audioUrl: null,
      );
    } catch (e) {
      debugPrint('Voice message error: $e');
     _setError('ശബ്ദ സന്ദേശം പ്രോസസ്സ് ചെയ്യുന്നതിൽ പിഴവ്');

      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Send image for disease diagnosis (simulated for demo)
  Future<ImageDiagnosisResponse?> sendImageMessage({
    required String userId,
    required File imageFile,
    String plantType = '',
    String symptomsDescription = '',
    String message = 'ഈ സസ്യത്തിന്റെ പ്രശ്നം തിരിച്ചറിയുക',

  }) async {
    try {
      _setLoading(true);
      _setError(null);

      // Simulate processing delay
      await Future.delayed(Duration(seconds: 3));
      
      // Return demo response
      return ImageDiagnosisResponse(
        diagnosis: 'സസ്യത്തിന്റെ ഇലകളിൽ ചെറിയ നനവുകൾ കാണപ്പെടുന്നു',
treatment: [
  'സസ്യസംരക്ഷണ ഓർഗാനിക് കീടനാശകങ്ങൾ ഉപയോഗിക്കുക',
  'വെള്ളത്തിന്റെ അളവ് കുറയ്ക്കുക',
  'മണ്ണിന്റെ ഉള്ളിലെ ഘടകങ്ങൾ മെച്ചപ്പെടുത്തുക',
],

        
        confidence: 85.0,
      );
    } catch (e) {
      debugPrint('Image message error: $e');
    _setError('ചിത്ര വിശകലനത്തിൽ പിഴവ്');

      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Get conversation history (demo data)
  Future<List<Message>> getConversationHistory(String userId) async {
    try {
      _setError(null);
      
      // Return demo conversation history
      await Future.delayed(Duration(seconds: 1));
      
      return [
        Message(
          id: '1',
          content: 'നമസ്കാരം! കിസാൻ AI-യിൽ സ്വാഗതം',

          role: MessageRole.assistant,
          timestamp: DateTime.now().subtract(Duration(minutes: 5)),
        ),
        Message(
          id: '2',
         content: 'നന്ദി',

          role: MessageRole.user,
          timestamp: DateTime.now().subtract(Duration(minutes: 3)),
        ),
      ];
    } catch (e) {
      debugPrint('Get history error: $e');
      return [];
    }
  }

  /// Get market prices (demo data)
  Future<MarketPriceResponse?> getMarketPrices({
    required String commodity,
    String location = 'Karnataka',
  }) async {
    try {
      _setError(null);
      await Future.delayed(Duration(seconds: 2));
      
      return MarketPriceResponse(
        commodity: commodity,
        currentPrice: 2500.0,
      unit: 'ഓരോ ക്വിന്റലിനും',
market: location,
trend: 'സ്ഥിരം',
       recommendation: 'വിൽപ്പനക്ക് മികച്ച സമയം',

        updatedAt: DateTime.now().toIso8601String(),
      );
    } catch (e) {
      debugPrint('Market prices error: $e');
      return null;
    }
  }

  /// Search government schemes (demo data)
  Future<GovernmentSchemeResponse?> searchSchemes({
    required String query,
    String farmerCategory = 'small',
  }) async {
    try {
      _setError(null);
      await Future.delayed(Duration(seconds: 1));
      
      return GovernmentSchemeResponse(
  schemeName: 'പ്രധാനമന്ത്രി കിസാൻ സുമാൻ निधി',
  description: 'ചെറിയതും കുറവുമായ മിക്ക കർഷകർക്കും വാർഷിക സാമ്പത്തിക സഹായം',
  benefits: [
    'വാർഷികം ₹6000 നേരിട്ട് ലാഭമാറ്റം',
    'മൂന്ന് സമാന കিস্তികളായി വിതരണം',
  ],
  eligibility: [
    '2 ഹെക്ടർ വരെ ഭൂമി ഉള്ള കർഷക കുടുംബങ്ങൾ',
  ],
  applicationProcess: [
    'ഓൺലൈനിൽ അപേക്ഷ സമർപ്പിക്കുക',
    'ആവശ്യമായ രേഖകൾ അപ്‌ലോഡ് ചെയ്യുക',
  ],
);
} catch (e) {
  debugPrint('Schemes search error: $e');
  return null;
}
  }


  /// Update user context (demo)
  Future<bool> updateUserContext({
    required String userId,
    Map<String, dynamic>? context,
  }) async {
    try {
      _setError(null);
      await Future.delayed(Duration(milliseconds: 500));
      return true;
    } catch (e) {
      debugPrint('Update context error: $e');
      return false;
    }
  }

  void clearError() {
    _setError(null);
  }
}
