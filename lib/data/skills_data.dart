/// Master skill list for the Profile Setup multi-select chip picker.
/// 28 skills — comfortably over the "20+ skills" requirement, and a superset
/// of every skill mentioned across the original 20 job listings (J001–J020)
/// so skill-overlap features (and Bonus D, if attempted later) have real
/// signal.
const List<String> kAllSkills = [
  'React.js',
  'Next.js',
  'TypeScript',
  'CSS',
  'HTML',
  'Node.js',
  'REST APIs',
  'Postman',
  'MySQL',
  'PostgreSQL',
  'MongoDB',
  'Flutter',
  'Dart',
  'Firebase',
  'React Native',
  'Python',
  'FastAPI',
  'ML Basics',
  'SQL',
  'Excel',
  'Figma',
  'Canva',
  'Content Writing',
  'Docker',
  'Linux',
  'Networking Basics',
  'Manual Testing',
  'Git',

  // Added when J027–J033 were appended (real listings sourced from
  // Himalayas' public jobs API, see jobs_data.dart) — these are skill
  // tags those specific postings actually required that weren't already
  // covered above.
  'Kubernetes',
  'AWS',
  'Terraform',
  'CI/CD',
  'Data Engineering',
  'Cloud Security',
  'Machine Learning',
  'Shopify',
  'Policy Research',
];
