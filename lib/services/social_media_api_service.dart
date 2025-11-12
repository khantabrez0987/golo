import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../models/content.dart';
import 'oauth_service.dart';

class SocialMediaApiService {
  static final Dio _dio = Dio();

  /// Post content to Twitter/X using API
  static Future<bool> postToTwitterAPI(GeneratedContent content) async {
    try {
      final token = await OAuthService.getAccessToken(SocialPlatform.twitter);
      if (token == null) {
        return false;
      }

      final response = await _dio.post(
        '${AppConfig.twitterApiBaseUrl}/tweets',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'text': content.text,
        },
      );

      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  /// Post content to Instagram using Graph API
  static Future<bool> postToInstagramAPI(GeneratedContent content) async {
    try {
      final token = await OAuthService.getAccessToken(SocialPlatform.instagram);
      if (token == null) {
        return false;
      }

      // Instagram requires image container creation first
      // This is a simplified version - full implementation requires image upload
      final response = await _dio.post(
        '${AppConfig.instagramApiBaseUrl}/me/media',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'caption': content.text,
          'media_type': 'IMAGE', // or 'CAROUSEL', 'REELS'
        },
      );

      if (response.statusCode == 200) {
        final creationId = response.data['id'];
        
        // Publish the media
        final publishResponse = await _dio.post(
          '${AppConfig.instagramApiBaseUrl}/me/media_publish',
          options: Options(
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          ),
          data: {
            'creation_id': creationId,
          },
        );

        return publishResponse.statusCode == 200;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Post content to TikTok using API
  static Future<bool> postToTikTokAPI(GeneratedContent content) async {
    try {
      final token = await OAuthService.getAccessToken(SocialPlatform.tiktok);
      if (token == null) {
        return false;
      }

      // TikTok video upload is more complex - requires video file
      // This is a placeholder for the API structure
      final response = await _dio.post(
        '${AppConfig.tiktokApiBaseUrl}/post/publish/',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'post_info': {
            'title': content.text,
            'privacy_level': 'PUBLIC_TO_EVERYONE',
            'disable_duet': false,
            'disable_comment': false,
            'disable_stitch': false,
            'video_cover_timestamp_ms': 1000,
          },
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Post to multiple platforms using API
  static Future<Map<SocialPlatform, bool>> postToPlatformsAPI({
    required GeneratedContent content,
    required List<SocialPlatform> platforms,
  }) async {
    final results = <SocialPlatform, bool>{};

    for (final platform in platforms) {
      bool success = false;
      try {
        switch (platform) {
          case SocialPlatform.twitter:
            success = await postToTwitterAPI(content);
            break;
          case SocialPlatform.instagram:
            success = await postToInstagramAPI(content);
            break;
          case SocialPlatform.tiktok:
            success = await postToTikTokAPI(content);
            break;
        }
      } catch (e) {
        success = false;
      }
      results[platform] = success;
    }

    return results;
  }
}
