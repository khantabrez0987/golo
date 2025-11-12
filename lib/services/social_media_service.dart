import 'package:url_launcher/url_launcher.dart';
import '../models/content.dart';
import 'oauth_service.dart';
import 'social_media_api_service.dart';
import 'background_scheduler_service.dart';

class SocialMediaService {
  /// Post content to Twitter/X - tries API first, falls back to URL scheme
  static Future<bool> postToTwitter(GeneratedContent content) async {
    // Try API first if authenticated
    final isAuthenticated = await OAuthService.isAuthenticated(SocialPlatform.twitter);
    if (isAuthenticated) {
      final success = await SocialMediaApiService.postToTwitterAPI(content);
      if (success) return true;
    }

    // Fallback to URL scheme
    try {
      final text = Uri.encodeComponent(content.text);
      final url = Uri.parse('https://twitter.com/intent/tweet?text=$text');
      
      if (await canLaunchUrl(url)) {
        return await launchUrl(url, mode: LaunchMode.externalApplication);
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Post content to Instagram - tries API first, falls back to URL scheme
  static Future<bool> postToInstagram(GeneratedContent content) async {
    // Try API first if authenticated
    final isAuthenticated = await OAuthService.isAuthenticated(SocialPlatform.instagram);
    if (isAuthenticated) {
      final success = await SocialMediaApiService.postToInstagramAPI(content);
      if (success) return true;
    }

    // Fallback to URL scheme
    try {
      final url = Uri.parse('instagram://');
      
      if (await canLaunchUrl(url)) {
        return await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        return await launchUrl(
          Uri.parse('https://www.instagram.com'),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      return false;
    }
  }

  /// Post content to TikTok - tries API first, falls back to URL scheme
  static Future<bool> postToTikTok(GeneratedContent content) async {
    // Try API first if authenticated
    final isAuthenticated = await OAuthService.isAuthenticated(SocialPlatform.tiktok);
    if (isAuthenticated) {
      final success = await SocialMediaApiService.postToTikTokAPI(content);
      if (success) return true;
    }

    // Fallback to URL scheme
    try {
      final url = Uri.parse('tiktok://');
      
      if (await canLaunchUrl(url)) {
        return await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        return await launchUrl(
          Uri.parse('https://www.tiktok.com'),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      return false;
    }
  }

  /// Post to multiple platforms
  static Future<Map<SocialPlatform, bool>> postToPlatforms({
    required GeneratedContent content,
    required List<SocialPlatform> platforms,
  }) async {
    // Try API first for authenticated platforms
    final authenticatedPlatforms = <SocialPlatform>[];
    for (final platform in platforms) {
      if (await OAuthService.isAuthenticated(platform)) {
        authenticatedPlatforms.add(platform);
      }
    }

    if (authenticatedPlatforms.isNotEmpty) {
      final apiResults = await SocialMediaApiService.postToPlatformsAPI(
        content: content,
        platforms: authenticatedPlatforms,
      );

      // For non-authenticated platforms, use URL scheme
      final results = <SocialPlatform, bool>{...apiResults};
      for (final platform in platforms) {
        if (!authenticatedPlatforms.contains(platform)) {
          bool success = false;
          switch (platform) {
            case SocialPlatform.twitter:
              success = await postToTwitter(content);
              break;
            case SocialPlatform.instagram:
              success = await postToInstagram(content);
              break;
            case SocialPlatform.tiktok:
              success = await postToTikTok(content);
              break;
          }
          results[platform] = success;
        }
      }
      return results;
    }

    // All platforms use URL scheme
    final results = <SocialPlatform, bool>{};
    for (final platform in platforms) {
      bool success = false;
      switch (platform) {
        case SocialPlatform.twitter:
          success = await postToTwitter(content);
          break;
        case SocialPlatform.instagram:
          success = await postToInstagram(content);
          break;
        case SocialPlatform.tiktok:
          success = await postToTikTok(content);
          break;
      }
      results[platform] = success;
    }
    
    return results;
  }

  /// Schedule a post using background scheduler
  static Future<bool> schedulePost(ScheduledPost post) async {
    return await BackgroundSchedulerService.schedulePost(post);
  }
}

