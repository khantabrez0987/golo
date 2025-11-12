import '../models/content.dart';
import 'social_media_api_service.dart';
import 'storage_service.dart' as storage;

class BackgroundSchedulerService {
  static const String taskName = 'scheduledPostTask';

  /// Initialize background task handler
  /// Note: WorkManager is temporarily disabled due to build compatibility issues
  /// Scheduled posts will be checked when app launches
  static Future<void> initialize() async {
    // Check for overdue posts on app launch
    await checkAndExecuteOverduePosts();
  }

  /// Schedule a post for background execution
  /// Note: Without WorkManager, posts are saved and checked on app launch
  static Future<bool> schedulePost(ScheduledPost post) async {
    try {
      // Save post to storage
      await storage.StorageService.saveScheduledPost(post);

      // Calculate delay until scheduled time
      final now = DateTime.now();
      final delay = post.scheduledTime.difference(now);

      if (delay.isNegative) {
        // Post is in the past, execute immediately
        return await executePost(post);
      }

      // Without WorkManager, we just save the post
      // It will be checked when the app launches or when user opens scheduled posts
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Cancel a scheduled post
  static Future<void> cancelScheduledPost(String postId) async {
    try {
      await storage.StorageService.deleteScheduledPost(postId);
    } catch (e) {
      // Handle error
    }
  }

  /// Execute a post immediately (public for background tasks)
  static Future<bool> executePost(ScheduledPost post) async {
    try {
      final results = await SocialMediaApiService.postToPlatformsAPI(
        content: post.content,
        platforms: post.platforms,
      );

      // Update post status
      final updatedPost = ScheduledPost(
        id: post.id,
        content: post.content,
        platforms: post.platforms,
        scheduledTime: post.scheduledTime,
        isPosted: true,
        postedAt: DateTime.now(),
      );

      await storage.StorageService.updateScheduledPost(updatedPost);
      return results.values.any((success) => success);
    } catch (e) {
      return false;
    }
  }

  /// Check and execute any overdue posts
  /// This should be called on app launch and when viewing scheduled posts
  static Future<void> checkAndExecuteOverduePosts() async {
    try {
      final posts = await storage.StorageService.getScheduledPosts();
      final now = DateTime.now();

      for (final post in posts) {
        if (!post.isPosted && post.scheduledTime.isBefore(now)) {
          await executePost(post);
        }
      }
    } catch (e) {
      // Handle error
    }
  }
}
