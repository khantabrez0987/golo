import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/content.dart';
import '../providers/content_provider.dart';
import '../services/oauth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  @override
  Widget build(BuildContext context) {
    return _buildSettingsContent(context);
  }

  Widget _buildSettingsContent(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Niche Selection
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Niche',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select your niche to generate relevant content',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Consumer<ContentProvider>(
                    builder: (context, provider, _) {
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: Niche.values.map((niche) {
                          final isSelected = provider.selectedNiche == niche;
                          return FilterChip(
                            label: Text(niche.name.toUpperCase()),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                provider.setNiche(niche);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Niche set to ${niche.name}'),
                                  ),
                                );
                              }
                            },
                            selectedColor: Theme.of(context).colorScheme.primaryContainer,
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Social Media Connections
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Social Media Connections',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Connect your accounts to post directly',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                  const SizedBox(height: 16),
                  ...SocialPlatform.values.map((platform) {
                    return FutureBuilder<bool>(
                      future: OAuthService.isAuthenticated(platform),
                      builder: (context, snapshot) {
                        final isConnected = snapshot.data ?? false;
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(platform.icon),
                          ),
                          title: Text(platform.name),
                          subtitle: Text(isConnected ? 'Connected' : 'Tap to connect'),
                          trailing: isConnected
                              ? IconButton(
                                  icon: const Icon(Icons.check_circle, color: Colors.green),
                                  onPressed: () async {
                                    await OAuthService.logout(platform);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('${platform.name} disconnected')),
                                      );
                                      setState(() {});
                                    }
                                  },
                                )
                              : const Icon(Icons.chevron_right),
                          onTap: () async {
                            if (!isConnected) {
                              await _connectPlatform(context, platform);
                            }
                          },
                        );
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // App Info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Version'),
                    subtitle: const Text('1.0.0'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Terms of Service'),
                    onTap: () {
                      // Show terms
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy Policy'),
                    onTap: () {
                      // Show privacy policy
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _connectPlatform(BuildContext context, SocialPlatform platform) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    bool success = false;
    try {
      switch (platform) {
        case SocialPlatform.twitter:
          success = await OAuthService.authenticateTwitter();
          break;
        case SocialPlatform.instagram:
          success = await OAuthService.authenticateInstagram();
          break;
        case SocialPlatform.tiktok:
          success = await OAuthService.authenticateTikTok();
          break;
      }
    } catch (e) {
      success = false;
    }

    if (context.mounted) {
      Navigator.pop(context); // Close loading dialog

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${platform.name} connected successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {}); // Refresh UI
      } else {
        _showConnectionDialog(context, platform);
      }
    }
  }

  void _showConnectionDialog(BuildContext context, SocialPlatform platform) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Connect ${platform.name}'),
        content: Text(
          'To connect ${platform.name}, you\'ll need to:\n\n'
          '1. Create a developer account\n'
          '2. Get API credentials\n'
          '3. Configure OAuth in .env file\n'
          '4. Authorize the app\n\n'
          'Note: Full API integration requires developer access to each platform.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Check README for ${platform.name} setup instructions'),
                ),
              );
            },
            child: const Text('Learn More'),
          ),
        ],
      ),
    );
  }
}

