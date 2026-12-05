// Plain data holders for mock content. No json, no copyWith — YAGNI.

class Tutor {
  const Tutor({
    required this.name,
    required this.subject, // primary subject (accent colour)
    required this.subjects, // everything they teach
    required this.tagline,
    required this.rating,
    required this.sessions,
    required this.rate, // credits per hour for 1:1
    required this.preferredTime,
    required this.education, // roadmap, oldest → newest
    required this.quote,
    required this.verified,
    required this.avatar,
  });

  final String name, subject, tagline, avatar, preferredTime, quote;
  final List<String> subjects;
  final bool verified;
  final double rating;
  final int sessions, rate;
  final List<({String period, String detail})> education;
}

class ClassListing {
  const ClassListing({
    required this.title,
    required this.tutor,
    required this.avatar,
    required this.subject,
    required this.level,
    required this.when,
    required this.minutes,
    required this.seatsLeft,
    required this.price,
    this.liveInMin, // non-null → starting soon, show urgency
  });

  final String title, tutor, avatar, subject, level, when;
  final int minutes, seatsLeft, price;
  final int? liveInMin;
}

class Txn {
  const Txn(this.title, this.subtitle, this.amount); // +credit / −debit

  final String title, subtitle;
  final int amount;
}

class SessionRequest {
  const SessionRequest({
    required this.student,
    required this.avatar,
    required this.topic,
    required this.when,
    required this.minutes,
    required this.offer,
    required this.note,
  });

  final String student, avatar, topic, when, note;
  final int minutes, offer;
}
