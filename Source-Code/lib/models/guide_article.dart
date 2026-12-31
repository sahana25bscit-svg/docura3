class GuideArticle {
  const GuideArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.readTimeMinutes,
    required this.iconKey,
    required this.sections,
  });

  final String id;
  final String title;
  final String summary;
  final String category;
  final int readTimeMinutes;
  final String iconKey;
  final List<GuideSection> sections;
}

class GuideSection {
  const GuideSection({
    required this.heading,
    required this.points,
  });

  final String heading;
  final List<String> points;
}

class HelplineEntry {
  const HelplineEntry({
    required this.service,
    required this.number,
    required this.portal,
    required this.hours,
  });

  final String service;
  final String number;
  final String portal;
  final String hours;
}

class FaqItem {
  const FaqItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.tags,
  });

  final String id;
  final String question;
  final String answer;
  final List<String> tags;
}

class GlossaryTerm {
  const GlossaryTerm({
    required this.term,
    required this.shortMeaning,
    required this.example,
    required this.category,
  });

  final String term;
  final String shortMeaning;
  final String example;
  final String category;
}

class VerifiedSource {
  const VerifiedSource({
    required this.service,
    required this.authority,
    required this.portalUrl,
    required this.helpline,
    required this.verifiedDate,
    required this.notes,
  });

  final String service;
  final String authority;
  final String portalUrl;
  final String helpline;
  final String verifiedDate;
  final String notes;
}
