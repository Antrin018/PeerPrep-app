import 'dart:math';
import '../../models/models.dart';

// All mock content in one place. Swap for real API later.

final _rng = Random();

/// Cheap uuid-v4-ish id for a freshly hosted class.
String genClassId() {
  const h = '0123456789abcdef';
  String s(int n) => List.generate(n, (_) => h[_rng.nextInt(16)]).join();
  return '${s(8)}-${s(4)}-4${s(3)}-${s(4)}-${s(12)}';
}

const studentName = 'Aarav';
const creditBalance = 2450;

String avatar(int i) => 'https://i.pravatar.cc/150?img=$i';

final tutors = [
  Tutor(
      name: 'Ananya Iyer',
      subject: 'Mathematics',
      subjects: ['Mathematics', 'Physics'],
      tagline: 'IIT-B · makes calculus feel obvious',
      rating: 4.9,
      sessions: 214,
      rate: 250,
      preferredTime: 'Evening',
      education: [
        (period: '2016', detail: 'DPS RK Puram — Class XII, CBSE'),
        (period: '2020', detail: 'IIT Bombay — B.Tech, Engineering Physics'),
        (period: '2022', detail: 'IIT Bombay — M.Tech, Applied Maths'),
      ],
      quote: 'Every hard problem is just an easy one you haven\'t broken down yet.',
      verified: true,
      avatar: avatar(47)),
  Tutor(
      name: 'Rohan Mehta',
      subject: 'Physics',
      subjects: ['Physics', 'Mathematics'],
      tagline: 'JEE AIR 312 · mechanics & electromagnetism',
      rating: 4.8,
      sessions: 168,
      rate: 220,
      preferredTime: 'Late night',
      education: [
        (period: '2017', detail: 'FIITJEE — JEE Advanced, AIR 312'),
        (period: '2021', detail: 'IIT Delhi — B.Tech, Mechanical'),
      ],
      quote: 'Physics clicks the moment you stop memorising formulas and start seeing forces.',
      verified: true,
      avatar: avatar(12)),
  Tutor(
      name: 'Sneha Kulkarni',
      subject: 'Chemistry',
      subjects: ['Chemistry', 'Biology'],
      tagline: 'Organic chem without the memorising',
      rating: 4.7,
      sessions: 141,
      rate: 200,
      preferredTime: 'Morning',
      education: [
        (period: '2015', detail: 'Fergusson College — Class XII, State'),
        (period: '2019', detail: 'IISER Pune — BS-MS, Chemistry'),
        (period: '2024', detail: 'IISc — PhD, Organic Chemistry (ongoing)'),
      ],
      quote: 'Organic chem is a story — once you know the plot, the reactions write themselves.',
      verified: true,
      avatar: avatar(32)),
  Tutor(
      name: 'Arjun Nair',
      subject: 'Computer Science',
      subjects: ['Computer Science', 'Mathematics'],
      tagline: 'DSA & Python from first principles',
      rating: 4.9,
      sessions: 97,
      rate: 300,
      preferredTime: 'After school',
      education: [
        (period: '2018', detail: 'Kendriya Vidyalaya — Class XII, CBSE'),
        (period: '2022', detail: 'NIT Trichy — B.Tech, Computer Science'),
      ],
      quote: 'Good code and good understanding are the same thing: nothing wasted.',
      verified: true,
      avatar: avatar(59)),
  Tutor(
      name: 'Priya Sharma',
      subject: 'Biology',
      subjects: ['Biology', 'Chemistry'],
      tagline: 'NEET mentor · diagrams that stick',
      rating: 4.6,
      sessions: 122,
      rate: 180,
      preferredTime: 'After school',
      education: [
        (period: '2016', detail: 'DAV Public School — Class XII, CBSE'),
        (period: '2022', detail: 'AIIMS Delhi — MBBS (ongoing)'),
      ],
      quote: 'Draw it, label it, and biology stops being about cramming.',
      verified: false,
      avatar: avatar(45)),
  Tutor(
      name: 'Kabir Singh',
      subject: 'English',
      subjects: ['English'],
      tagline: 'Board-exam writing, sharpened',
      rating: 4.5,
      sessions: 76,
      rate: 150,
      preferredTime: 'Weekends',
      education: [
        (period: '2014', detail: 'La Martiniere — Class XII, ICSE'),
        (period: '2018', detail: 'St. Stephen\'s — BA, English Literature'),
      ],
      quote: 'Write like you mean it, and the examiner will read like they care.',
      verified: false,
      avatar: avatar(68)),
];

final classes = [
  ClassListing(
      title: 'Calculus crash course — limits & derivatives',
      tutor: 'Ananya Iyer',
      avatar: avatar(47),
      subject: 'Mathematics',
      level: 'Class 12 · CBSE',
      when: 'Today, 6:00 PM',
      minutes: 90,
      seatsLeft: 14,
      price: 120,
      liveInMin: 12),
  ClassListing(
      title: 'Rotational mechanics problem marathon',
      tutor: 'Rohan Mehta',
      avatar: avatar(12),
      subject: 'Physics',
      level: 'Class 12 · JEE',
      when: 'Today, 8:00 PM',
      minutes: 120,
      seatsLeft: 6,
      price: 150),
  // More "Today" classes so the timeline is tall enough to scroll.
  ClassListing(
      title: 'Morning warm-up: mental math drills',
      tutor: 'Ananya Iyer',
      avatar: avatar(47),
      subject: 'Mathematics',
      level: 'Class 12 · CBSE',
      when: 'Today, 9:00 AM',
      minutes: 45,
      seatsLeft: 20,
      price: 60),
  ClassListing(
      title: 'Organic chemistry — naming & isomers',
      tutor: 'Sneha Kulkarni',
      avatar: avatar(32),
      subject: 'Chemistry',
      level: 'Class 12 · NEET',
      when: 'Today, 11:00 AM',
      minutes: 60,
      seatsLeft: 15,
      price: 100),
  ClassListing(
      title: 'Data structures — stacks & queues',
      tutor: 'Arjun Nair',
      avatar: avatar(59),
      subject: 'Computer Science',
      level: 'Class 11–12',
      when: 'Today, 1:00 PM',
      minutes: 90,
      seatsLeft: 11,
      price: 140),
  ClassListing(
      title: 'Cell biology rapid revision',
      tutor: 'Priya Sharma',
      avatar: avatar(45),
      subject: 'Biology',
      level: 'Class 12 · NEET',
      when: 'Today, 3:30 PM',
      minutes: 60,
      seatsLeft: 27,
      price: 90),
  ClassListing(
      title: 'Comprehension & précis workshop',
      tutor: 'Kabir Singh',
      avatar: avatar(68),
      subject: 'English',
      level: 'Class 10 · ICSE',
      when: 'Today, 10:00 PM',
      minutes: 60,
      seatsLeft: 24,
      price: 70),
  ClassListing(
      title: 'Organic reactions — the full map',
      tutor: 'Sneha Kulkarni',
      avatar: avatar(32),
      subject: 'Chemistry',
      level: 'Class 12 · NEET',
      when: 'Tomorrow, 5:00 PM',
      minutes: 90,
      seatsLeft: 22,
      price: 100),
  ClassListing(
      title: 'Recursion & backtracking, visualised',
      tutor: 'Arjun Nair',
      avatar: avatar(59),
      subject: 'Computer Science',
      level: 'Class 11–12',
      when: 'Tomorrow, 7:30 PM',
      minutes: 60,
      seatsLeft: 9,
      price: 140),
  ClassListing(
      title: 'Human physiology rapid revision',
      tutor: 'Priya Sharma',
      avatar: avatar(45),
      subject: 'Biology',
      level: 'Class 12 · NEET',
      when: 'Sat, 11:00 AM',
      minutes: 90,
      seatsLeft: 31,
      price: 90),
  ClassListing(
      title: 'Essay writing that scores',
      tutor: 'Kabir Singh',
      avatar: avatar(68),
      subject: 'English',
      level: 'Class 10 · ICSE',
      when: 'Sun, 4:00 PM',
      minutes: 60,
      seatsLeft: 18,
      price: 70),
];

const transactions = [
  Txn('Calculus crash course', '10 Jul · class booking', -120),
  Txn('Credits purchased', '8 Jul · UPI', 1000),
  Txn('1:1 session — Rohan Mehta', '5 Jul · physics doubts', -250),
  Txn('Refund — cancelled class', '2 Jul · organic chemistry', 100),
  Txn('Recursion workshop', '28 Jun · class booking', -140),
  Txn('Credits purchased', '25 Jun · UPI', 500),
  Txn('Essay writing workshop', '21 Jun · class booking', -70),
  Txn('1:1 session — Ananya Iyer', '18 Jun · calculus doubts', -250),
];

// ── Tutor side ──
const tutorBalance = 18640;

final sessionRequests = [
  SessionRequest(
      student: 'Ishaan Verma',
      avatar: avatar(15),
      topic: 'Integration by parts — stuck on board questions',
      when: 'Tomorrow, 5:00 PM',
      minutes: 60,
      offer: 250,
      note: 'Exam on Friday, need help with previous-year papers.'),
  SessionRequest(
      student: 'Meera Joshi',
      avatar: avatar(38),
      topic: 'Limits & continuity from scratch',
      when: 'Thu, 7:00 PM',
      minutes: 90,
      offer: 375,
      note: 'Missed two weeks of school, starting from zero.'),
  SessionRequest(
      student: 'Aditya Rao',
      avatar: avatar(53),
      topic: 'Matrices — determinants and inverses',
      when: 'Sat, 10:00 AM',
      minutes: 60,
      offer: 250,
      note: ''),
];

// Growable so the tutor's "Host a class" flow can prepend new sessions.
// `summary` is the post-session record (completed classes only; empty otherwise).
final myClasses = <({
  String uuid,
  String title,
  String when,
  int booked,
  int capacity,
  bool upcoming,
  List<String> summary,
})>[
  (uuid: '7f3a9c21-4e8b-42d1-9a6c-1b2e5f8c0d34', title: 'Calculus crash course — limits & derivatives', when: 'Today, 6:00 PM', booked: 26, capacity: 40, upcoming: true, summary: const []),
  (uuid: 'a1c8e05f-2d94-4b7a-8f13-6c9e2a4d7b10', title: 'Differential equations deep-dive', when: 'Sat, 3:00 PM', booked: 12, capacity: 30, upcoming: true, summary: const []),
  (
    uuid: 'c94b7d62-8a1f-4e30-b5c7-0d3f9e12a6b8',
    title: 'Integration techniques masterclass',
    when: '5 Jul',
    booked: 34,
    capacity: 35,
    upcoming: false,
    summary: const [
      'Covered u-substitution, integration by parts, and partial fractions.',
      'Worked 12 board-level problems live, start to finish.',
      'Flagged common slips: dropping +C, wrong limits on definite integrals.',
      'Ran a 6-question timed set — class median 5/6.',
      'Homework: 2019 & 2021 previous-year integration papers.',
    ],
  ),
  (
    uuid: 'e28f4a19-6b3c-4d85-9f2e-7a1c8b04d5e6',
    title: 'Trigonometry problem marathon',
    when: '28 Jun',
    booked: 29,
    capacity: 30,
    upcoming: false,
    summary: const [
      'Revised all standard identities and compound-angle formulae.',
      'Solved 15 mixed problems from heights & distances.',
      'Practised proving identities without a calculator.',
      'Cleared doubts on the range of inverse-trig functions.',
      'Assigned: NCERT Ch.3 miscellaneous exercise.',
    ],
  ),
  // ── More upcoming ──
  (uuid: '3b7e1a94-2c5d-4f81-9a03-6e2b8d1c4f70', title: 'Probability & statistics primer', when: 'Sun, 5:00 PM', booked: 8, capacity: 25, upcoming: true, summary: const []),
  (uuid: '5d0c9e27-8b14-4a63-9f52-1c7e3a604b98', title: 'Vectors & 3D geometry workshop', when: 'Mon, 6:30 PM', booked: 15, capacity: 30, upcoming: true, summary: const []),
  (uuid: '9a41f7b3-6d28-4c05-8e19-2b5c0f83d7a4', title: 'Complex numbers crash course', when: 'Wed, 4:00 PM', booked: 5, capacity: 20, upcoming: true, summary: const []),
  (uuid: 'c7e2b508-3f91-4d76-a4c0-8d1e5b207f36', title: 'Maxima & minima — application of derivatives', when: 'Fri, 7:00 PM', booked: 19, capacity: 35, upcoming: true, summary: const []),
  // ── More completed ──
  (
    uuid: 'f83a1c60-4e2b-4907-b1d5-3c6a9e02785f',
    title: 'Limits & continuity foundations',
    when: '3 Jul',
    booked: 28,
    capacity: 30,
    upcoming: false,
    summary: const [
      'Built limits from the epsilon idea up to standard forms.',
      'Worked one-sided limits and removable discontinuities.',
      'Practised L\'Hôpital on 8 indeterminate forms.',
      'Homework: continuity proofs, NCERT Ch.5.',
    ],
  ),
  (
    uuid: '2e5d8b71-9a03-4c62-8f47-0b1e6d904a53',
    title: 'Matrices & determinants marathon',
    when: '1 Jul',
    booked: 33,
    capacity: 40,
    upcoming: false,
    summary: const [
      'Covered row operations, rank, and inverse by adjoint.',
      'Solved systems with Cramer\'s rule and the matrix method.',
      'Timed set of 10 determinant problems — median 8/10.',
      'Assigned: previous-year matrix questions.',
    ],
  ),
  (
    uuid: '6c1f4a09-7b52-4d38-9e60-4a2c8f105b7e',
    title: 'Sequences & series deep-dive',
    when: '25 Jun',
    booked: 22,
    capacity: 25,
    upcoming: false,
    summary: const [
      'AP/GP revision and sum-to-n-terms shortcuts.',
      'Introduced special series and telescoping sums.',
      'Common traps in infinite-GP convergence.',
      'Homework: 15 mixed series problems.',
    ],
  ),
  (
    uuid: 'b0947e13-5c68-4a21-8d3f-7e04b1c96a25',
    title: 'Coordinate geometry sprint',
    when: '20 Jun',
    booked: 30,
    capacity: 30,
    upcoming: false,
    summary: const [
      'Straight lines: every form and the distance formulae.',
      'Circles — tangents, chords, and families of circles.',
      'Quick tour of parabola focus-directrix basics.',
      'Assigned: conic-sections warm-up set.',
    ],
  ),
];

/// 1:1 sessions already booked on the tutor's calendar for today.
final todaySessions = [
  SessionRequest(
    student: 'Nikhil Rao',
    avatar: avatar(23),
    topic: 'Definite integrals — last-minute doubts',
    when: 'Today, 8:30 PM',
    minutes: 45,
    offer: 200,
    note: '',
  ),
];

// Daily income (credits) for the month — 4 weeks × 7 days (Mon → Sun).
// Last week is the current one; [currentDay] marks today within it.
const monthlyIncome = [
  [220, 180, 260, 300, 240, 340, 310],
  [260, 300, 240, 280, 360, 300, 400],
  [200, 260, 320, 300, 380, 340, 300],
  [300, 340, 280, 420, 360, 0, 0], // current week, in progress
];
const currentWeek = 3; // index into monthlyIncome
const currentDay = 4; // index into the week (Fri)
