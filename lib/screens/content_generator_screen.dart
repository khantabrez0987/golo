import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/content.dart';
import '../providers/content_provider.dart';
import '../services/trending_topics_service.dart';

class ContentGeneratorScreen extends StatefulWidget {
  const ContentGeneratorScreen({super.key});

  @override
  State<ContentGeneratorScreen> createState() => _ContentGeneratorScreenState();
}

class _ContentGeneratorScreenState extends State<ContentGeneratorScreen> {
  ContentType _selectedType = ContentType.tweet;
  Niche? _selectedNiche;
  List<String> _trendingTopics = [];
  bool _loadingTopics = false;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<ContentProvider>(context, listen: false);
    _selectedNiche = provider.selectedNiche;
    _loadTrendingTopics();
  }

  Future<void> _loadTrendingTopics() async {
    if (_selectedNiche == null) return;
    
    setState(() {
      _loadingTopics = true;
    });

    try {
      final topics = await TrendingTopicsService.getTrendingTopicsForNiche(
        _selectedNiche!,
      );
      setState(() {
        _trendingTopics = topics;
      });
    } finally {
      setState(() {
        _loadingTopics = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Content'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Content Type Selection
            Text(
              'Content Type',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _TypeChip(
                    type: ContentType.tweet,
                    label: 'Tweet',
                    icon: Icons.chat_bubble_outline,
                    selected: _selectedType == ContentType.tweet,
                    onTap: () => setState(() => _selectedType = ContentType.tweet),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TypeChip(
                    type: ContentType.reel,
                    label: 'Reel',
                    icon: Icons.video_library_outlined,
                    selected: _selectedType == ContentType.reel,
                    onTap: () => setState(() => _selectedType = ContentType.reel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TypeChip(
                    type: ContentType.meme,
                    label: 'Meme',
                    icon: Icons.image_outlined,
                    selected: _selectedType == ContentType.meme,
                    onTap: () => setState(() => _selectedType = ContentType.meme),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Niche Selection
            Text(
              'Niche',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Niche.values.map((niche) {
                return FilterChip(
                  label: Text(niche.name.toUpperCase()),
                  selected: _selectedNiche == niche,
                  onSelected: (selected) {
                    setState(() {
                      _selectedNiche = selected ? niche : null;
                    });
                    if (selected) {
                      _loadTrendingTopics();
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Trending Topics
            if (_selectedNiche != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Trending Topics',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (_loadingTopics)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _loadTrendingTopics,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_trendingTopics.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _trendingTopics.map((topic) {
                    return Chip(
                      label: Text(topic),
                      avatar: const Icon(Icons.trending_up, size: 16),
                    );
                  }).toList(),
                )
              else if (!_loadingTopics)
                const Text('No trending topics available'),
            ],

            const SizedBox(height: 32),

            // Generate Button
            Consumer<ContentProvider>(
              builder: (context, provider, _) {
                return Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: provider.isGenerating || _selectedNiche == null
                            ? null
                            : () => _generateContent(provider),
                        icon: provider.isGenerating
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Icon(Icons.auto_awesome),
                        label: Text(
                          provider.isGenerating
                              ? 'Generating...'
                              : 'Generate Content',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: provider.isGenerating || _selectedNiche == null
                            ? null
                            : () => _generateMultiple(provider),
                        icon: const Icon(Icons.auto_awesome_outlined),
                        label: const Text('Generate 3 Variations'),
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // Generated Content List
            Consumer<ContentProvider>(
              builder: (context, provider, _) {
                if (provider.generatedContent.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No content generated yet'),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Generated Content',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ...provider.generatedContent.map((content) {
                      return _GeneratedContentCard(content: content);
                    }),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateContent(ContentProvider provider) async {
    if (_selectedNiche == null) return;

    await provider.generateContent(
      type: _selectedType,
      niche: _selectedNiche,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Content generated successfully!')),
      );
    }
  }

  Future<void> _generateMultiple(ContentProvider provider) async {
    if (_selectedNiche == null) return;

    await provider.generateMultipleContent(
      type: _selectedType,
      niche: _selectedNiche,
      count: 3,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('3 content variations generated!')),
      );
    }
  }
}

class _TypeChip extends StatelessWidget {
  final ContentType type;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.type,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GeneratedContentCard extends StatelessWidget {
  final GeneratedContent content;

  const _GeneratedContentCard({required this.content});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ContentProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(content.type.name.toUpperCase()),
                  backgroundColor: _getTypeColor(content.type).withAlpha(51),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(content.niche.name.toUpperCase()),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              content.text,
              style: const TextStyle(fontSize: 16),
            ),
            if (content.trendingTopics.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: content.trendingTopics.map((topic) {
                  return Chip(
                    label: Text(
                      topic,
                      style: const TextStyle(fontSize: 11),
                    ),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showPostDialog(context, provider),
                  icon: const Icon(Icons.send),
                  label: const Text('Post Now'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _showScheduleDialog(context, provider),
                  icon: const Icon(Icons.schedule),
                  label: const Text('Schedule'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(ContentType type) {
    switch (type) {
      case ContentType.tweet:
        return Colors.blue;
      case ContentType.reel:
        return Colors.purple;
      case ContentType.meme:
        return Colors.orange;
    }
  }

  void _showPostDialog(BuildContext context, ContentProvider provider) {
    final selectedPlatforms = <SocialPlatform>[];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Select Platforms'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: SocialPlatform.values.map((platform) {
              return CheckboxListTile(
                title: Text(platform.name),
                value: selectedPlatforms.contains(platform),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      selectedPlatforms.add(platform);
                    } else {
                      selectedPlatforms.remove(platform);
                    }
                  });
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedPlatforms.isEmpty
                  ? null
                  : () async {
                      Navigator.pop(context);
                      final results = await provider.postContent(
                        content: content,
                        platforms: selectedPlatforms,
                      );
                      if (context.mounted) {
                        final successCount = results.values.where((v) => v).length;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Posted to $successCount/${results.length} platforms',
                            ),
                          ),
                        );
                      }
                    },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }

  void _showScheduleDialog(BuildContext context, ContentProvider provider) {
    DateTime? selectedDate;
    TimeOfDay? selectedTime;
    final selectedPlatforms = <SocialPlatform>[];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Schedule Post'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('Date'),
                  subtitle: Text(
                    selectedDate != null
                        ? DateFormat('MMM dd, yyyy').format(selectedDate!)
                        : 'Select date',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
                ListTile(
                  title: const Text('Time'),
                  subtitle: Text(
                    selectedTime != null
                        ? selectedTime!.format(context)
                        : 'Select time',
                  ),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (time != null) {
                      setState(() => selectedTime = time);
                    }
                  },
                ),
                const Divider(),
                const Text('Select Platforms:'),
                ...SocialPlatform.values.map((platform) {
                  return CheckboxListTile(
                    title: Text(platform.name),
                    value: selectedPlatforms.contains(platform),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          selectedPlatforms.add(platform);
                        } else {
                          selectedPlatforms.remove(platform);
                        }
                      });
                    },
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedDate == null ||
                      selectedTime == null ||
                      selectedPlatforms.isEmpty
                  ? null
                  : () {
                      final scheduledDateTime = DateTime(
                        selectedDate!.year,
                        selectedDate!.month,
                        selectedDate!.day,
                        selectedTime!.hour,
                        selectedTime!.minute,
                      );
                      provider.schedulePost(
                        content: content,
                        platforms: selectedPlatforms,
                        scheduledTime: scheduledDateTime,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Post scheduled successfully!'),
                        ),
                      );
                    },
              child: const Text('Schedule'),
            ),
          ],
        ),
      ),
    );
  }
}

