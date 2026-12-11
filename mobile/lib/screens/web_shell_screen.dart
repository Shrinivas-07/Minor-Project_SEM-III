import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../widgets/clearpath_logo.dart';
import '../widgets/link_launcher.dart';

/// Live-synced Android WebView wrapper loading https://sahichayan.vercel.app.
/// Every React/Vite UI/UX update deployed to Vercel reflects immediately on
/// launch without rebuilding or reinstalling the APK.
class WebShellScreen extends StatefulWidget {
  const WebShellScreen({
    super.key,
    this.initialUrl = AppConfig.webAppUrl,
  });

  final String initialUrl;

  @override
  State<WebShellScreen> createState() => _WebShellScreenState();
}

class _WebShellScreenState extends State<WebShellScreen> {
  static const String _chromeMobileUa =
      'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36';

  late final WebViewController _controller;
  int _progress = 0;
  bool _initialLoadComplete = false;
  bool _hasError = false;
  String? _errorDescription;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    const params = PlatformWebViewControllerCreationParams();
    final ctrl = WebViewController.fromPlatformCreationParams(params);

    if (ctrl.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(kDebugMode);
      (ctrl.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    final allowedHost = Uri.parse(widget.initialUrl).host;

    ctrl
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(_chromeMobileUa)
      ..setBackgroundColor(AppTheme.bgCanvas)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _hasError = false;
                _errorDescription = null;
              });
            }
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() {
                _initialLoadComplete = true;
                _progress = 100;
              });
            }
          },
          onWebResourceError: (err) {
            if (err.isForMainFrame == true && mounted) {
              setState(() {
                _hasError = true;
                _errorDescription = err.description;
                _initialLoadComplete = true;
              });
            }
          },
          onNavigationRequest: (NavigationRequest req) {
            // Allow embedded iframes (like YouTube video lectures) inside React pages.
            if (!req.isMainFrame) {
              return NavigationDecision.navigate;
            }

            final uri = Uri.tryParse(req.url);
            if (uri == null) return NavigationDecision.prevent;

            // Keep in-app navigation for our Vercel frontend domain.
            if ((uri.isScheme('http') || uri.isScheme('https')) &&
                uri.host == allowedHost) {
              return NavigationDecision.navigate;
            }

            // External links (YouTube app, Coursera, GitHub, email) open natively.
            if (uri.isScheme('http') || uri.isScheme('https')) {
              LinkLauncher.openUrl(context, req.url);
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));

    _controller = ctrl;
  }

  Future<void> _handleBackPress() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }
    await SystemNavigator.pop();
  }

  Future<void> _reload({bool clearCache = false}) async {
    setState(() {
      _hasError = false;
      _errorDescription = null;
      _progress = 10;
    });
    if (clearCache) {
      await _controller.clearCache();
    }
    await _controller.loadRequest(Uri.parse(widget.initialUrl));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBackPress();
      },
      child: Scaffold(
        backgroundColor: AppTheme.bgCanvas,
        body: SafeArea(
          child: Stack(
            children: [
              // Live React/Vite Frontend
              if (!_hasError) WebViewWidget(controller: _controller),

              // Offline / Network Retry View
              if (_hasError)
                _OfflineErrorView(
                  details: _errorDescription,
                  onRetry: () => _reload(clearCache: false),
                  onClearCacheRetry: () => _reload(clearCache: true),
                ),

              // Thin Top Loading Bar during navigation
              if (_progress > 0 && _progress < 100 && !_hasError)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    value: _progress / 100.0,
                    minHeight: 2.5,
                    backgroundColor: Colors.transparent,
                    valueColor:
                        const AlwaysStoppedAnimation(AppTheme.brandBlue),
                  ),
                ),

              // Branded Dark Cosmic Splash Overlay until first paint finishes
              IgnorePointer(
                ignoring: _initialLoadComplete,
                child: AnimatedOpacity(
                  opacity: _initialLoadComplete ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 260),
                  child: Container(
                    color: const Color(0xFF090D26),
                    alignment: Alignment.center,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClearPathLogo(
                          badgeSize: 64,
                          fontSize: 27,
                          subtitle: AppConfig.appSubtitle,
                          darkSurface: true,
                        ),
                        SizedBox(height: 22),
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Color(0xFF38BDF8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineErrorView extends StatelessWidget {
  const _OfflineErrorView({
    required this.onRetry,
    required this.onClearCacheRetry,
    this.details,
  });

  final VoidCallback onRetry;
  final VoidCallback onClearCacheRetry;
  final String? details;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppTheme.bgSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 40,
                color: AppTheme.inkMuted,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to reach ClearPath Web',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.inkPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                details?.isNotEmpty == true
                    ? details!
                    : 'Please check your internet connection and tap Retry.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.inkSecondary,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: onClearCacheRetry,
                    child: const Text('Clear Cache'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.inkPrimary,
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
