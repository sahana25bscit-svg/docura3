# Stage 1 — Phase 1: Project Understanding

## 1. Problem Statement
Indian citizens applying for government services frequently experience confusion due to:
- Fragmented information spread across multiple portals, circulars, and word-of-mouth.
- Different document rules depending on the exact scenario (e.g., Fresh Adult Passport vs. Minor Passport vs. Renewal; New PAN vs. Correction).
- Wasted trips to Seva Kendras, RTOs, or Tehsil offices caused by missing photocopies, outdated address proofs, or unattested documents.
- Limited internet connectivity in semi-urban and rural areas, where heavy websites fail to load.

## 2. Solution — Docura
**Docura** is a calm, simple, accessible, **offline-first** Flutter mobile application designed for Indian citizens to:
1. **Identify** the exact documents needed for a service + specific scenario.
2. **Organize** documents they already own in a private, on-device Document Wallet.
3. **Track** checklist completion with mandatory/optional clarity and personal notes.
4. **Follow Next Steps** with realistic timelines, accepted alternatives, common rejection fixes, and helpline numbers.

## 3. Target Personas
| Persona | Need | How Docura Helps |
| --- | --- | --- |
| **College Student** | Needs PAN, Income/Caste/Domicile Certificate, or Passport for scholarships/exams | Scenario-specific checklists, format rules, quick text export |
| **Working Professional** | Updating Aadhaar address, renewing DL, or applying for Tatkal Passport | Fast search, Document Wallet reuse, online/offline step guide |
| **Senior Citizen / Low-Vision User** | Simple instructions without complex jargon or tiny text | Large/Extra Large text scale, Simple Mode hints, high contrast option |
| **First-Time Applicant / Rural Citizen** | Unreliable mobile data and unfamiliar office processes | 100% offline catalog, clear photocopy/original badges, helpline references |

## 4. Core Principles
- **Offline-First**: Every service checklist, scenario, document explanation, and guidance article is bundled inside the app. Zero internet required.
- **Privacy-First**: No accounts, no cloud sync, no storage of actual ID numbers or uploaded document photos.
- **Scenario-Driven**: Citizens never get a generic dump — every checklist adapts to the chosen scenario.
- **Accessible by Design**: Clear typography, readable contrast, icon + label indicators, large tap targets, and adjustable font sizes.
- **Honest Guidance**: Clearly states indicative offline guidance and reminds users to verify state-specific rules or fees at official portals.

## 5. End-to-End User Flow
```text
Home Dashboard
  ├── Search Services / Documents / Guides
  ├── Browse Services -> Pick Category -> Service Detail
  │     └── Choose Scenario -> Start Checklist
  │           ├── Check off documents (wallet auto-match hints)
  │           ├── Inspect alternatives & add personal notes
  │           ├── Copy plain-text summary for printing/sharing
  │           └── Open Next Steps Guide -> Review rejection pitfalls
  ├── Resume Active Checklist (from Home or Checklists tab)
  ├── Manage Document Wallet (cross-service readiness)
  └── Guide & Settings (standards, helplines, theme, text size)
```
