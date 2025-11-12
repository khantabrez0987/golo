import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  // AI API Keys
  static String? get openAIApiKey => dotenv.env['OPENAI_API_KEY'];
  static String? get anthropicApiKey => dotenv.env['ANTHROPIC_API_KEY'];
  
  // Twitter/X API
  static String? get twitterApiKey => dotenv.env['TWITTER_API_KEY'];
  static String? get twitterApiSecret => dotenv.env['TWITTER_API_SECRET'];
  static String? get twitterBearerToken => dotenv.env['TWITTER_BEARER_TOKEN'];
  
  // Instagram API
  static String? get instagramAppId => dotenv.env['INSTAGRAM_APP_ID'];
  static String? get instagramAppSecret => dotenv.env['INSTAGRAM_APP_SECRET'];
  static String? get instagramRedirectUri => dotenv.env['INSTAGRAM_REDIRECT_URI'];
  
  // TikTok API
  static String? get tiktokClientKey => dotenv.env['TIKTOK_CLIENT_KEY'];
  static String? get tiktokClientSecret => dotenv.env['TIKTOK_CLIENT_SECRET'];
  static String? get tiktokRedirectUri => dotenv.env['TIKTOK_REDIRECT_URI'];
  
  // Google Trends API (using unofficial API or RSS)
  static String? get googleTrendsApiKey => dotenv.env['GOOGLE_TRENDS_API_KEY'];
  
  // AI Provider Selection
  static String get aiProvider => dotenv.env['AI_PROVIDER'] ?? 'openai';
  
  // API Base URLs
  static const String openAIBaseUrl = 'https://api.openai.com/v1';
  static const String anthropicBaseUrl = 'https://api.anthropic.com/v1';
  static const String twitterApiBaseUrl = 'https://api.twitter.com/2';
  static const String instagramApiBaseUrl = 'https://graph.instagram.com';
  static const String tiktokApiBaseUrl = 'https://open.tiktokapis.com/v2';
  
  // Initialize config
  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (e) {
      // .env file doesn't exist, that's okay - app will work without API keys
      // Using template-based generation and URL schemes for social media
    }
  }
}

