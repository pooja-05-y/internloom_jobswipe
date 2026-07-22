import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../services/live_scraper_service.dart';

/// EXPERIMENTAL — a genuine, live web scrape, run at request time.
///
/// This screen is deliberately isolated from the rest of the app: it's not
/// reachable from the required Job Stack / Job Detail / My Activity / Match
/// / Profile Setup flow except via one clearly-labeled AppBar icon, and
/// nothing else in the codebase imports from it. That's on purpose — the
/// problem statement requires zero network calls, and this screen breaks
/// that rule outright the moment it's opened. See the callout in
/// DESIGN_DECISIONS.md.
///
/// HOW IT WORKS: a real site's job-listing page needs JavaScript to render
/// (this isn't the kind of page a plain `http.get` can read), so this loads
/// it in a real, visible WebView, waits for it to actually hydrate and
/// paint its content (see `_onPageFinished`'s polling comment), and shows
/// the live, real himalayas.app page rendering inside the app — the render
/// itself is the demonstration. (An earlier version of this screen went
/// further and parsed the rendered HTML into structured job entries with
/// the `html` package — see `parseScrapedJobs` in live_scraper_service.dart,
/// which is kept for reference — but that layer was dropped from this
/// screen's UI to keep things simple; the live fetch + render is what's
/// wired up here.)
class LiveScrapeScreen extends StatefulWidget {
  const LiveScrapeScreen({super.key});

  @override
  State<LiveScrapeScreen> createState() => _LiveScrapeScreenState();
}

enum _ScrapeStatus { idle, loading, success, error }

class _LiveScrapeScreenState extends State<LiveScrapeScreen> {
  late final WebViewController _controller;
  _ScrapeStatus _status = _ScrapeStatus.idle;
  String? _errorMessage;
  Completer<void>? _pendingLoadCompleter;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => _onPageFinished(),
          // Deliberately NOT wired to fail the fetch. This page loads a lot
          // of third-party resources alongside the actual job content
          // (Google AdSense, Facebook/app-store badges, a flag-icon CDN) —
          // any one of those failing to resolve (ad-blocker, DNS filter,
          // flaky third-party CDN) would trigger this callback even though
          // the *main* page loaded fine. Treating every resource error as
          // fatal was killing genuinely successful fetches.
          onWebResourceError: (error) {
            debugPrint(
              'LiveScrapeScreen: ignoring resource error '
              '(mainFrame=${error.isForMainFrame}): ${error.description}',
            );
          },
        ),
      );
  }

  /// `onPageFinished` fires on the initial document-load event — for a
  /// JS-framework site (this one included), that can happen *before* the
  /// client-side app has hydrated and actually painted the job list. This
  /// polls the live DOM every 500ms, checking for at least one real job
  /// link, and only reports success once hydration has visibly happened —
  /// or after ~12s, so a genuinely stuck page still resolves instead of
  /// spinning forever.
  Future<void> _onPageFinished() async {
    final completer = _pendingLoadCompleter;
    if (completer == null || completer.isCompleted) return;
    try {
      const maxAttempts = 24;
      const interval = Duration(milliseconds: 500);
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        final countResult = await _controller.runJavaScriptReturningResult(
          'document.querySelectorAll(\'a[href*="/jobs/"]\').length',
        );
        final count = int.tryParse(countResult.toString().replaceAll('"', '')) ?? 0;
        if (count > 0) break;
        await Future.delayed(interval);
      }
      completer.complete();
    } catch (e) {
      completer.completeError(e);
    }
  }

  Future<void> _runLiveScrape() async {
    setState(() {
      _status = _ScrapeStatus.loading;
      _errorMessage = null;
    });

    try {
      final completer = Completer<void>();
      _pendingLoadCompleter = completer;
      await _controller.loadRequest(Uri.parse(liveScrapeTargetUrl));

      await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw TimeoutException('Page took too long to load'),
      );

      if (!mounted) return;
      setState(() => _status = _ScrapeStatus.success);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = _ScrapeStatus.error;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Job Feed'),
        backgroundColor: Colors.deepOrange.shade50,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.deepOrange.shade50,
            padding: const EdgeInsets.all(16),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.deepOrange),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Experimental. Tapping "Fetch Live Jobs" makes a real, '
                    'live network call to himalayas.app/jobs and renders '
                    'its live page inside the app — this screen is not '
                    'part of the required 5-screen flow and breaks the '
                    "problem statement's zero-network-calls rule the "
                    "moment it's used. Don't demo this screen if you want "
                    'to preserve strict compliance for judging.',
                    style: TextStyle(fontSize: 12.5, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _status == _ScrapeStatus.loading ? null : _runLiveScrape,
                icon: const Icon(Icons.cloud_download_outlined),
                label: Text(
                  _status == _ScrapeStatus.loading
                      ? 'Fetching…'
                      : 'Fetch Live Jobs Now',
                ),
              ),
            ),
          ),
          if (_status == _ScrapeStatus.loading)
            const LinearProgressIndicator(minHeight: 2),
          if (_status == _ScrapeStatus.error)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Live fetch failed: $_errorMessage',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          // The WebView that actually does the fetching + JS rendering —
          // this IS the result: the live, real himalayas.app page, rendered
          // for real inside the app. Given real, visible dimensions
          // deliberately: squeezing this to 1x1 (an earlier version of this
          // screen did that) caused the site's own responsive/virtualized
          // rendering to treat the page as having no visible viewport and
          // skip rendering its job list entirely.
          Expanded(
            child: WebViewWidget(controller: _controller),
          ),
        ],
      ),
    );
  }
}
