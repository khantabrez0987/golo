import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/content.dart';

class OAuthService {
  static const String _twitterTokenKey = 'twitter_access_token';
  static const String _twitterRefreshTokenKey = 'twitter_refresh_token';
  static const String _instagramTokenKey = 'instagram_access_token';
  static const String _tiktokTokenKey = 'tiktok_access_token';

  static final FlutterAppAuth _appAuth = FlutterAppAuth();

  /// Authenticate with Twitter/X
  static Future<bool> authenticateTwitter() async {
    try {
      // Twitter OAuth 2.0 flow
      final result = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          AppConfig.twitterApiKey ?? '',
          'com.viralcontent://callback',
          discoveryUrl: 'https://twitter.com/i/oauth2/authorize',
          scopes: ['tweet.read', 'tweet.write', 'users.read', 'offline.access'],
        ),
      );

      if (result != null && result.accessToken != null) {
        await _saveToken(_twitterTokenKey, result.accessToken!);
        if (result.refreshToken != null) {
          await _saveToken(_twitterRefreshTokenKey, result.refreshToken!);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Authenticate with Instagram
  static Future<bool> authenticateInstagram() async {
    try {
      if (AppConfig.instagramAppId == null) {
        return false;
      }

      final result = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          AppConfig.instagramAppId!,
          AppConfig.instagramRedirectUri ?? 'com.viralcontent://instagram-callback',
          discoveryUrl: 'https://www.facebook.com/.well-known/openid_configuration/',
          scopes: ['instagram_basic', 'instagram_content_publish', 'pages_read_engagement'],
        ),
      );

      if (result != null && result.accessToken != null) {
        await _saveToken(_instagramTokenKey, result.accessToken!);
        if (result.refreshToken != null) {
          await _saveToken('${_instagramTokenKey}_refresh', result.refreshToken!);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Authenticate with TikTok
  static Future<bool> authenticateTikTok() async {
    try {
      if (AppConfig.tiktokClientKey == null) {
        return false;
      }

      final result = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          AppConfig.tiktokClientKey!,
          AppConfig.tiktokRedirectUri ?? 'com.viralcontent://tiktok-callback',
          discoveryUrl: 'https://www.tiktok.com/.well-known/openid_configuration/',
          scopes: ['user.info.basic', 'video.upload', 'video.publish'],
        ),
      );

      if (result != null && result.accessToken != null) {
        await _saveToken(_tiktokTokenKey, result.accessToken!);
        if (result.refreshToken != null) {
          await _saveToken('${_tiktokTokenKey}_refresh', result.refreshToken!);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get access token for platform
  static Future<String?> getAccessToken(SocialPlatform platform) async {
    final key = _getTokenKey(platform);
    return await _getToken(key);
  }

  /// Check if platform is authenticated
  static Future<bool> isAuthenticated(SocialPlatform platform) async {
    final token = await getAccessToken(platform);
    return token != null && token.isNotEmpty;
  }

  /// Refresh access token
  static Future<bool> refreshToken(SocialPlatform platform) async {
    try {
      final refreshTokenKey = '${_getTokenKey(platform)}_refresh';
      final refreshToken = await _getToken(refreshTokenKey);
      
      if (refreshToken == null) {
        return false;
      }

      // Implement token refresh logic based on platform
      // This is simplified - actual implementation depends on each platform's API
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Logout from platform
  static Future<void> logout(SocialPlatform platform) async {
    final key = _getTokenKey(platform);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
    await prefs.remove('${key}_refresh');
  }

  static String _getTokenKey(SocialPlatform platform) {
    switch (platform) {
      case SocialPlatform.twitter:
        return _twitterTokenKey;
      case SocialPlatform.instagram:
        return _instagramTokenKey;
      case SocialPlatform.tiktok:
        return _tiktokTokenKey;
    }
  }

  static Future<void> _saveToken(String key, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, token);
  }

  static Future<String?> _getToken(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  /// Generate PKCE code verifier and challenge
  static Map<String, String> generatePKCE() {
    final verifier = _generateCodeVerifier();
    final challenge = _generateCodeChallenge(verifier);
    return {
      'code_verifier': verifier,
      'code_challenge': challenge,
    };
  }

  static String _generateCodeVerifier() {
    final random = List<int>.generate(32, (i) => 65 + (i % 26));
    return base64UrlEncode(random);
  }

  static String _generateCodeChallenge(String verifier) {
    final bytes = utf8.encode(verifier);
    final digest = sha256.convert(bytes);
    return base64UrlEncode(digest.bytes);
  }
}

