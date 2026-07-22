import '../models/job.dart';

/// The mock internship listings (J001–J020, required by the problem
/// statement) plus a handful of real, live-sourced listings (J021–J026,
/// see the comment above them) that make up the Job Stack.
///
/// Hardcoded as a Dart list — no runtime network calls, no backend, for
/// either group. J003, J006 and J011 are the three "match-eligible" jobs:
/// swiping right on any of them fires the Match screen (Screen 5) once the
/// swipe-away animation completes. See [kMatchEligibleJobIds].
final List<Job> kAllJobs = [
  const Job(
    id: 'J001',
    title: 'Frontend Dev Intern',
    company: 'Relyntis',
    workMode: WorkMode.onsite,
    city: 'Hyd',
    stipend: '₹8,000/mo',
    stipendAmount: 8000,
    requiredSkills: ['React.js', 'CSS'],
    preferredSkills: ['Git', 'HTML'],
    description:
        'Relyntis is looking for a Frontend Dev Intern to help build and polish '
        'customer-facing UI screens. You will work closely with the design team '
        'to translate Figma mockups into pixel-accurate, responsive React '
        'components, and pair with backend engineers to wire up live data.',
    duration: '3 months',
    relatedRoles: ['Full Stack', 'API Int'],
  ),
  const Job(
    id: 'J002',
    title: 'Backend Dev Intern',
    company: 'Relyntis',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹8,000/mo',
    stipendAmount: 8000,
    requiredSkills: ['Node.js', 'REST APIs'],
    preferredSkills: ['MongoDB', 'Git'],
    description:
        'Join the Relyntis platform team to design and ship REST endpoints '
        'that power the core product. You will own small services end to end, '
        'from schema design to deployment, under the guidance of a senior '
        'backend engineer.',
    duration: '3 months',
    relatedRoles: ['Full Stack'],
  ),
  const Job(
    id: 'J003',
    title: 'Full Stack Intern',
    company: 'Relyntis',
    workMode: WorkMode.hybrid,
    city: 'Hyd',
    stipend: '₹10,000/mo',
    stipendAmount: 10000,
    requiredSkills: ['React.js', 'Node.js', 'PostgreSQL'],
    preferredSkills: ['Docker', 'Git'],
    description:
        'A rare end-to-end internship: build features across the whole stack, '
        'from the React frontend down to the PostgreSQL schema. Relyntis runs '
        'small squads, so you will see your code reach production quickly and '
        'own a real feature area by week three.',
    duration: '4 months',
    relatedRoles: ['Frontend', 'Backend'],
  ),
  const Job(
    id: 'J004',
    title: 'Database Intern',
    company: 'Relyntis',
    workMode: WorkMode.onsite,
    city: 'Hyd',
    stipend: '₹7,000/mo',
    stipendAmount: 7000,
    requiredSkills: ['MySQL', 'PostgreSQL'],
    preferredSkills: ['SQL', 'Excel'],
    description:
        'Work with the data engineering team to design efficient schemas, '
        'write and optimise queries, and help migrate legacy tables. Good '
        'fundamentals in relational databases matter more than years of '
        'experience here.',
    duration: '3 months',
    relatedRoles: ['Full Stack'],
  ),
  const Job(
    id: 'J005',
    title: 'API Integration Intern',
    company: 'Relyntis',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹7,000/mo',
    stipendAmount: 7000,
    requiredSkills: ['REST APIs', 'Postman'],
    preferredSkills: ['Node.js'],
    description:
        'Help Relyntis integrate third-party payment, SMS and email APIs into '
        'the core product. You will write integration tests in Postman, '
        'document edge cases, and monitor API reliability in staging.',
    duration: '2 months',
    relatedRoles: ['Backend'],
  ),
  const Job(
    id: 'J006',
    title: 'Flutter Dev Intern',
    company: 'InternLoom',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹6,000/mo',
    stipendAmount: 6000,
    requiredSkills: ['Flutter', 'Dart', 'Firebase'],
    preferredSkills: ['Git', 'REST APIs'],
    description:
        'Work directly on the InternLoom mobile app itself — the same app '
        'you are demoing today. You will build new screens, fix reported bugs, '
        'and ship directly to students using the product every week.',
    duration: '3 months',
    relatedRoles: ['App Dev'],
  ),
  const Job(
    id: 'J007',
    title: 'AI/ML Intern',
    company: 'InternLoom',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹8,000/mo',
    stipendAmount: 8000,
    requiredSkills: ['Python', 'ML Basics'],
    preferredSkills: ['SQL'],
    description:
        'Help build the recommendation model that decides which jobs surface '
        'first in a student\'s stack. You will work with real (anonymised) '
        'swipe data to train and evaluate simple ranking models.',
    duration: '3 months',
    relatedRoles: ['AI Dev'],
  ),
  const Job(
    id: 'J008',
    title: 'Web Dev Intern',
    company: 'InternLoom',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹6,000/mo',
    stipendAmount: 6000,
    requiredSkills: ['React.js', 'Node.js'],
    preferredSkills: ['CSS', 'Git'],
    description:
        'Build out the InternLoom recruiter dashboard — the web app companies '
        'use to review applicants. Full-stack React + Node work with a small, '
        'fast-moving team.',
    duration: '3 months',
    relatedRoles: ['Web Dev'],
  ),
  const Job(
    id: 'J009',
    title: 'UI/UX Intern',
    company: 'Adiryan Kaya',
    workMode: WorkMode.hybrid,
    city: 'Blr',
    stipend: '₹5,000/mo',
    stipendAmount: 5000,
    requiredSkills: ['Figma', 'HTML', 'CSS'],
    preferredSkills: ['Canva'],
    description:
        'Shadow the design team on real client work — wireframes, high-fidelity '
        'mockups, and basic prototyping in Figma. Some light HTML/CSS to help '
        'developers implement designs faithfully.',
    duration: '2 months',
    relatedRoles: ['Design', 'Frontend'],
  ),
  const Job(
    id: 'J010',
    title: 'Content & Marketing Intern',
    company: 'Adiryan Kaya',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹5,000/mo',
    stipendAmount: 5000,
    requiredSkills: ['Content Writing', 'Canva'],
    preferredSkills: [],
    description:
        'Write blog posts, social captions and email campaigns for client '
        'brands, and design simple graphics in Canva to go with them. Great '
        'for someone who wants a portfolio of shipped marketing work.',
    duration: '2 months',
    relatedRoles: ['Marketing'],
  ),
  const Job(
    id: 'J011',
    title: 'Full Stack Dev Intern',
    company: 'TechCorp A',
    workMode: WorkMode.onsite,
    city: 'Blr',
    stipend: '₹12,000/mo',
    stipendAmount: 12000,
    requiredSkills: ['Next.js', 'PostgreSQL'],
    preferredSkills: ['TypeScript', 'Docker'],
    description:
        'TechCorp A\'s highest-paying internship on the platform. Join a team '
        'shipping a production Next.js application with a PostgreSQL backend, '
        'with real on-call rotation exposure and code review culture.',
    duration: '6 months',
    relatedRoles: ['Full Stack'],
  ),
  const Job(
    id: 'J012',
    title: 'Backend Intern',
    company: 'TechCorp B',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹9,000/mo',
    stipendAmount: 9000,
    requiredSkills: ['Python', 'FastAPI'],
    preferredSkills: ['PostgreSQL', 'Docker'],
    description:
        'Build high-throughput FastAPI services for TechCorp B\'s internal '
        'tooling platform. Strong emphasis on clean API design and automated '
        'testing.',
    duration: '4 months',
    relatedRoles: ['Backend', 'AI'],
  ),
  const Job(
    id: 'J013',
    title: 'DevOps Intern',
    company: 'TechCorp C',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹10,000/mo',
    stipendAmount: 10000,
    requiredSkills: ['Docker', 'Linux'],
    preferredSkills: ['Networking Basics'],
    description:
        'Get hands-on with containerisation and CI/CD pipelines. You will help '
        'dockerize legacy services and build out deployment automation under '
        'the platform team\'s guidance.',
    duration: '3 months',
    relatedRoles: ['Backend'],
  ),
  const Job(
    id: 'J014',
    title: 'Frontend Intern',
    company: 'Startup D',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹8,000/mo',
    stipendAmount: 8000,
    requiredSkills: ['React.js', 'TypeScript'],
    preferredSkills: ['CSS', 'Git'],
    description:
        'Early-stage startup building a typed, component-driven React '
        'codebase from scratch. High ownership, fast shipping, direct access '
        'to the founding engineer.',
    duration: '3 months',
    relatedRoles: ['Frontend'],
  ),
  const Job(
    id: 'J015',
    title: 'Mobile Dev Intern',
    company: 'Startup E',
    workMode: WorkMode.hybrid,
    city: 'Blr',
    stipend: '₹7,000/mo',
    stipendAmount: 7000,
    requiredSkills: ['Flutter', 'Firebase'],
    preferredSkills: ['Dart', 'Git'],
    description:
        'Help build a consumer Flutter app from an early stage — you will '
        'touch UI, state management and Firebase integration across the whole '
        'app.',
    duration: '3 months',
    relatedRoles: ['App Dev'],
  ),
  const Job(
    id: 'J016',
    title: 'Data Analyst Intern',
    company: 'TechCorp F',
    workMode: WorkMode.onsite,
    city: 'Hyd',
    stipend: '₹8,000/mo',
    stipendAmount: 8000,
    requiredSkills: ['Python', 'SQL', 'Excel'],
    preferredSkills: ['ML Basics'],
    description:
        'Turn raw product data into dashboards and reports the leadership team '
        'actually reads. You will write SQL queries, build Excel models, and '
        'present findings weekly.',
    duration: '3 months',
    relatedRoles: ['DB', 'AI'],
  ),
  const Job(
    id: 'J017',
    title: 'Node.js Backend Intern',
    company: 'Startup G',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹7,500/mo',
    stipendAmount: 7500,
    requiredSkills: ['Node.js', 'MongoDB'],
    preferredSkills: ['REST APIs', 'Git'],
    description:
        'Build and maintain Node.js microservices backed by MongoDB for a '
        'fast-growing D2C startup. You will own a service end to end within '
        'the first month.',
    duration: '3 months',
    relatedRoles: ['Backend'],
  ),
  const Job(
    id: 'J018',
    title: 'React Native Intern',
    company: 'Startup H',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹8,000/mo',
    stipendAmount: 8000,
    requiredSkills: ['React Native', 'REST APIs'],
    preferredSkills: ['TypeScript'],
    description:
        'Ship features on a cross-platform React Native app used by thousands '
        'of daily active users. You will work directly with the two-person '
        'mobile team.',
    duration: '3 months',
    relatedRoles: ['Mobile', 'Frontend'],
  ),
  const Job(
    id: 'J019',
    title: 'QA Intern',
    company: 'TechCorp I',
    workMode: WorkMode.onsite,
    city: 'Hyd',
    stipend: '₹6,000/mo',
    stipendAmount: 6000,
    requiredSkills: ['Manual Testing', 'Postman'],
    preferredSkills: ['REST APIs'],
    description:
        'Own manual test cycles for new releases, write clear bug reports, and '
        'build out Postman collections for API regression testing. A great '
        'entry point into software quality.',
    duration: '2 months',
    relatedRoles: ['QA', 'API'],
  ),
  const Job(
    id: 'J020',
    title: 'Cybersecurity Intern',
    company: 'TechCorp J',
    workMode: WorkMode.remote,
    city: '',
    stipend: '₹9,000/mo',
    stipendAmount: 9000,
    requiredSkills: ['Linux', 'Networking Basics'],
    preferredSkills: ['Docker'],
    description:
        'Assist the security team with basic vulnerability scanning, log '
        'review, and hardening internal Linux servers. Strong fundamentals in '
        'networking are more valuable here than certifications.',
    duration: '3 months',
    relatedRoles: ['Security'],
  ),

  // ---------------------------------------------------------------------
  // J021–J026 — real, live-sourced listings, fetched from Jobicy's public
  // remote-jobs API (https://jobicy.com/api/v2/remote-jobs), which
  // explicitly publishes its data for reuse in third-party projects like
  // this one — unlike LinkedIn/Indeed/Glassdoor, which prohibit automated
  // access in their Terms of Service. These are real, full-time roles
  // (not stipend internships like J001–J020), included as-is per request,
  // regardless of topical fit with the rest of the stack. Company name,
  // title, and location are taken directly from the API response;
  // `requiredSkills`/`preferredSkills`/`relatedRoles` were inferred from
  // the listed title and industry tag since the API doesn't return a
  // structured skills field. Original postings are linked in each
  // description for provenance. Still zero runtime network calls — this
  // was a one-time fetch during development, hardcoded here exactly like
  // the rest of the list.
  const Job(
    id: 'J021',
    title: 'BigData DevOps Engineer',
    company: 'Experian',
    workMode: WorkMode.remote,
    city: 'Costa Rica',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Docker', 'Linux', 'Python'],
    preferredSkills: ['SQL', 'Networking Basics'],
    description:
        'Real listing sourced from Jobicy (jobicy.com/jobs/144462). Experian '
        'is a global data and technology company. This role sits on the '
        'BigData/DevOps team, building and operating the infrastructure that '
        'powers Experian\'s data platforms at scale.',
    duration: 'Full-time',
    relatedRoles: ['DevOps & Infrastructure'],
  ),
  const Job(
    id: 'J022',
    title: 'Software Engineer',
    company: 'Experian',
    workMode: WorkMode.remote,
    city: 'Costa Rica',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Python', 'SQL'],
    preferredSkills: ['REST APIs', 'Git'],
    description:
        'Real listing sourced from Jobicy (jobicy.com/jobs/144461). '
        'Mid-level software engineering role at Experian, a global data and '
        'technology company operating across financial services, '
        'healthcare, and beyond.',
    duration: 'Full-time',
    relatedRoles: ['Software Engineering'],
  ),
  const Job(
    id: 'J023',
    title: 'Staff Software Engineer, Agentic Data Plane',
    company: 'Redpanda Data',
    workMode: WorkMode.remote,
    city: 'Poland',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Python', 'Docker', 'REST APIs'],
    preferredSkills: ['ML Basics'],
    description:
        'Real listing sourced from Jobicy (jobicy.com/jobs/144510). Redpanda '
        'is building the "Agentic Data Plane" — infrastructure that connects '
        'AI agents securely to enterprise data and systems. Senior/staff '
        'level engineering role.',
    duration: 'Full-time',
    relatedRoles: ['Software Engineering', 'AI'],
  ),
  const Job(
    id: 'J024',
    title: 'Principal Software Engineer — Postgres',
    company: 'ClickHouse',
    workMode: WorkMode.remote,
    city: 'Netherlands',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['PostgreSQL', 'Docker', 'Linux'],
    preferredSkills: ['SQL'],
    description:
        'Real listing sourced from Jobicy (jobicy.com/jobs/144518). '
        'ClickHouse is a fast-growing cloud database company (2025 Forbes '
        'Cloud 100). This principal-level role focuses on Postgres-related '
        'database engineering.',
    duration: 'Full-time',
    relatedRoles: ['Software Engineering', 'Database'],
  ),
  const Job(
    id: 'J025',
    title: 'Senior Manager, Solutions Architect',
    company: 'Vercel',
    workMode: WorkMode.remote,
    city: 'Australia',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Next.js', 'Docker'],
    preferredSkills: ['REST APIs', 'Git'],
    description:
        'Real listing sourced from Jobicy (jobicy.com/jobs/144530). Vercel '
        'is the platform behind Next.js and describes itself as the '
        '"agentic infrastructure company." This role leads solutions '
        'architecture for enterprise customers.',
    duration: 'Full-time',
    relatedRoles: ['DevOps & Infrastructure', 'Frontend'],
  ),
  const Job(
    id: 'J026',
    title: 'Senior Quality Engineer',
    company: 'LawnStarter',
    workMode: WorkMode.remote,
    city: 'LATAM / Canada / USA',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Manual Testing', 'Postman'],
    preferredSkills: ['REST APIs'],
    description:
        'Real listing sourced from Jobicy (jobicy.com/jobs/147511). '
        'LawnStarter is an on-demand marketplace for lawn care and outdoor '
        'services with over \$100M in annual bookings, expanding beyond its '
        'original category. Senior QA role.',
    duration: 'Full-time',
    relatedRoles: ['QA'],
  ),

  // ---------------------------------------------------------------------
  // J027–J033 — a second batch of real listings, this time from
  // Himalayas.app's public jobs API (himalayas.app/jobs/api), another
  // platform that explicitly publishes its data for external/developer
  // use. Company names come from each listing's `companySlug` field
  // (title-cased here since the API's `companyName` field returned a
  // placeholder in this response tier); `requiredSkills` are drawn
  // directly from each posting's real category tags — several tags
  // (Kubernetes, AWS, Terraform, CI/CD, Data Engineering, Cloud Security,
  // Machine Learning, Shopify, Policy Research) didn't exist anywhere in
  // the original 20-job skill set, so they were added to
  // `skills_data.dart`'s `kAllSkills` to reflect these new listings'
  // actual requirements, per request. J032 is a genuine India-based,
  // entry-level internship — the only one in this batch that's actually
  // an internship rather than a full-time role.
  const Job(
    id: 'J027',
    title: 'QA Engineer',
    company: 'Qualitest',
    workMode: WorkMode.remote,
    city: 'United States',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Manual Testing', 'CI/CD'],
    preferredSkills: ['Postman'],
    description:
        'Real listing sourced from Himalayas (himalayas.app/jobs/api). '
        'Qualitest describes itself as an AI-powered Quality Engineering '
        'company. Mid-level QA role, US-based.',
    duration: 'Full-time',
    relatedRoles: ['QA'],
  ),
  const Job(
    id: 'J028',
    title: 'Senior DevOps Engineer',
    company: 'Alma',
    workMode: WorkMode.remote,
    city: 'France',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Docker', 'Kubernetes', 'AWS'],
    preferredSkills: ['Terraform', 'Linux'],
    description:
        'Real listing sourced from Himalayas (himalayas.app/jobs/api). Alma '
        'builds fair, well-balanced trade financing for sustainable '
        'commerce. Senior DevOps/Platform/SRE role.',
    duration: 'Full-time',
    relatedRoles: ['DevOps & Infrastructure'],
  ),
  const Job(
    id: 'J029',
    title: 'Data Platform Engineer',
    company: 'WorkIdentity',
    workMode: WorkMode.remote,
    city: 'Multiple (incl. India)',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Python', 'SQL', 'Data Engineering'],
    preferredSkills: ['Docker'],
    description:
        'Real listing sourced from Himalayas (himalayas.app/jobs/api). '
        'Senior data platform / big-data lakehouse engineering role, open '
        'across several countries including India.',
    duration: 'Full-time',
    relatedRoles: ['Data Engineering', 'Backend'],
  ),
  const Job(
    id: 'J030',
    title: 'Cyber Security Analyst',
    company: 'glueckkanja AG',
    workMode: WorkMode.remote,
    city: 'Germany',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['Linux', 'Networking Basics', 'Cloud Security'],
    preferredSkills: [],
    description:
        'Real listing sourced from Himalayas (himalayas.app/jobs/api). '
        'glueckkanja AG is a cloud security provider; this mid-level role '
        'focuses on cloud/SOC security analysis.',
    duration: 'Full-time',
    relatedRoles: ['Security'],
  ),
  const Job(
    id: 'J031',
    title: 'Machine Learning Engineer',
    company: 'Mercor',
    workMode: WorkMode.remote,
    city: 'United States',
    stipend: 'Contract · hourly rate not disclosed',
    requiredSkills: ['Python', 'Machine Learning', 'ML Basics'],
    preferredSkills: [],
    description:
        'Real listing sourced from Himalayas (himalayas.app/jobs/api). '
        'Mercor connects technical talent with AI research labs. Senior '
        'contractor role, hourly-rate based rather than salaried.',
    duration: 'Contract',
    relatedRoles: ['AI Dev'],
  ),
  const Job(
    id: 'J032',
    title: 'Public Policy & Government Engagement Intern',
    company: 'Karya',
    workMode: WorkMode.remote,
    city: 'India',
    stipend: 'Internship · stipend not disclosed',
    requiredSkills: ['Policy Research', 'Content Writing'],
    preferredSkills: [],
    description:
        'Real listing sourced from Himalayas (himalayas.app/jobs/api). Karya '
        'works on AI governance and technology policy. This is a genuine '
        'entry-level internship, India-based and fully remote — unlike most '
        'of the other real-sourced listings, which are full-time roles.',
    duration: 'Internship',
    relatedRoles: ['Policy', 'Marketing'],
  ),
  const Job(
    id: 'J033',
    title: 'Full Stack Engineer (Shopify)',
    company: 'DotCollective',
    workMode: WorkMode.remote,
    city: 'Australia',
    stipend: 'Full-time · salary not disclosed',
    requiredSkills: ['React.js', 'Node.js', 'TypeScript', 'Shopify'],
    preferredSkills: ['REST APIs'],
    description:
        'Real listing sourced from Himalayas (himalayas.app/jobs/api). '
        'DotCollective builds eCommerce products; this role is full-stack '
        'JavaScript on Shopify, React and Node.js.',
    duration: 'Full-time',
    relatedRoles: ['Full Stack', 'Frontend'],
  ),
];

/// Jobs that trigger the celebratory Match screen (Screen 5) when the
/// student swipes right on them. Judges specifically test J003 during demos.
const List<String> kMatchEligibleJobIds = ['J003', 'J006', 'J011'];

Job jobById(String id) {
  for (final job in kAllJobs) {
    if (job.id == id) return job;
  }
  throw StateError('No job found with id $id');
}

/// Min/max of every job's non-null [Job.stipendAmount] — used to size the
/// Bonus B stipend-range slider so its bounds always match the real data
/// instead of a guessed constant.
///
/// Note the curly braces in the return type: `({int min, int max})` is a
/// record with *named* fields (accessible as `.min` / `.max`). Without the
/// braces, `(int min, int max)` would be a record with two *positional*
/// fields where "min"/"max" are just cosmetic labels for tooling — calling
/// `.min` on that would fail to compile, which is exactly the bug this
/// comment is here to stop from happening again.
({int min, int max}) computeStipendBounds() {
  final amounts = kAllJobs.map((j) => j.stipendAmount).whereType<int>().toList();
  if (amounts.isEmpty) return (min: 0, max: 0);
  amounts.sort();
  return (min: amounts.first, max: amounts.last);
}
