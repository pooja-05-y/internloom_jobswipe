import '../models/job.dart';

/// The 20 mock internship listings that make up the Job Stack.
///
/// Hardcoded as a Dart list per the problem statement — no network calls,
/// no backend. J003, J006 and J011 are the three "match-eligible" jobs:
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
    requiredSkills: ['Linux', 'Networking Basics'],
    preferredSkills: ['Docker'],
    description:
        'Assist the security team with basic vulnerability scanning, log '
        'review, and hardening internal Linux servers. Strong fundamentals in '
        'networking are more valuable here than certifications.',
    duration: '3 months',
    relatedRoles: ['Security'],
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
