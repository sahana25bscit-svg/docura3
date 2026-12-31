import '../../models/guide_article.dart';

abstract final class GuidanceData {
  static const List<GuideArticle> articles = [
    GuideArticle(
      id: 'photo_scan_standards',
      title: 'Photo, Signature & Scan Standards',
      summary: 'Avoid portal rejections by preparing clean, properly sized scans before you start.',
      category: 'Preparation',
      readTimeMinutes: 3,
      iconKey: 'photo',
      sections: [
        GuideSection(
          heading: 'Photograph Checklist',
          points: [
            'Use a plain white or light off-white background with even lighting and no shadows.',
            'Keep a neutral expression, eyes open, both ears visible, and avoid tinted glasses.',
            'Standard print size is 3.5 cm × 4.5 cm; keep JPEG under 200 KB–2 MB depending on the portal.',
          ],
        ),
        GuideSection(
          heading: 'Scanning Paper Documents',
          points: [
            'Always scan in colour, capturing all four corners and seals clearly.',
            'Remove glossy plastic sleeves or heavy glare before clicking a photo.',
            'Use black or dark blue ink for signatures on plain unlined white paper.',
          ],
        ),
      ],
    ),
    GuideArticle(
      id: 'top_rejection_reasons',
      title: 'Top 6 Reasons Applications Get Rejected',
      summary: 'Fix the most common mistakes before visiting a Seva Kendra or RTO.',
      category: 'Common Mistakes',
      readTimeMinutes: 4,
      iconKey: 'warning',
      sections: [
        GuideSection(
          heading: 'Identity & Spelling Checks',
          points: [
            'Name order or initials mismatch across Aadhaar, PAN, and 10th certificate.',
            'Outdated utility bills older than 3 months submitted as current address proof.',
            'Wrong parent name spelling on birth or school certificates.',
          ],
        ),
        GuideSection(
          heading: 'Appointment & Format Mistakes',
          points: [
            'Submitting a State-format caste certificate for a Central exam requiring GOI format.',
            'Arriving without self-attested A4 photocopies or original booklets for verification.',
            'Applying for a fresh Voter ID (Form 6) instead of shifting address (Form 8).',
          ],
        ),
      ],
    ),
    GuideArticle(
      id: 'self_attestation_guide',
      title: 'How to Self-Attest Photocopies Properly',
      summary: 'Simple steps so your A4 copies are accepted at Passport Seva, RTO, and Tehsil desks.',
      category: 'Basics',
      readTimeMinutes: 2,
      iconKey: 'check',
      sections: [
        GuideSection(
          heading: 'Step-by-Step',
          points: [
            'Take a clear A4 photocopy — never shrink two documents too tightly onto one page.',
            'In the blank margin below the printed document, write "Self-Attested".',
            'Sign directly beneath that phrase using blue or black ink and write the current date.',
          ],
        ),
      ],
    ),
    GuideArticle(
      id: 'digilocker_tips',
      title: 'Using DigiLocker & mParivahan Safely',
      summary: 'Keep verified digital copies ready alongside physical originals.',
      category: 'Digital Tips',
      readTimeMinutes: 3,
      iconKey: 'shield',
      sections: [
        GuideSection(
          heading: 'When Digital Copies Help',
          points: [
            'Driving Licence and Vehicle RC inside DigiLocker/mParivahan are legally recognised under the Motor Vehicles Act.',
            'Download QR-signed e-Aadhaar, e-PAN, e-EPIC, and e-District certificates to keep backups.',
            'Carry physical originals whenever a desk specifically states "Original required for biometric/scan".',
          ],
        ),
      ],
    ),
    GuideArticle(
      id: 'office_visit_checklist',
      title: 'Day-of-Appointment Folder Checklist',
      summary: 'Pack one calm, organised folder so your office visit takes half the time.',
      category: 'Preparation',
      readTimeMinutes: 2,
      iconKey: 'folder',
      sections: [
        GuideSection(
          heading: 'Pack These Items',
          points: [
            'Printed appointment confirmation slip or SMS with reference/file number.',
            'Originals in the front pocket + 2 sets of self-attested A4 photocopies behind.',
            '2–4 recent passport-size photographs and a working blue/black ballpoint pen.',
            'Your active mobile phone (charged) for OTP verification.',
          ],
        ),
      ],
    ),
  ];

  static const List<HelplineEntry> helplines = [
    HelplineEntry(
      service: 'Aadhaar (UIDAI)',
      number: '1947',
      portal: 'myaadhaar.uidai.gov.in',
      hours: 'Toll-free · 7 AM – 11 PM',
    ),
    HelplineEntry(
      service: 'Indian Passport Seva',
      number: '1800-258-1800',
      portal: 'passportindia.gov.in',
      hours: 'Toll-free · 8 AM – 10 PM',
    ),
    HelplineEntry(
      service: 'Voter Helpline (ECI)',
      number: '1950',
      portal: 'voters.eci.gov.in',
      hours: 'Toll-free · Office hours',
    ),
    HelplineEntry(
      service: 'Ayushman Bharat (PM-JAY)',
      number: '14555',
      portal: 'beneficiary.nha.gov.in',
      hours: 'Toll-free · 24 × 7',
    ),
    HelplineEntry(
      service: 'PAN (Protean / NSDL)',
      number: '020-27218080',
      portal: 'onlineservices.nsdl.com',
      hours: '7 AM – 11 PM',
    ),
    HelplineEntry(
      service: 'Parivahan / Sarathi (DL & RC)',
      number: '0120-4925505',
      portal: 'parivahan.gov.in',
      hours: '6 AM – 10 PM',
    ),
    HelplineEntry(
      service: 'National Food Security / Ration',
      number: '1967',
      portal: 'nfsa.gov.in',
      hours: 'Toll-free · State timings',
    ),
    HelplineEntry(
      service: 'Cyber Fraud Reporting',
      number: '1930',
      portal: 'cybercrime.gov.in',
      hours: 'Toll-free · 24 × 7',
    ),
  ];

  static const List<FaqItem> faqs = [
    FaqItem(
      id: 'faq_offline',
      question: 'Does Docura work without internet?',
      answer:
          'Yes. Every service checklist, scenario, document guide, helpline, and your saved progress work 100% offline on your phone.',
      tags: ['offline', 'internet', 'data'],
    ),
    FaqItem(
      id: 'faq_privacy',
      question: 'Should I type my Aadhaar or PAN number in Docura?',
      answer:
          'No. Docura never asks for or stores ID numbers, passwords, or uploaded document scans. Only your readiness checkmarks and personal reminder notes are saved locally.',
      tags: ['privacy', 'aadhaar', 'pan', 'security'],
    ),
    FaqItem(
      id: 'faq_wallet',
      question: 'How does My Document Wallet help?',
      answer:
          'Mark master documents you already own (like Aadhaar, Birth Certificate, or 10th Marksheet) once. Docura then highlights wallet matches across every service checklist you open.',
      tags: ['wallet', 'ready', 'documents'],
    ),
    FaqItem(
      id: 'faq_fees',
      question: 'Why do some fees say "varies by state"?',
      answer:
          'Revenue certificates (Income, Caste, Domicile), Ration Cards, and Driving Licences are managed by state portals with slightly different fee slabs. Confirm final fees on the official portal.',
      tags: ['fee', 'state', 'cost'],
    ),
    FaqItem(
      id: 'faq_name_mismatch',
      question: 'My name differs slightly between Aadhaar and 10th certificate. What should I do?',
      answer:
          'Update the easier document first (usually Aadhaar or PAN) so all proofs share the exact same spelling before applying for Passport or other major certificates.',
      tags: ['name', 'mismatch', 'spelling', 'rejection'],
    ),
    FaqItem(
      id: 'faq_export',
      question: 'Can I share or print my checklist for a family member?',
      answer:
          'Yes. Inside any checklist, tap Share / Copy Summary to copy a clean plain-text list with checkboxes, notes, and next steps.',
      tags: ['share', 'print', 'export', 'family'],
    ),
  ];

  static const List<GlossaryTerm> glossaryTerms = [
    GlossaryTerm(
      term: 'PoI (Proof of Identity)',
      shortMeaning: 'A government-issued document that shows your name and photograph.',
      example: 'Aadhaar, Indian Passport, PAN Card, Voter ID, or Driving Licence.',
      category: 'Proof Types',
    ),
    GlossaryTerm(
      term: 'PoA (Proof of Address)',
      shortMeaning: 'A document showing where you currently live.',
      example: 'Electricity/water bill (under 3 months), bank passbook, ration card, or registered rent agreement.',
      category: 'Proof Types',
    ),
    GlossaryTerm(
      term: 'PoDB (Proof of Date of Birth)',
      shortMeaning: 'Official record proving your exact date of birth.',
      example: 'Birth Certificate, 10th/SSLC Board Certificate, or Indian Passport.',
      category: 'Proof Types',
    ),
    GlossaryTerm(
      term: 'Self-Attested Copy',
      shortMeaning: 'A photocopy where you write "Self-Attested", sign your name, and add the date yourself.',
      example: 'Required on A4 copies at Passport Seva Kendras and many RTO/Tehsil counters.',
      category: 'Preparation',
    ),
    GlossaryTerm(
      term: 'CAN (Citizen Access Number)',
      shortMeaning: 'A one-time permanent citizen profile number used on Tamil Nadu e-Sevai to pre-fill family details.',
      example: 'Generated once before applying for REV-101 Community, REV-102 Nativity, or REV-103 Income certificates.',
      category: 'Tamil Nadu',
    ),
    GlossaryTerm(
      term: 'e-District / e-Sevai',
      shortMeaning: 'Official state online portal or physical service centre issuing revenue certificates.',
      example: 'In Tamil Nadu, citizens apply at tnesevai.tn.gov.in or an Arasu e-Sevai Centre.',
      category: 'Portals',
    ),
    GlossaryTerm(
      term: 'VAO & RI',
      shortMeaning: 'Village Administrative Officer (VAO) and Revenue Inspector (RI) who perform local field checks.',
      example: 'They verify residence, income, or family details before the Tehsildar approves a certificate.',
      category: 'Authorities',
    ),
    GlossaryTerm(
      term: 'Tehsildar',
      shortMeaning: 'The Taluk-level revenue officer authorized to sign official revenue certificates.',
      example: 'Issues digitally signed Income, Community, Nativity, and Legal Heir certificates.',
      category: 'Authorities',
    ),
    GlossaryTerm(
      term: 'Non-ECR (ECNR)',
      shortMeaning: 'Passport status meaning Emigration Check Not Required for overseas work travel.',
      example: 'Applicants who passed Class 10 (SSLC) or higher qualify automatically with their certificate.',
      category: 'Passport',
    ),
    GlossaryTerm(
      term: 'EPIC',
      shortMeaning: 'Electors Photo Identity Card — the official name of your Indian Voter ID card.',
      example: 'Its alphanumeric number stays the same when you shift address via Form 8.',
      category: 'Voting',
    ),
    GlossaryTerm(
      term: 'e-KYC',
      shortMeaning: 'Paperless electronic identity check using Aadhaar OTP or fingerprint/iris verification.',
      example: 'Used for free Instant e-PAN, contactless Learner’s Licence, and Ayushman Bharat cards.',
      category: 'Digital',
    ),
    GlossaryTerm(
      term: 'DigiLocker',
      shortMeaning: 'Government digital wallet holding legally valid, issuer-signed copies of certificates.',
      example: 'Stores Driving Licence, Vehicle RC, 10th marksheets, and digitally signed e-District PDFs.',
      category: 'Digital',
    ),
    GlossaryTerm(
      term: 'SRN / URN / EID',
      shortMeaning: 'Acknowledgement tracking numbers printed on your receipt after applying or updating.',
      example: 'Save the slip or SMS so you can check approval status later without re-applying.',
      category: 'Tracking',
    ),
    GlossaryTerm(
      term: 'Affidavit',
      shortMeaning: 'A written statement signed before a Notary Public or Magistrate confirming facts.',
      example: 'Commonly used for delayed birth registration or declaring surviving legal heirs.',
      category: 'Legal',
    ),
    GlossaryTerm(
      term: 'NAC (Non-Availability Certificate)',
      shortMeaning: 'Official note confirming no earlier birth record exists in the municipal register.',
      example: 'Required before applying for delayed birth registration (after 1 year).',
      category: 'Civil Records',
    ),
    GlossaryTerm(
      term: 'Class-I Legal Heir',
      shortMeaning: 'Primary surviving family members recognized by law (spouse, children, and mother).',
      example: 'All surviving Class-I heirs must be listed honestly in a Legal Heir Certificate application.',
      category: 'Legal',
    ),
  ];

  static const List<VerifiedSource> verifiedSources = [
    VerifiedSource(
      service: 'Aadhaar (UIDAI)',
      authority: 'Unique Identification Authority of India',
      portalUrl: 'https://myaadhaar.uidai.gov.in',
      helpline: '1947 (Toll-free)',
      verifiedDate: '31 Dec 2026',
      notes: 'Demographic/address update fee verified as ₹75.',
    ),
    VerifiedSource(
      service: 'Indian Passport Seva',
      authority: 'Ministry of External Affairs',
      portalUrl: 'https://www.passportindia.gov.in',
      helpline: '1800-258-1800 (8 AM–10 PM)',
      verifiedDate: '31 Dec 2026',
      notes: 'Fresh adult 36p Normal ₹1,500; 60p ₹2,000; Tatkaal 36p ₹3,500; Minor (<15) ₹1,000.',
    ),
    VerifiedSource(
      service: 'PAN & Instant e-PAN',
      authority: 'Income Tax Dept / Protean / UTIITSL',
      portalUrl: 'https://www.incometax.gov.in',
      helpline: '020-27218080 (Protean)',
      verifiedDate: '31 Dec 2026',
      notes: 'Instant e-PAN is free on incometax.gov.in; physical card/reprint approx. ₹107.',
    ),
    VerifiedSource(
      service: 'Voter ID (EPIC)',
      authority: 'Election Commission of India',
      portalUrl: 'https://voters.eci.gov.in',
      helpline: '1950 (Toll-free)',
      verifiedDate: '31 Dec 2026',
      notes: 'Registration (Form 6), correction/shift/replacement (Form 8), and e-EPIC download.',
    ),
    VerifiedSource(
      service: 'Driving Licence (Sarathi)',
      authority: 'MoRTH / Parivahan Sewa',
      portalUrl: 'https://parivahan.gov.in',
      helpline: '0120-4925505',
      verifiedDate: '31 Dec 2026',
      notes: 'Official helpdesk: helpdesk-sarathi@gov.in. State RTO fees vary.',
    ),
    VerifiedSource(
      service: 'Birth & Death Registration (CRS)',
      authority: 'Office of the Registrar General, India',
      portalUrl: 'https://crsorgi.gov.in',
      helpline: 'State Municipal Registrar',
      verifiedDate: '31 Dec 2026',
      notes: 'Central CRS framework; issuance handled by municipal/state civil registration desks.',
    ),
    VerifiedSource(
      service: 'TN Revenue Certificates (e-Sevai)',
      authority: 'Tamil Nadu e-Governance Agency (TNeGA)',
      portalUrl: 'https://www.tnesevai.tn.gov.in',
      helpline: 'State e-Sevai / District Office',
      verifiedDate: '31 Dec 2026',
      notes: 'Community (REV-101), Nativity (REV-102), Income (REV-103) & Legal Heir (~₹60 e-Sevai charge; CAN required).',
    ),
    VerifiedSource(
      service: 'Ayushman Bharat (PM-JAY)',
      authority: 'National Health Authority (NHA)',
      portalUrl: 'https://beneficiary.nha.gov.in',
      helpline: '14555 (Toll-free, 24×7)',
      verifiedDate: '31 Dec 2026',
      notes: 'Free eligibility check, e-KYC, and Ayushman card download for eligible households.',
    ),
  ];

  static GuideArticle? articleById(String id) {
    for (final a in articles) {
      if (a.id == id) return a;
    }
    return null;
  }

  static List<FaqItem> searchFaqs(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return faqs;
    return faqs.where((f) {
      return f.question.toLowerCase().contains(query) ||
          f.answer.toLowerCase().contains(query) ||
          f.tags.any((t) => t.toLowerCase().contains(query));
    }).toList();
  }

  static List<GlossaryTerm> searchGlossary(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return glossaryTerms;
    return glossaryTerms.where((g) {
      return g.term.toLowerCase().contains(query) ||
          g.shortMeaning.toLowerCase().contains(query) ||
          g.example.toLowerCase().contains(query) ||
          g.category.toLowerCase().contains(query);
    }).toList();
  }
}
