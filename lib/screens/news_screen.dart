import 'package:flutter/material.dart';

import '../services/youtube_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_surface.dart';
import '../widgets/heat_ui.dart';
import '../widgets/main_navigation.dart';
import 'video_player_screen.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final _controller = TextEditingController();
  late Future<List<VideoItem>> _future;

  static const List<String> chips = [
    'El Niño',
    'Heat wave',
    'Drought',
    'PAGASA',
    'Water shortage',
  ];

  @override
  void initState() {
    super.initState();
    _future = YoutubeService.search('El Niño Philippines');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String q) {
    if (q.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _future = YoutubeService.search(q.trim());
    });
  }

  void _retry() {
    _search(
      _controller.text.trim().isEmpty
          ? 'El Niño Philippines'
          : _controller.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HeatScreen(
      title: 'News & Videos',
      subtitle: 'Updates, explainers, and preparedness media',
      bottomNavigationBar: const MainNavigationBar(currentTab: MainTab.updates),
      centerContent: true,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: GlassSurface(
              borderRadius: BorderRadius.circular(20),
              blurSigma: 10,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: Column(
                  children: [
                    TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _search,
                      decoration: InputDecoration(
                        hintText: 'Search weather news and videos',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          tooltip: 'Search',
                          icon: const Icon(Icons.arrow_forward_rounded),
                          onPressed: () => _search(_controller.text),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 34,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: chips
                            .map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ActionChip(
                                  label: Text(c),
                                  onPressed: () => _search('$c Philippines'),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<VideoItem>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const HeatLoading(message: 'Loading videos');
                }
                if (snapshot.hasError) {
                  return HeatMessage(
                    icon: Icons.wifi_off_rounded,
                    title: 'Videos are unavailable',
                    message:
                        'Could not load videos. Check your connection and try again.\n\n${snapshot.error}',
                    action: FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try again'),
                    ),
                  );
                }

                final videos = snapshot.data!;
                if (videos.isEmpty) {
                  return HeatMessage(
                    icon: Icons.video_library_outlined,
                    title: 'No results found',
                    message: 'Try a different search term or one of the suggested topics above.',
                    action: OutlinedButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Search again'),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  itemCount: videos.length,
                  itemBuilder: (context, i) {
                    final v = videos[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassSurface(
                        borderRadius: BorderRadius.circular(20),
                        blurSigma: 10,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VideoPlayerScreen(video: v),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.network(
                                        v.thumbnail,
                                        fit: BoxFit.cover,
                                        webHtmlElementStrategy:
                                            WebHtmlElementStrategy.fallback,
                                        errorBuilder: (_, _, _) => ColoredBox(
                                          color: theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                          child: Icon(
                                            Icons.videocam_off_outlined,
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(
                                              alpha: 0.45,
                                            ),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white.withValues(
                                                alpha: 0.6,
                                              ),
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.play_arrow_rounded,
                                            color: Colors.white,
                                            size: 30,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  13,
                                  11,
                                  13,
                                  13,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      v.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            height: 1.25,
                                          ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.smart_display_outlined,
                                          size: 14,
                                          color: AppColors.secondary,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            v.channel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(fontSize: 11),
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
