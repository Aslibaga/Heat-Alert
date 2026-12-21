import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_keys.dart';

class VideoItem {
  final String id;
  final String title;
  final String channel;
  final String thumbnail;

  const VideoItem(this.id, this.title, this.channel, this.thumbnail);
}

class YoutubeService {
  // Remembers results so repeat searches don't use up daily quota
  static final Map<String, List<VideoItem>> _cache = {};

  static String _clean(String s) => s
      .replaceAll('&amp;', '&')
      .replaceAll('&#39;', "'")
      .replaceAll('&quot;', '"')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');

  static Future<List<VideoItem>> search(String query) async {
    final cacheKey = query.trim().toLowerCase();
    if (_cache.containsKey(cacheKey)) return _cache[cacheKey]!;

    // Only videos from the last 60 days, newest first
    final since = DateTime.now().toUtc().subtract(const Duration(days: 60));

    final uri = Uri.https('www.googleapis.com', '/youtube/v3/search', {
      'part': 'snippet',
      'type': 'video',
      'maxResults': '10',
      'q': query,
      'order': 'date',
      'publishedAfter': since.toIso8601String(),
      'regionCode': 'PH',
      'videoEmbeddable': 'true',
      'safeSearch': 'strict',
      'key': ApiKeys.youtube,
    });

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception(
        'YouTube request failed (${res.statusCode}). Check your API key or daily quota.',
      );
    }

    final items = jsonDecode(res.body)['items'] as List;
    final videos = items.map((i) {
      final s = i['snippet'];
      return VideoItem(
        i['id']['videoId'],
        _clean(s['title']),
        _clean(s['channelTitle']),
        s['thumbnails']['medium']['url'],
      );
    }).toList();

    _cache[cacheKey] = videos;
    return videos;
  }
}
