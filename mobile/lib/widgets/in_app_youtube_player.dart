import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../services/youtube_helper.dart';
import 'link_launcher.dart';

/// Resilient Android WebView YouTube player:
/// 1. Configures AndroidWebViewController autoplay/media gesture + Chrome mobile UA
/// 2. Hosts YouTube IFrame API under https://sahichayan.onrender.com (real Referer/origin)
///    avoiding YouTube Error 153 / 150
/// 3. Automatically switches to in-app m.youtube.com/watch?v=... if any embed error fires
/// 4. Provides a 1-tap toggle between Embed Player and Full Mobile Web Player
class InAppYoutubePlayer extends StatefulWidget {
  const InAppYoutubePlayer({
    super.key,
    required this.videoId,
    this.title = 'Career Video',
  });

  final String videoId;
  final String title;

  @override
  State<InAppYoutubePlayer> createState() => _InAppYoutubePlayerState();
}

class _InAppYoutubePlayerState extends State<InAppYoutubePlayer> {
  static const String _chromeMobileUa =
      'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36';

  late final WebViewController _controller;
  bool _isLoading = true;
  bool _useMobileWebMode = false;
  bool _autoSwitched = false;

  @override
  void initState() {
    super.initState();
    _initController();
    _loadVideo();
  }

  @override
  void didUpdateWidget(covariant InAppYoutubePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      _autoSwitched = false;
      _useMobileWebMode = false;
      _loadVideo();
    }
  }

  void _initController() {
    const params = PlatformWebViewControllerCreationParams();
    final ctrl = WebViewController.fromPlatformCreationParams(params);

    if (ctrl.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(kDebugMode);
      (ctrl.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    ctrl
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(_chromeMobileUa)
      ..setBackgroundColor(const Color(0xFF0F172A))
      ..addJavaScriptChannel(
        'YtBridge',
        onMessageReceived: (JavaScriptMessage msg) {
          if (msg.message.startsWith('error:') && !_useMobileWebMode && mounted) {
            setState(() {
              _useMobileWebMode = true;
              _autoSwitched = true;
            });
            _loadVideo();
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (err) {
            if (err.isForMainFrame == true && !_useMobileWebMode && mounted) {
              setState(() {
                _useMobileWebMode = true;
                _autoSwitched = true;
              });
              _loadVideo();
            }
          },
          onNavigationRequest: (NavigationRequest req) {
            final url = req.url;
            if (url.startsWith('http://') || url.startsWith('https://')) {
              return NavigationDecision.navigate;
            }
            // Intercept intent:// or vnd.youtube: schemes cleanly instead of ERR_UNKNOWN_URL_SCHEME
            LinkLauncher.openUrl(
              context,
              YoutubeHelper.getYoutubeWatchUrl(widget.videoId),
            );
            return NavigationDecision.prevent;
          },
        ),
      );

    _controller = ctrl;
  }

  void _loadVideo() {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final id = YoutubeHelper.extractYoutubeId(widget.videoId) ??
        YoutubeHelper.fallbackVideoId;

    if (_useMobileWebMode) {
      _controller.loadRequest(
        Uri.parse('https://m.youtube.com/watch?v=$id'),
        headers: const {'Referer': 'https://m.youtube.com/'},
      );
      return;
    }

    final escapedTitle = widget.title.replaceAll('"', '').replaceAll("'", '');
    final html = '''
<!DOCTYPE html>
<html>
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
    <style>
      html, body {
        margin: 0; padding: 0; width: 100%; height: 100%;
        background: #0f172a; overflow: hidden;
      }
      #player { width: 100%; height: 100%; border: 0; }
    </style>
  </head>
  <body>
    <iframe
      id="player"
      title="$escapedTitle"
      src="https://www.youtube.com/embed/$id?enablejsapi=1&playsinline=1&rel=0&modestbranding=1&origin=${AppConfig.apiBaseUrl}"
      referrerpolicy="strict-origin-when-cross-origin"
      allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
      allowfullscreen>
    </iframe>
    <script>
      window.addEventListener('message', function(ev) {
        try {
          var data = typeof ev.data === 'string' ? JSON.parse(ev.data) : ev.data;
          if (data && data.event === 'onError' && window.YtBridge) {
            window.YtBridge.postMessage('error:' + data.info);
          }
        } catch (_) {}
      });
      var tag = document.createElement('script');
      tag.src = "https://www.youtube.com/iframe_api";
      var firstScriptTag = document.getElementsByTagName('script')[0];
      if (firstScriptTag && firstScriptTag.parentNode) {
        firstScriptTag.parentNode.insertBefore(tag, firstScriptTag);
      }
      function onYouTubeIframeAPIReady() {
        try {
          new YT.Player('player', {
            events: {
              'onError': function(e) {
                if (window.YtBridge) window.YtBridge.postMessage('error:' + e.data);
              }
            }
          });
        } catch (_) {}
      }
    </script>
  </body>
</html>
''';
    _controller.loadHtmlString(html, baseUrl: AppConfig.apiBaseUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: _useMobileWebMode ? 16 / 11 : 16 / 9,
            child: Stack(
              children: [
                Container(color: AppTheme.inkPrimary),
                WebViewWidget(controller: _controller),
                if (_isLoading)
                  const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                _useMobileWebMode
                    ? (_autoSwitched
                        ? 'Switched to Mobile YouTube mode (bypassed embed restriction)'
                        : 'Playing inside Mobile YouTube Web Player')
                    : 'Embed Player active • Tap toggle if video shows playback error',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.inkMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _autoSwitched = false;
                  _useMobileWebMode = !_useMobileWebMode;
                });
                _loadVideo();
              },
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                backgroundColor: AppTheme.bgMuted,
                foregroundColor: AppTheme.inkPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Icon(
                _useMobileWebMode
                    ? Icons.picture_in_picture_alt_rounded
                    : Icons.ondemand_video_rounded,
                size: 14,
              ),
              label: Text(
                _useMobileWebMode ? 'Embed Player' : 'Mobile YT Mode',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
