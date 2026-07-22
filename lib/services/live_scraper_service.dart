import 'package:html/parser.dart' as html_parser;

/// EXPERIMENTAL — NOT part of the required 5-screen flow, and NOT used
/// anywhere else in the app. See DESIGN_DECISIONS.md for the full callout:
/// this file exists only to back the "Live Job Feed" screen, which makes a
/// real, live network call every time it's opened. The rest of the app
/// (Job Stack, Job Detail, My Activity, Match, Profile Setup) never touches
/// this file and remains fully offline, per the problem statement's "no
/// network calls" requirement.

/// A single job pulled from a real, live HTML scrape — deliberately a much
/// thinner model than [Job] (see models/job.dart). A shallow scrape of a
/// listing page only reliably yields what's directly present in an anchor
/// tag: a title and a link to the real posting. Getting a full
/// requiredSkills/description/stipend the way [Job] has would mean
/// following each job's own detail page too (many more live requests),
/// which this screen deliberately doesn't do — it's honest about what a
/// listing-page scrape actually gets you rather than inventing fields it
/// can't really extract from one page.
class ScrapedJob {
  final String title;
  final String companySlug;
  final String detailUrl;

  const ScrapedJob({
    required this.title,
    required this.companySlug,
    required this.detailUrl,
  });
}

/// The page being targeted. himalayas.app/robots.txt explicitly allows
/// crawling everything except `/apply` ("Allow: /", "Disallow: /apply"),
/// and this is the same source already used — via its public API — for
/// J027–J033 in jobs_data.dart. Checked before writing this file.
const String liveScrapeTargetUrl = 'https://himalayas.app/jobs';

/// Parses a full rendered HTML page (fetched by a real WebView — see
/// LiveScrapeScreen, since this site needs JS execution to render its job
/// list) into a list of [ScrapedJob]s.
///
/// Deliberately matches a *structural* pattern — anchors whose href looks
/// like `/companies/<slug>/jobs/<slug>` — rather than a CSS class name.
/// Modern frameworks (this site included) commonly use hashed/generated
/// class names that change on every deploy, so matching on the URL
/// pattern the site's own routing depends on is the more resilient
/// choice — much less likely to silently break than a scrape hard-coded
/// to today's class names.
List<ScrapedJob> parseScrapedJobs(String htmlString) {
  final document = html_parser.parse(htmlString);
  // Accepts the href whether the page renders it as a bare relative path
  // (`/companies/sky/jobs/...`) or a fully-qualified URL
  // (`https://himalayas.app/companies/sky/jobs/...`) — real sites are
  // inconsistent about this, so both forms are handled rather than
  // assuming one.
  final jobPattern = RegExp(
    r'^(?:https://himalayas\.app)?/companies/([^/]+)/jobs/([^/?]+)$',
  );

  // The page renders more than one anchor pointing at the same job's URL —
  // a "View job" wrapper link (around the logo/card) plus the real anchor
  // whose text is the actual title. Both match jobPattern, so generic
  // wrapper labels are filtered out explicitly; without this, whichever
  // anchor happened to come first in DOM order would win, and on this
  // page that's consistently the generic "View job" wrapper, not the
  // title.
  const genericLinkLabels = {'view job', 'sign up to save this job'};

  final seenUrls = <String>{};
  final results = <ScrapedJob>[];

  for (final anchor in document.querySelectorAll('a')) {
    final href = anchor.attributes['href'];
    if (href == null) continue;
    final match = jobPattern.firstMatch(href);
    if (match == null) continue;

    final title = anchor.text.trim();
    if (title.isEmpty) continue;
    if (genericLinkLabels.contains(title.toLowerCase())) continue;

    final detailUrl =
        href.startsWith('http') ? href : 'https://himalayas.app$href';
    if (!seenUrls.add(detailUrl)) continue; // de-dupe repeated anchors

    results.add(ScrapedJob(
      title: title,
      companySlug: match.group(1)!,
      detailUrl: detailUrl,
    ));
  }

  return results;
}
