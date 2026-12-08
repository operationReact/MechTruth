# MechTruth requirements traceability register

Master [#24](https://github.com/operationReact/MechTruth/issues/24). Baseline `3f20685c502a71824cac3f90b9f9a1027d484733`. Source: PRD v1.8, BRD v1.1, TRD v1.1 and architecture deck; original source documents remain private. This is a paraphrased engineering checklist, not reproduction or certification of the client documents.

**Coverage:** 11 FRs, 13 BRs, 28 technical clause groups, 17 child issues, 116 acceptance checks, 98 existing route templates, 48 proposed view/state IDs. Proposed X views can become routes, panels or workflow states after design review; none are accepted yet. Every existing screen is mapped. All criterion-level mock and production acceptance statuses remain unverified until evidence is attached.

## Requirement to implementation

| ID | Issue | Source sections | Existing screens | Planned views | Mock / production |
|---|---|---|---|---|---|
| FR-1 | [#25](https://github.com/operationReact/MechTruth/issues/25) Intake and three-track booking | PRD §§7, 8, 10; BRD §§3.3, 4.1; TRD §5. | C01, C04, C05, C06, C07, C08, C09, C11, C13, C14, C15, W01, W02, W04 | X01, X02, X03, X04, X05 | Open / Open |
| FR-2 | [#26](https://github.com/operationReact/MechTruth/issues/26) Mixed-fleet adaptive inspection | PRD §§2–4, 6.2–6.3; TRD §§2–3. | A04, A06, A07, A08, A09, A10, A13, A24, D17, D19 | X06, X07, X08, X09, X10, X11 | Open / Open |
| FR-3 | [#27](https://github.com/operationReact/MechTruth/issues/27) Evidence integrity and capture | PRD §4.2; TRD §§2.2, 4, 6.2. | A05, A06, A11, A12, A13, A23, A22, D13, D14, C18 | X12, X13 | Open / Open |
| FR-4 | [#28](https://github.com/operationReact/MechTruth/issues/28) Visual Truth Report and publication | PRD §§4.2, 6.3, 10; TRD §§3–4. | C16, C17, C18, C21, C22, C23, A13, A22, D13, D14, D26 | X14, X15 | Open / Open |
| FR-5 | [#29](https://github.com/operationReact/MechTruth/issues/29) OCR and verified OEM quote auditing | PRD §§4, 5, 9; TRD §3, §5.1. | C07, C19, C20, C23, A14, A15, A16, A18, D15, D16, D17, D18, F04, F05, F06 | X16, X17, X18 | Open / Open |
| FR-6 | [#30](https://github.com/operationReact/MechTruth/issues/30) Proxy mandate and service-centre advocacy | PRD §5, §8.2, §10; BRD §4.3; TRD §5. | C09, C12, C19, C20, C16, A04, A05, A06, A17, A18, A19, A20, A22, D04, D14, D15 | X19, X20, X21 | Open / Open |
| FR-7 | [#31](https://github.com/operationReact/MechTruth/issues/31) Pre-purchase inspection and buyer dossier | PRD §§6–7; BRD §§3.2, 4.1. | C08, C10, C21, C17, C18, A07, A09, A10, A11, A13, A21, A22, D14 | X22, X23, X24, X25, X26 | Open / Open |
| FR-8 | [#32](https://github.com/operationReact/MechTruth/issues/32) Physics-aware scheduling and escalation capacity | PRD §7.2; BRD §4.2; TRD §6.1. | C06, C08, C09, C10, C11, C14, C16, A25, D03, D04, D05, D07, D23 | X27, X28 | Open / Open |
| FR-9 | [#33](https://github.com/operationReact/MechTruth/issues/33) Frictionless onboarding and immutable VIN locker | PRD §8, §10; TRD §§4–5. | E01, C02, C03, C04, C05, C12, C22, C23, C24, C28, C29, C30, C32, D11, D12, W03 | X29, X30, X31, X32 | Open / Open |
| FR-10 | [#34](https://github.com/operationReact/MechTruth/issues/34) Ownership Shield, billing and corporate entitlements | PRD §9; BRD §5; TRD §§5–6. | C25, C26, C27, C28, C29, C21, D20, D21, D26, D27, E02, F01, F02, F03, F04, F05, F06, F07, F08 | X33, X34, X35, X36, X37, X38 | Open / Open |
| FR-11 | [#35](https://github.com/operationReact/MechTruth/issues/35) Booking-triggered advisor matching and watchdog | PRD §7.3; BRD §4.2; TRD §6.1. | C14, C15, C16, C29, A02, A03, A04, A05, A24, A25, D03, D04, D05, D06, D07, D08, D09, D10, D23 | X39, X40 | Open / Open |
| GOV | [#36](https://github.com/operationReact/MechTruth/issues/36) Commercial neutrality, liability and operational governance | PRD §§1, 5, 10; BRD §§1–3, 6. | W01, W02, W03, W04, C12, C19, C20, C31, D02, D21, D22, D24, D26 | X41, X42 | Open / Open |
| ARCH | [#37](https://github.com/operationReact/MechTruth/issues/37) Client-aligned architecture and native apps | TRD §§1–5; architecture deck. | E01, E02, A01, D01, C02, D25, A08, A23 | — | Open / Open |
| SEC | [#38](https://github.com/operationReact/MechTruth/issues/38) Identity, data protection and evidence retention | TRD §§2.2, 4, 5, 6.2; BRD §§3.1, 6. | E01, E02, C02, C24, C30, C32, A01, A23, D01, D24, D25, F08, W03 | X43, X44 | Open / Open |
| INT | [#39](https://github.com/operationReact/MechTruth/issues/39) Integration readiness and failure handling | TRD §§2, 3, 5; PRD §§7–10. | C02, C04, C07, C13, C16, C29, A08, A14, A15, A23, D18, D23, D25, F04 | X45 | Open / Open |
| UX | [#40](https://github.com/operationReact/MechTruth/issues/40) All-screen inventory, branding, navigation and visual QA | User-approved dual-theme/mock directive; PRD §8; TRD §1. | E01, E02, C01, C02, C30, A01, A24, D01, D24, F08, W01, W03, W04 | X46, X47 | Open / Open |
| QA | [#41](https://github.com/operationReact/MechTruth/issues/41) End-to-end acceptance, SLAs and release controls | PRD §10; BRD §§1.2, 6; TRD §6.2. | D02, D13, D21, D25, D26, C15, C16, C17, A02, A22, F01, F07 | X48 | Open / Open |

## Business requirements

| Requirement | Implementation tickets | Status |
|---|---|---|
| BR-01 | [#36](https://github.com/operationReact/MechTruth/issues/36) | Open |
| BR-02 | [#30](https://github.com/operationReact/MechTruth/issues/30), [#36](https://github.com/operationReact/MechTruth/issues/36) | Open |
| BR-03 | [#27](https://github.com/operationReact/MechTruth/issues/27), [#33](https://github.com/operationReact/MechTruth/issues/33), [#36](https://github.com/operationReact/MechTruth/issues/36), [#38](https://github.com/operationReact/MechTruth/issues/38) | Open |
| BR-04 | [#26](https://github.com/operationReact/MechTruth/issues/26) | Open |
| BR-05 | [#27](https://github.com/operationReact/MechTruth/issues/27), [#28](https://github.com/operationReact/MechTruth/issues/28) | Open |
| BR-06 | [#29](https://github.com/operationReact/MechTruth/issues/29) | Open |
| BR-07 | [#30](https://github.com/operationReact/MechTruth/issues/30) | Open |
| BR-08 | [#31](https://github.com/operationReact/MechTruth/issues/31) | Open |
| BR-09 | [#25](https://github.com/operationReact/MechTruth/issues/25) | Open |
| BR-10 | [#33](https://github.com/operationReact/MechTruth/issues/33) | Open |
| BR-11 | [#32](https://github.com/operationReact/MechTruth/issues/32) | Open |
| BR-12 | [#35](https://github.com/operationReact/MechTruth/issues/35) | Open |
| BR-13 | [#34](https://github.com/operationReact/MechTruth/issues/34) | Open |

## Technical traceability

| Clause group | Requirement | Tickets |
|---|---|---|
| TRD-1.1 | Architecture topology and edge/cloud boundaries | [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#39](https://github.com/operationReact/MechTruth/issues/39) |
| TRD-1.2 | Approved stack: web/mobile/backend/auth/storage/DB | [#37](https://github.com/operationReact/MechTruth/issues/37) |
| TRD-2.1 | Mixed-era diagnostic devices, protocols and OEM authorization | [#26](https://github.com/operationReact/MechTruth/issues/26), [#31](https://github.com/operationReact/MechTruth/issues/31), [#37](https://github.com/operationReact/MechTruth/issues/37), [#39](https://github.com/operationReact/MechTruth/issues/39) |
| TRD-2.2 | Offline encrypted storage, idempotent sync and guided evidence gates | [#27](https://github.com/operationReact/MechTruth/issues/27), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38) |
| TRD-3.1 | Multimodal diagnostic/OCR ingestion pipeline | [#26](https://github.com/operationReact/MechTruth/issues/26), [#27](https://github.com/operationReact/MechTruth/issues/27), [#29](https://github.com/operationReact/MechTruth/issues/29), [#37](https://github.com/operationReact/MechTruth/issues/37) |
| TRD-3.2 | OCR fields, VIN OEM matching, fault isolation and triage | [#26](https://github.com/operationReact/MechTruth/issues/26), [#28](https://github.com/operationReact/MechTruth/issues/28), [#29](https://github.com/operationReact/MechTruth/issues/29) |
| TRD-4.1 | Relational/time-series model and entity relationships | [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38) |
| TRD-4.2 | Vehicle/advocate/booking/report/telemetry definitions, indexes and retention | [#33](https://github.com/operationReact/MechTruth/issues/33), [#35](https://github.com/operationReact/MechTruth/issues/35), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38) |
| TRD-5.1-A | POST /v1/onboarding/session | [#25](https://github.com/operationReact/MechTruth/issues/25), [#33](https://github.com/operationReact/MechTruth/issues/33), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38) |
| TRD-5.1-B | POST /v1/bookings | [#25](https://github.com/operationReact/MechTruth/issues/25), [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35), [#37](https://github.com/operationReact/MechTruth/issues/37) |
| TRD-5.1-C | POST /v1/dispatch/{id}/reassign | [#35](https://github.com/operationReact/MechTruth/issues/35), [#37](https://github.com/operationReact/MechTruth/issues/37) |
| TRD-5.1-D | POST /v1/proxy-mandates/sign | [#30](https://github.com/operationReact/MechTruth/issues/30), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38) |
| TRD-5.1-E | POST /v1/diagnostics/{id}/ingest | [#26](https://github.com/operationReact/MechTruth/issues/26), [#27](https://github.com/operationReact/MechTruth/issues/27), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38) |
| TRD-5.1-F | POST /v1/quotes/audit | [#29](https://github.com/operationReact/MechTruth/issues/29), [#37](https://github.com/operationReact/MechTruth/issues/37) |
| TRD-5.1-G | GET /v1/vins/{vin}/locker | [#33](https://github.com/operationReact/MechTruth/issues/33), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38) |
| TRD-5.1-H | Assignment event, payload and SLA guards | [#35](https://github.com/operationReact/MechTruth/issues/35), [#37](https://github.com/operationReact/MechTruth/issues/37) |
| TRD-5.2-A | Vahan registry and manual fallback | [#25](https://github.com/operationReact/MechTruth/issues/25), [#33](https://github.com/operationReact/MechTruth/issues/33), [#39](https://github.com/operationReact/MechTruth/issues/39) |
| TRD-5.2-B | WhatsApp webhooks, intake, reminders and report delivery | [#25](https://github.com/operationReact/MechTruth/issues/25), [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35), [#39](https://github.com/operationReact/MechTruth/issues/39) |
| TRD-5.2-C | OTP-authenticated e-sign and PDF stamping | [#30](https://github.com/operationReact/MechTruth/issues/30), [#33](https://github.com/operationReact/MechTruth/issues/33), [#38](https://github.com/operationReact/MechTruth/issues/38), [#39](https://github.com/operationReact/MechTruth/issues/39) |
| TRD-5.2-D | Payment, credit, autopay and reconciliation | [#25](https://github.com/operationReact/MechTruth/issues/25), [#34](https://github.com/operationReact/MechTruth/issues/34), [#39](https://github.com/operationReact/MechTruth/issues/39) |
| TRD-6.1-A | Skill/zone/priority extraction and hard constraints | [#26](https://github.com/operationReact/MechTruth/issues/26), [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35) |
| TRD-6.1-B | Weighted scoring, atomic lock, reserve and capacity | [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35), [#37](https://github.com/operationReact/MechTruth/issues/37) |
| TRD-6.1-C | Handoff, T-60 watchdog, overrun and reassignment | [#35](https://github.com/operationReact/MechTruth/issues/35), [#39](https://github.com/operationReact/MechTruth/issues/39), [#41](https://github.com/operationReact/MechTruth/issues/41) |
| TRD-6.2-A | API and assignment latency targets | [#37](https://github.com/operationReact/MechTruth/issues/37), [#41](https://github.com/operationReact/MechTruth/issues/41) |
| TRD-6.2-B | Quote SLA and advocate review time | [#29](https://github.com/operationReact/MechTruth/issues/29), [#34](https://github.com/operationReact/MechTruth/issues/34), [#41](https://github.com/operationReact/MechTruth/issues/41) |
| TRD-6.2-C | Peak availability and recovery | [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#41](https://github.com/operationReact/MechTruth/issues/41) |
| TRD-6.2-D | Data protection, encryption and consent | [#38](https://github.com/operationReact/MechTruth/issues/38), [#41](https://github.com/operationReact/MechTruth/issues/41) |
| TRD-6.2-E | Evidence integrity, anti-fraud and hash verification | [#27](https://github.com/operationReact/MechTruth/issues/27), [#36](https://github.com/operationReact/MechTruth/issues/36), [#38](https://github.com/operationReact/MechTruth/issues/38), [#41](https://github.com/operationReact/MechTruth/issues/41) |

## Existing screen inventory

| ID | Screen | Route template | Tickets | Status |
|---|---|---|---|---|
| C01 | Home | `/app` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| C02 | Phone/OTP | `/app/auth` | [#33](https://github.com/operationReact/MechTruth/issues/33), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#39](https://github.com/operationReact/MechTruth/issues/39), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| C03 | My Garage | `/app/garage` | [#33](https://github.com/operationReact/MechTruth/issues/33) | Template exists; uncertified |
| C04 | Add vehicle | `/app/garage/add` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#33](https://github.com/operationReact/MechTruth/issues/33), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| C05 | Vehicle profile | `/app/garage/:vehicleId` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#33](https://github.com/operationReact/MechTruth/issues/33) | Template exists; uncertified |
| C06 | Fault Check | `/app/book/fault` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#32](https://github.com/operationReact/MechTruth/issues/32) | Template exists; uncertified |
| C07 | Quote Audit | `/app/book/audit` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#29](https://github.com/operationReact/MechTruth/issues/29), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| C08 | Used-Car PPI | `/app/book/ppi` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#31](https://github.com/operationReact/MechTruth/issues/31), [#32](https://github.com/operationReact/MechTruth/issues/32) | Template exists; uncertified |
| C09 | Service location | `/app/book/location` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#30](https://github.com/operationReact/MechTruth/issues/30), [#32](https://github.com/operationReact/MechTruth/issues/32) | Template exists; uncertified |
| C10 | Smart scheduling | `/app/book/schedule` | [#31](https://github.com/operationReact/MechTruth/issues/31), [#32](https://github.com/operationReact/MechTruth/issues/32) | Template exists; uncertified |
| C11 | Booking review | `/app/book/review` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#32](https://github.com/operationReact/MechTruth/issues/32) | Template exists; uncertified |
| C12 | Proxy mandate | `/app/book/proxy` | [#30](https://github.com/operationReact/MechTruth/issues/30), [#33](https://github.com/operationReact/MechTruth/issues/33), [#36](https://github.com/operationReact/MechTruth/issues/36) | Template exists; uncertified |
| C13 | Payment | `/app/book/payment` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| C14 | Confirmation | `/app/book/confirmation/:bookingId` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| C15 | My bookings | `/app/activity` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#35](https://github.com/operationReact/MechTruth/issues/35), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| C16 | Live service tracking | `/app/activity/:bookingId` | [#28](https://github.com/operationReact/MechTruth/issues/28), [#30](https://github.com/operationReact/MechTruth/issues/30), [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35), [#39](https://github.com/operationReact/MechTruth/issues/39), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| C17 | Visual Truth Report | `/app/reports/:reportId` | [#28](https://github.com/operationReact/MechTruth/issues/28), [#31](https://github.com/operationReact/MechTruth/issues/31), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| C18 | Finding detail | `/app/reports/:reportId/findings/:findingId` | [#27](https://github.com/operationReact/MechTruth/issues/27), [#28](https://github.com/operationReact/MechTruth/issues/28), [#31](https://github.com/operationReact/MechTruth/issues/31) | Template exists; uncertified |
| C19 | Audited quotation | `/app/quotes/:quoteId` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#30](https://github.com/operationReact/MechTruth/issues/30), [#36](https://github.com/operationReact/MechTruth/issues/36) | Template exists; uncertified |
| C20 | Repair authorization | `/app/quotes/:quoteId/decision` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#30](https://github.com/operationReact/MechTruth/issues/30), [#36](https://github.com/operationReact/MechTruth/issues/36) | Template exists; uncertified |
| C21 | PPI dossier | `/app/ppi/:reportId` | [#28](https://github.com/operationReact/MechTruth/issues/28), [#31](https://github.com/operationReact/MechTruth/issues/31), [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| C22 | VIN Health Locker | `/app/garage/:vehicleId/locker` | [#28](https://github.com/operationReact/MechTruth/issues/28), [#33](https://github.com/operationReact/MechTruth/issues/33) | Template exists; uncertified |
| C23 | Document viewer | `/app/documents/:documentId` | [#28](https://github.com/operationReact/MechTruth/issues/28), [#29](https://github.com/operationReact/MechTruth/issues/29), [#33](https://github.com/operationReact/MechTruth/issues/33) | Template exists; uncertified |
| C24 | Share/export | `/app/garage/:vehicleId/share` | [#33](https://github.com/operationReact/MechTruth/issues/33), [#38](https://github.com/operationReact/MechTruth/issues/38) | Template exists; uncertified |
| C25 | Ownership Shield plans | `/app/shield/plans` | [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| C26 | My membership | `/app/shield` | [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| C27 | Billing/renewals | `/app/shield/billing` | [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| C28 | Maintenance intelligence | `/app/garage/:vehicleId/maintenance` | [#33](https://github.com/operationReact/MechTruth/issues/33), [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| C29 | Notifications | `/app/notifications` | [#33](https://github.com/operationReact/MechTruth/issues/33), [#34](https://github.com/operationReact/MechTruth/issues/34), [#35](https://github.com/operationReact/MechTruth/issues/35), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| C30 | Account | `/app/account` | [#33](https://github.com/operationReact/MechTruth/issues/33), [#38](https://github.com/operationReact/MechTruth/issues/38), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| C31 | Support | `/app/support` | [#36](https://github.com/operationReact/MechTruth/issues/36) | Template exists; uncertified |
| C32 | Privacy/consent | `/app/account/privacy` | [#33](https://github.com/operationReact/MechTruth/issues/33), [#38](https://github.com/operationReact/MechTruth/issues/38) | Template exists; uncertified |
| A01 | Advocate access | `/advocate/login` | [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| A02 | Today | `/advocate` | [#35](https://github.com/operationReact/MechTruth/issues/35), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| A03 | Assignments | `/advocate/jobs` | [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| A04 | Assignment detail | `/advocate/jobs/:bookingId` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#30](https://github.com/operationReact/MechTruth/issues/30), [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| A05 | Navigation/check-in | `/advocate/jobs/:bookingId/check-in` | [#27](https://github.com/operationReact/MechTruth/issues/27), [#30](https://github.com/operationReact/MechTruth/issues/30), [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| A06 | Vehicle baseline | `/advocate/jobs/:bookingId/baseline` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#27](https://github.com/operationReact/MechTruth/issues/27), [#30](https://github.com/operationReact/MechTruth/issues/30) | Template exists; uncertified |
| A07 | Inspection checklist | `/advocate/jobs/:bookingId/checklist` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#31](https://github.com/operationReact/MechTruth/issues/31) | Template exists; uncertified |
| A08 | Diagnostic connection | `/advocate/jobs/:bookingId/device` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#37](https://github.com/operationReact/MechTruth/issues/37), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| A09 | Live telemetry | `/advocate/jobs/:bookingId/telemetry` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#31](https://github.com/operationReact/MechTruth/issues/31) | Template exists; uncertified |
| A10 | Analog measurements | `/advocate/jobs/:bookingId/measurements` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#31](https://github.com/operationReact/MechTruth/issues/31) | Template exists; uncertified |
| A11 | Evidence capture | `/advocate/jobs/:bookingId/capture` | [#27](https://github.com/operationReact/MechTruth/issues/27), [#31](https://github.com/operationReact/MechTruth/issues/31) | Template exists; uncertified |
| A12 | Evidence library | `/advocate/jobs/:bookingId/evidence` | [#27](https://github.com/operationReact/MechTruth/issues/27) | Template exists; uncertified |
| A13 | Finding editor | `/advocate/jobs/:bookingId/findings/:findingId` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#27](https://github.com/operationReact/MechTruth/issues/27), [#28](https://github.com/operationReact/MechTruth/issues/28), [#31](https://github.com/operationReact/MechTruth/issues/31) | Template exists; uncertified |
| A14 | OCR review | `/advocate/jobs/:bookingId/ocr` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| A15 | OEM matching | `/advocate/jobs/:bookingId/benchmarks` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| A16 | Audit workspace | `/advocate/jobs/:bookingId/audit` | [#29](https://github.com/operationReact/MechTruth/issues/29) | Template exists; uncertified |
| A17 | Proxy verification | `/advocate/jobs/:bookingId/mandate` | [#30](https://github.com/operationReact/MechTruth/issues/30) | Template exists; uncertified |
| A18 | Negotiation | `/advocate/jobs/:bookingId/negotiation` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#30](https://github.com/operationReact/MechTruth/issues/30) | Template exists; uncertified |
| A19 | Additional work | `/advocate/jobs/:bookingId/changes` | [#30](https://github.com/operationReact/MechTruth/issues/30) | Template exists; uncertified |
| A20 | Post-repair verification | `/advocate/jobs/:bookingId/verification` | [#30](https://github.com/operationReact/MechTruth/issues/30) | Template exists; uncertified |
| A21 | PPI workspace | `/advocate/jobs/:bookingId/ppi` | [#31](https://github.com/operationReact/MechTruth/issues/31) | Template exists; uncertified |
| A22 | Report builder | `/advocate/jobs/:bookingId/report` | [#27](https://github.com/operationReact/MechTruth/issues/27), [#28](https://github.com/operationReact/MechTruth/issues/28), [#30](https://github.com/operationReact/MechTruth/issues/30), [#31](https://github.com/operationReact/MechTruth/issues/31), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| A23 | Offline sync | `/advocate/sync` | [#27](https://github.com/operationReact/MechTruth/issues/27), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| A24 | Professional profile | `/advocate/profile` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#35](https://github.com/operationReact/MechTruth/issues/35), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| A25 | Availability | `/advocate/availability` | [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D01 | Staff access | `/ops/login` | [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| D02 | Overview | `/ops` | [#36](https://github.com/operationReact/MechTruth/issues/36), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| D03 | Bookings | `/ops/bookings` | [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D04 | Booking details | `/ops/bookings/:bookingId` | [#30](https://github.com/operationReact/MechTruth/issues/30), [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D05 | Dispatch board | `/ops/dispatch` | [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D06 | Matching/reassignment | `/ops/dispatch/:bookingId` | [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D07 | Zone/capacity | `/ops/zones` | [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D08 | Advocates | `/ops/advocates` | [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D09 | Advocate detail | `/ops/advocates/:advisorId` | [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D10 | Credentials/kits | `/ops/credentials` | [#35](https://github.com/operationReact/MechTruth/issues/35) | Template exists; uncertified |
| D11 | Customers | `/ops/customers` | [#33](https://github.com/operationReact/MechTruth/issues/33) | Template exists; uncertified |
| D12 | VIN records | `/ops/vehicles` | [#33](https://github.com/operationReact/MechTruth/issues/33) | Template exists; uncertified |
| D13 | Review queue | `/ops/reviews` | [#27](https://github.com/operationReact/MechTruth/issues/27), [#28](https://github.com/operationReact/MechTruth/issues/28), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| D14 | Truth Report review | `/ops/reviews/:reportId` | [#27](https://github.com/operationReact/MechTruth/issues/27), [#28](https://github.com/operationReact/MechTruth/issues/28), [#30](https://github.com/operationReact/MechTruth/issues/30), [#31](https://github.com/operationReact/MechTruth/issues/31) | Template exists; uncertified |
| D15 | Quote audit review | `/ops/audits/:quoteId` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#30](https://github.com/operationReact/MechTruth/issues/30) | Template exists; uncertified |
| D16 | Data Control Center | `/ops/intelligence` | [#29](https://github.com/operationReact/MechTruth/issues/29) | Template exists; uncertified |
| D17 | Vehicle/parts catalogue | `/ops/intelligence/catalogue` | [#26](https://github.com/operationReact/MechTruth/issues/26), [#29](https://github.com/operationReact/MechTruth/issues/29) | Template exists; uncertified |
| D18 | OEM benchmarks | `/ops/intelligence/benchmarks` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| D19 | Diagnostic templates/rules | `/ops/intelligence/templates` | [#26](https://github.com/operationReact/MechTruth/issues/26) | Template exists; uncertified |
| D20 | Subscriptions | `/ops/subscriptions` | [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| D21 | Finance | `/ops/finance` | [#34](https://github.com/operationReact/MechTruth/issues/34), [#36](https://github.com/operationReact/MechTruth/issues/36), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| D22 | Support/disputes | `/ops/support` | [#36](https://github.com/operationReact/MechTruth/issues/36) | Template exists; uncertified |
| D23 | Notifications | `/ops/notifications` | [#32](https://github.com/operationReact/MechTruth/issues/32), [#35](https://github.com/operationReact/MechTruth/issues/35), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| D24 | Permissions/audit | `/ops/security` | [#36](https://github.com/operationReact/MechTruth/issues/36), [#38](https://github.com/operationReact/MechTruth/issues/38), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| D25 | Integration health | `/ops/integrations` | [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#39](https://github.com/operationReact/MechTruth/issues/39), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| D26 | Analytics | `/ops/analytics` | [#28](https://github.com/operationReact/MechTruth/issues/28), [#34](https://github.com/operationReact/MechTruth/issues/34), [#36](https://github.com/operationReact/MechTruth/issues/36), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| D27 | Fleet organizations | `/ops/fleets` | [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| F01 | Overview | `/fleet` | [#34](https://github.com/operationReact/MechTruth/issues/34), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| F02 | Vehicles | `/fleet/vehicles` | [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| F03 | Vehicle detail | `/fleet/vehicles/:vehicleId` | [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| F04 | Bulk invoice upload | `/fleet/upload` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#34](https://github.com/operationReact/MechTruth/issues/34), [#39](https://github.com/operationReact/MechTruth/issues/39) | Template exists; uncertified |
| F05 | Audit queue | `/fleet/audits` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| F06 | Audit report | `/fleet/audits/:auditId` | [#29](https://github.com/operationReact/MechTruth/issues/29), [#34](https://github.com/operationReact/MechTruth/issues/34) | Template exists; uncertified |
| F07 | Reimbursement | `/fleet/reimbursements` | [#34](https://github.com/operationReact/MechTruth/issues/34), [#41](https://github.com/operationReact/MechTruth/issues/41) | Template exists; uncertified |
| F08 | Organization settings | `/fleet/settings` | [#34](https://github.com/operationReact/MechTruth/issues/34), [#38](https://github.com/operationReact/MechTruth/issues/38), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| W01 | Marketing homepage | `/` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#36](https://github.com/operationReact/MechTruth/issues/36), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| W02 | Service detail template | `/services/:track` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#36](https://github.com/operationReact/MechTruth/issues/36) | Template exists; uncertified |
| W03 | Policy template | `/legal/:document` | [#33](https://github.com/operationReact/MechTruth/issues/33), [#36](https://github.com/operationReact/MechTruth/issues/36), [#38](https://github.com/operationReact/MechTruth/issues/38), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| W04 | Contact/help | `/contact` | [#25](https://github.com/operationReact/MechTruth/issues/25), [#36](https://github.com/operationReact/MechTruth/issues/36), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| E01 | Application welcome | `/welcome` | [#33](https://github.com/operationReact/MechTruth/issues/33), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |
| E02 | Corporate login | `/fleet/login` | [#34](https://github.com/operationReact/MechTruth/issues/34), [#37](https://github.com/operationReact/MechTruth/issues/37), [#38](https://github.com/operationReact/MechTruth/issues/38), [#40](https://github.com/operationReact/MechTruth/issues/40) | Template exists; uncertified |

## Proposed missing or expanded views

| ID | View or state | Ticket | Status |
|---|---|---|---|
| X01 | Urgency and service-mode selection | [#25](https://github.com/operationReact/MechTruth/issues/25) | Planned; route/subview TBD |
| X02 | Manual vehicle selector (make/model/year/variant/powertrain) | [#25](https://github.com/operationReact/MechTruth/issues/25) | Planned; route/subview TBD |
| X03 | Quote document selection, preview and retry | [#25](https://github.com/operationReact/MechTruth/issues/25) | Planned; route/subview TBD |
| X04 | PPI seller details, location and consent | [#25](https://github.com/operationReact/MechTruth/issues/25) | Planned; route/subview TBD |
| X05 | WhatsApp intake and handoff preview | [#25](https://github.com/operationReact/MechTruth/issues/25) | Planned; route/subview TBD |
| X06 | Architecture and subsystem-specific inspection matrix | [#26](https://github.com/operationReact/MechTruth/issues/26) | Planned; route/subview TBD |
| X07 | ECU module discovery, DTC and freeze-frame detail | [#26](https://github.com/operationReact/MechTruth/issues/26) | Planned; route/subview TBD |
| X08 | Telemetry trend and supported active-test preview | [#26](https://github.com/operationReact/MechTruth/issues/26) | Planned; route/subview TBD |
| X09 | OEM gateway authorization and unsupported-device state | [#26](https://github.com/operationReact/MechTruth/issues/26) | Planned; route/subview TBD |
| X10 | Hybrid/EV battery and thermal detail | [#26](https://github.com/operationReact/MechTruth/issues/26) | Planned; route/subview TBD |
| X11 | Analog measurement history and units | [#26](https://github.com/operationReact/MechTruth/issues/26) | Planned; route/subview TBD |
| X12 | Evidence detail, provenance and attachment-to-finding editor | [#27](https://github.com/operationReact/MechTruth/issues/27) | Planned; route/subview TBD |
| X13 | Offline queue, conflict and retry detail | [#27](https://github.com/operationReact/MechTruth/issues/27) | Planned; route/subview TBD |
| X14 | Report revision, review feedback and publication history | [#28](https://github.com/operationReact/MechTruth/issues/28) | Planned; route/subview TBD |
| X15 | Customer report export and delivery failure state | [#28](https://github.com/operationReact/MechTruth/issues/28) | Planned; route/subview TBD |
| X16 | OCR extraction corrections and confidence detail | [#29](https://github.com/operationReact/MechTruth/issues/29) | Planned; route/subview TBD |
| X17 | OEM reference source, part fitment and labour evidence | [#29](https://github.com/operationReact/MechTruth/issues/29) | Planned; route/subview TBD |
| X18 | Quote revision and line-by-line negotiation comparison | [#29](https://github.com/operationReact/MechTruth/issues/29) | Planned; route/subview TBD |
| X19 | Baseline walkaround, recall/TSB/warranty review | [#30](https://github.com/operationReact/MechTruth/issues/30) | Planned; route/subview TBD |
| X20 | Customer additional-work request and decision | [#30](https://github.com/operationReact/MechTruth/issues/30) | Planned; route/subview TBD |
| X21 | Revised job-card and post-repair sign-off | [#30](https://github.com/operationReact/MechTruth/issues/30) | Planned; route/subview TBD |
| X22 | PPI document and identity verification | [#31](https://github.com/operationReact/MechTruth/issues/31) | Planned; route/subview TBD |
| X23 | Panel-level paint depth, structure and flood map | [#31](https://github.com/operationReact/MechTruth/issues/31) | Planned; route/subview TBD |
| X24 | Road test, tyres, steering, brakes and NVH | [#31](https://github.com/operationReact/MechTruth/issues/31) | Planned; route/subview TBD |
| X25 | Hidden-fault/odometer history and era-specific PPI checks | [#31](https://github.com/operationReact/MechTruth/issues/31) | Planned; route/subview TBD |
| X26 | Buyer health score, deal-breakers and OEM deductions | [#31](https://github.com/operationReact/MechTruth/issues/31) | Planned; route/subview TBD |
| X27 | Express escalation request and reserve availability | [#32](https://github.com/operationReact/MechTruth/issues/32) | Planned; route/subview TBD |
| X28 | Slot conflict, reschedule and cancellation flow | [#32](https://github.com/operationReact/MechTruth/issues/32) | Planned; route/subview TBD |
| X29 | Guest session resume, OTP resend/expiry/error preview | [#33](https://github.com/operationReact/MechTruth/issues/33) | Planned; route/subview TBD |
| X30 | VIN ownership, prospect-to-owned conversion and multi-car management | [#33](https://github.com/operationReact/MechTruth/issues/33) | Planned; route/subview TBD |
| X31 | Vehicle-scoped consent, buyer share and revoke | [#33](https://github.com/operationReact/MechTruth/issues/33) | Planned; route/subview TBD |
| X32 | VIN chronology and verified resale dossier | [#33](https://github.com/operationReact/MechTruth/issues/33) | Planned; route/subview TBD |
| X33 | Plan benefit and credit usage ledger | [#34](https://github.com/operationReact/MechTruth/issues/34) | Planned; route/subview TBD |
| X34 | PPI purchase and upgrade-credit redemption | [#34](https://github.com/operationReact/MechTruth/issues/34) | Planned; route/subview TBD |
| X35 | Renewal, failed payment and entitlement expiry | [#34](https://github.com/operationReact/MechTruth/issues/34) | Planned; route/subview TBD |
| X36 | Fleet onboarding and VIN enrollment | [#34](https://github.com/operationReact/MechTruth/issues/34) | Planned; route/subview TBD |
| X37 | Corporate invoice review and reimbursement detail | [#34](https://github.com/operationReact/MechTruth/issues/34) | Planned; route/subview TBD |
| X38 | Fleet monthly billing and VIN health history | [#34](https://github.com/operationReact/MechTruth/issues/34) | Planned; route/subview TBD |
| X39 | Match candidate explanation and no-qualified-advisor state | [#35](https://github.com/operationReact/MechTruth/issues/35) | Planned; route/subview TBD |
| X40 | Watchdog reassignment and customer/advocate handoff timeline | [#35](https://github.com/operationReact/MechTruth/issues/35) | Planned; route/subview TBD |
| X41 | Conflict-of-interest declaration, random quality audit and incident review | [#36](https://github.com/operationReact/MechTruth/issues/36) | Planned; route/subview TBD |
| X42 | Workshop access-denial and dispute resolution | [#36](https://github.com/operationReact/MechTruth/issues/36) | Planned; route/subview TBD |
| X43 | Privacy consent history, access/export and revocation | [#38](https://github.com/operationReact/MechTruth/issues/38) | Planned; route/subview TBD |
| X44 | Security audit and incident detail | [#38](https://github.com/operationReact/MechTruth/issues/38) | Planned; route/subview TBD |
| X45 | Integration failure/retry and operational incident detail | [#39](https://github.com/operationReact/MechTruth/issues/39) | Planned; route/subview TBD |
| X46 | Universal loading, empty, error, offline and forbidden states | [#40](https://github.com/operationReact/MechTruth/issues/40) | Planned; route/subview TBD |
| X47 | Role switching, session exit and demo reset | [#40](https://github.com/operationReact/MechTruth/issues/40) | Planned; route/subview TBD |
| X48 | SLA breach, escalation and operational KPI drill-down | [#41](https://github.com/operationReact/MechTruth/issues/41) | Planned; route/subview TBD |

## Acceptance criteria and test identifiers

Each row has a planned positive case (demonstrate the criterion) and a negative/failure case (violate the criterion and verify safe handling). The issue contains domain-specific test design. Expand each case into fixtures, steps and expected outcomes before execution; IDs are not evidence of executed tests. Screen-level NAV (entry/back/deep link), ACT (every action), STATE (loading/empty/error/permission/offline), VIS (both themes/mobile/desktop), A11Y (keyboard/focus/contrast/touch) IDs are recorded in JSON. For each actual UI view enumerate controls, allowed actors, destinations, expected mutations and failure states. No test passes inferred from route existence.

| Criterion | Issue | Acceptance check | Test IDs | Evidence |
|---|---|---|---|---|
| FR-1-AC01 | [#25](https://github.com/operationReact/MechTruth/issues/25) | Guest selects A/B/C before sign-in | FR-1-AC01-P, FR-1-AC01-N | Not verified |
| FR-1-AC02 | [#25](https://github.com/operationReact/MechTruth/issues/25) | standard/express and doorstep/workshop/remote modes are valid per track | FR-1-AC02-P, FR-1-AC02-N | Not verified |
| FR-1-AC03 | [#25](https://github.com/operationReact/MechTruth/issues/25) | registration lookup fills complete profile and kit requirement | FR-1-AC03-P, FR-1-AC03-N | Not verified |
| FR-1-AC04 | [#25](https://github.com/operationReact/MechTruth/issues/25) | manual fallback preserves input | FR-1-AC04-P, FR-1-AC04-N | Not verified |
| FR-1-AC05 | [#25](https://github.com/operationReact/MechTruth/issues/25) | validate required fields, quote image/PDF, seller permission, fee and payment outcomes | FR-1-AC05-P, FR-1-AC05-N | Not verified |
| FR-1-AC06 | [#25](https://github.com/operationReact/MechTruth/issues/25) | success creates distinct booking ID, failure/cancel/retry does not duplicate | FR-1-AC06-P, FR-1-AC06-N | Not verified |
| FR-1-AC07 | [#25](https://github.com/operationReact/MechTruth/issues/25) | web/app/WhatsApp handoff preserves intent. | FR-1-AC07-P, FR-1-AC07-N | Not verified |
| FR-2-AC01 | [#26](https://github.com/operationReact/MechTruth/issues/26) | Cover mechanical, EFI, BS4/BS6 petrol/diesel, CNG, hybrid and BEV | FR-2-AC01-P, FR-2-AC01-N | Not verified |
| FR-2-AC02 | [#26](https://github.com/operationReact/MechTruth/issues/26) | cover powertrain, transmission, HVAC, steering/brakes/safety, electrical and body systems where applicable | FR-2-AC02-P, FR-2-AC02-N | Not verified |
| FR-2-AC03 | [#26](https://github.com/operationReact/MechTruth/issues/26) | distinguish supported/unavailable/not tested | FR-2-AC03-P, FR-2-AC03-N | Not verified |
| FR-2-AC04 | [#26](https://github.com/operationReact/MechTruth/issues/26) | record units, reference provenance, timestamp and evidence | FR-2-AC04-P, FR-2-AC04-N | Not verified |
| FR-2-AC05 | [#26](https://github.com/operationReact/MechTruth/issues/26) | isolate component vs assembly only from sufficient evidence | FR-2-AC05-P, FR-2-AC05-N | Not verified |
| FR-2-AC06 | [#26](https://github.com/operationReact/MechTruth/issues/26) | architecture change cannot reuse unrelated results | FR-2-AC06-P, FR-2-AC06-N | Not verified |
| FR-2-AC07 | [#26](https://github.com/operationReact/MechTruth/issues/26) | licensed authorization for supported diagnostics only. | FR-2-AC07-P, FR-2-AC07-N | Not verified |
| FR-3-AC01 | [#27](https://github.com/operationReact/MechTruth/issues/27) | Each Critical and Monitor finding has its own timestamped image/video/graph/gauge/paint evidence | FR-3-AC01-P, FR-3-AC01-N | Not verified |
| FR-3-AC02 | [#27](https://github.com/operationReact/MechTruth/issues/27) | preserve source metadata and case/vehicle linkage | FR-3-AC02-P, FR-3-AC02-N | Not verified |
| FR-3-AC03 | [#27](https://github.com/operationReact/MechTruth/issues/27) | offline queued/uploading/verified/failed states | FR-3-AC03-P, FR-3-AC03-N | Not verified |
| FR-3-AC04 | [#27](https://github.com/operationReact/MechTruth/issues/27) | reviewer cannot approve missing, unrelated or unverified evidence | FR-3-AC04-P, FR-3-AC04-N | Not verified |
| FR-3-AC05 | [#27](https://github.com/operationReact/MechTruth/issues/27) | append-only audit trail and signed hashes | FR-3-AC05-P, FR-3-AC05-N | Not verified |
| FR-3-AC06 | [#27](https://github.com/operationReact/MechTruth/issues/27) | access and retention controls. | FR-3-AC06-P, FR-3-AC06-N | Not verified |
| FR-4-AC01 | [#28](https://github.com/operationReact/MechTruth/issues/28) | Plain-language report with vehicle, booking, verified evidence, severity and explanation | FR-4-AC01-P, FR-4-AC01-N | Not verified |
| FR-4-AC02 | [#28](https://github.com/operationReact/MechTruth/issues/28) | red Critical, amber Monitor, green Unnecessary/Clear | FR-4-AC02-P, FR-4-AC02-N | Not verified |
| FR-4-AC03 | [#28](https://github.com/operationReact/MechTruth/issues/28) | explicit unknown/not tested (proposed distinction, not a verified healthy result) | FR-4-AC03-P, FR-4-AC03-N | Not verified |
| FR-4-AC04 | [#28](https://github.com/operationReact/MechTruth/issues/28) | versioned draft→review→return→approve→publish, only approved report reaches correct owner/VIN | FR-4-AC04-P, FR-4-AC04-N | Not verified |
| FR-4-AC05 | [#28](https://github.com/operationReact/MechTruth/issues/28) | notification and export | FR-4-AC05-P, FR-4-AC05-N | Not verified |
| FR-4-AC06 | [#28](https://github.com/operationReact/MechTruth/issues/28) | no fabricated health or savings. | FR-4-AC06-P, FR-4-AC06-N | Not verified |
| FR-5-AC01 | [#29](https://github.com/operationReact/MechTruth/issues/29) | Preserve source PDF/image | FR-5-AC01-P, FR-5-AC01-N | Not verified |
| FR-5-AC02 | [#29](https://github.com/operationReact/MechTruth/issues/29) | extract part number/description, quantity, unit price, labor code/hours and tax | FR-5-AC02-P, FR-5-AC02-N | Not verified |
| FR-5-AC03 | [#29](https://github.com/operationReact/MechTruth/issues/29) | correct uncertain extraction | FR-5-AC03-P, FR-5-AC03-N | Not verified |
| FR-5-AC04 | [#29](https://github.com/operationReact/MechTruth/issues/29) | use VIN-specific versioned genuine MRP, FRT and maintenance sources | FR-5-AC04-P, FR-5-AC04-N | Not verified |
| FR-5-AC05 | [#29](https://github.com/operationReact/MechTruth/issues/29) | flag markup, overlap and unsupported add-ons | FR-5-AC05-P, FR-5-AC05-N | Not verified |
| FR-5-AC06 | [#29](https://github.com/operationReact/MechTruth/issues/29) | unknown prices stay unknown | FR-5-AC06-P, FR-5-AC06-N | Not verified |
| FR-5-AC07 | [#29](https://github.com/operationReact/MechTruth/issues/29) | comparable totals and savings only | FR-5-AC07-P, FR-5-AC07-N | Not verified |
| FR-5-AC08 | [#29](https://github.com/operationReact/MechTruth/issues/29) | immutable revision and scope approval | FR-5-AC08-P, FR-5-AC08-N | Not verified |
| FR-5-AC09 | [#29](https://github.com/operationReact/MechTruth/issues/29) | corporate invoices use same audit logic. | FR-5-AC09-P, FR-5-AC09-N | Not verified |
| FR-6-AC01 | [#30](https://github.com/operationReact/MechTruth/issues/30) | Customer chooses workshop | FR-6-AC01-P, FR-6-AC01-N | Not verified |
| FR-6-AC02 | [#30](https://github.com/operationReact/MechTruth/issues/30) | mandate optional and scope-bound | FR-6-AC02-P, FR-6-AC02-N | Not verified |
| FR-6-AC03 | [#30](https://github.com/operationReact/MechTruth/issues/30) | timestamped baseline symptoms, odometer, fuel, lights and photos | FR-6-AC03-P, FR-6-AC03-N | Not verified |
| FR-6-AC04 | [#30](https://github.com/operationReact/MechTruth/issues/30) | recall/warranty/TSB checked or unknown | FR-6-AC04-P, FR-6-AC04-N | Not verified |
| FR-6-AC05 | [#30](https://github.com/operationReact/MechTruth/issues/30) | demand evidence, negotiate and record outcome | FR-6-AC05-P, FR-6-AC05-N | Not verified |
| FR-6-AC06 | [#30](https://github.com/operationReact/MechTruth/issues/30) | only current approved quote scope can proceed | FR-6-AC06-P, FR-6-AC06-N | Not verified |
| FR-6-AC07 | [#30](https://github.com/operationReact/MechTruth/issues/30) | new work blocked pending documented owner decision | FR-6-AC07-P, FR-6-AC07-N | Not verified |
| FR-6-AC08 | [#30](https://github.com/operationReact/MechTruth/issues/30) | inspect returned parts and compare post-scan, then deliver report | FR-6-AC08-P, FR-6-AC08-N | Not verified |
| FR-6-AC09 | [#30](https://github.com/operationReact/MechTruth/issues/30) | no repair execution or custody implied. | FR-6-AC09-P, FR-6-AC09-N | Not verified |
| FR-7-AC01 | [#31](https://github.com/operationReact/MechTruth/issues/31) | Cover VIN/RC, engine, loan/insurance/challans | FR-7-AC01-P, FR-7-AC01-N | Not verified |
| FR-7-AC02 | [#31](https://github.com/operationReact/MechTruth/issues/31) | panel paint, welds, glass, flood, suspension, brakes, tires and road test | FR-7-AC02-P, FR-7-AC02-N | Not verified |
| FR-7-AC03 | [#31](https://github.com/operationReact/MechTruth/issues/31) | cold start | FR-7-AC03-P, FR-7-AC03-N | Not verified |
| FR-7-AC04 | [#31](https://github.com/operationReact/MechTruth/issues/31) | ECU/readiness/cleared codes and odometer consistency | FR-7-AC04-P, FR-7-AC04-N | Not verified |
| FR-7-AC05 | [#31](https://github.com/operationReact/MechTruth/issues/31) | era-specific mechanical/ICE/hybrid/EV checks | FR-7-AC05-P, FR-7-AC05-N | Not verified |
| FR-7-AC06 | [#31](https://github.com/operationReact/MechTruth/issues/31) | score only on approved methodology and observed data | FR-7-AC06-P, FR-7-AC06-N | Not verified |
| FR-7-AC07 | [#31](https://github.com/operationReact/MechTruth/issues/31) | itemized verified deductions and healthy/unknown systems | FR-7-AC07-P, FR-7-AC07-N | Not verified |
| FR-7-AC08 | [#31](https://github.com/operationReact/MechTruth/issues/31) | buyer consent and ownership transition. | FR-7-AC08-P, FR-7-AC08-N | Not verified |
| FR-8-AC01 | [#32](https://github.com/operationReact/MechTruth/issues/32) | Cold-start 08–10:30 for symptoms/PPI | FR-8-AC01-P, FR-8-AC01-N | Not verified |
| FR-8-AC02 | [#32](https://github.com/operationReact/MechTruth/issues/32) | peak-heat 11:30–15:30 for AC/thermal | FR-8-AC02-P, FR-8-AC02-N | Not verified |
| FR-8-AC03 | [#32](https://github.com/operationReact/MechTruth/issues/32) | later 16–19 for audit/post-scan | FR-8-AC03-P, FR-8-AC03-N | Not verified |
| FR-8-AC04 | [#32](https://github.com/operationReact/MechTruth/issues/32) | 5 km micro-zone, 60+30 min allocation, protect 20% reserve, express T−3h window | FR-8-AC04-P, FR-8-AC04-N | Not verified |
| FR-8-AC05 | [#32](https://github.com/operationReact/MechTruth/issues/32) | show no eligible slot and alternate choices | FR-8-AC05-P, FR-8-AC05-N | Not verified |
| FR-8-AC06 | [#32](https://github.com/operationReact/MechTruth/issues/32) | T−2h reminders | FR-8-AC06-P, FR-8-AC06-N | Not verified |
| FR-8-AC07 | [#32](https://github.com/operationReact/MechTruth/issues/32) | cancel/reschedule reclaims capacity without duplication. | FR-8-AC07-P, FR-8-AC07-N | Not verified |
| FR-9-AC01 | [#33](https://github.com/operationReact/MechTruth/issues/33) | Intent-first guest flow, optional mock OTP UI, real production OTP with no upfront password | FR-9-AC01-P, FR-9-AC01-N | Not verified |
| FR-9-AC02 | [#33](https://github.com/operationReact/MechTruth/issues/33) | 120s timed journey | FR-9-AC02-P, FR-9-AC02-N | Not verified |
| FR-9-AC03 | [#33](https://github.com/operationReact/MechTruth/issues/33) | lookup/manual fallback | FR-9-AC03-P, FR-9-AC03-N | Not verified |
| FR-9-AC04 | [#33](https://github.com/operationReact/MechTruth/issues/33) | separate owner vs buyer, distinct vehicles | FR-9-AC04-P, FR-9-AC04-N | Not verified |
| FR-9-AC05 | [#33](https://github.com/operationReact/MechTruth/issues/33) | optional mandate | FR-9-AC05-P, FR-9-AC05-N | Not verified |
| FR-9-AC06 | [#33](https://github.com/operationReact/MechTruth/issues/33) | immutable chronology linked to VIN with original/revised records, scans and photos | FR-9-AC06-P, FR-9-AC06-N | Not verified |
| FR-9-AC07 | [#33](https://github.com/operationReact/MechTruth/issues/33) | authorized expiring share/revocation and maintenance reminders. | FR-9-AC07-P, FR-9-AC07-N | Not verified |
| FR-10-AC01 | [#34](https://github.com/operationReact/MechTruth/issues/34) | Implement all Basic/Shield/Pro/Household benefits, limits, visit/PPI discounts, proxy allowances, priority SLA, checklist/locker access | FR-10-AC01-P, FR-10-AC01-N | Not verified |
| FR-10-AC02 | [#34](https://github.com/operationReact/MechTruth/issues/34) | credit eligibility and expiry, renewal/cancellation/payment outcomes | FR-10-AC02-P, FR-10-AC02-N | Not verified |
| FR-10-AC03 | [#34](https://github.com/operationReact/MechTruth/issues/34) | savings-based upgrade and year-3 warranty outreach | FR-10-AC03-P, FR-10-AC03-N | Not verified |
| FR-10-AC04 | [#34](https://github.com/operationReact/MechTruth/issues/34) | per-VIN corporate fees, organization isolation, submit→audit→reimburse and health history | FR-10-AC04-P, FR-10-AC04-N | Not verified |
| FR-10-AC05 | [#34](https://github.com/operationReact/MechTruth/issues/34) | no vendor/workshop revenue. | FR-10-AC05-P, FR-10-AC05-N | Not verified |
| FR-11-AC01 | [#35](https://github.com/operationReact/MechTruth/issues/35) | Booking-created event extracts track, architecture, exact skill/kit/certification and priority | FR-11-AC01-P, FR-11-AC01-N | Not verified |
| FR-11-AC02 | [#35](https://github.com/operationReact/MechTruth/issues/35) | eligible active zone candidates only | FR-11-AC02-P, FR-11-AC02-N | Not verified |
| FR-11-AC03 | [#35](https://github.com/operationReact/MechTruth/issues/35) | 90-min overlap protection, max 5/day, reserve | FR-11-AC03-P, FR-11-AC03-N | Not verified |
| FR-11-AC04 | [#35](https://github.com/operationReact/MechTruth/issues/35) | 50/30/20 scoring | FR-11-AC04-P, FR-11-AC04-N | Not verified |
| FR-11-AC05 | [#35](https://github.com/operationReact/MechTruth/issues/35) | 30s atomic slot lock | FR-11-AC05-P, FR-11-AC05-N | Not verified |
| FR-11-AC06 | [#35](https://github.com/operationReact/MechTruth/issues/35) | customer/advocate assignment payload | FR-11-AC06-P, FR-11-AC06-N | Not verified |
| FR-11-AC07 | [#35](https://github.com/operationReact/MechTruth/issues/35) | T−60 check and >15min overrun reassignment to next qualified adjacent-zone candidate | FR-11-AC07-P, FR-11-AC07-N | Not verified |
| FR-11-AC08 | [#35](https://github.com/operationReact/MechTruth/issues/35) | no match escalation and notifications. | FR-11-AC08-P, FR-11-AC08-N | Not verified |
| GOV-AC01 | [#36](https://github.com/operationReact/MechTruth/issues/36) | No parts sales, referral revenue, vendor rebates, vehicle brokerage or forced workshop | GOV-AC01-P, GOV-AC01-N | Not verified |
| GOV-AC02 | [#36](https://github.com/operationReact/MechTruth/issues/36) | customer retains choice | GOV-AC02-P, GOV-AC02-N | Not verified |
| GOV-AC03 | [#36](https://github.com/operationReact/MechTruth/issues/36) | report scope and limitations explicit | GOV-AC03-P, GOV-AC03-N | Not verified |
| GOV-AC04 | [#36](https://github.com/operationReact/MechTruth/issues/36) | audit complaints, random checks and suspected collusion | GOV-AC04-P, GOV-AC04-N | Not verified |
| GOV-AC05 | [#36](https://github.com/operationReact/MechTruth/issues/36) | define responsibilities and approval before reuse of old backend | GOV-AC05-P, GOV-AC05-N | Not verified |
| GOV-AC06 | [#36](https://github.com/operationReact/MechTruth/issues/36) | record unresolved policy decisions. | GOV-AC06-P, GOV-AC06-N | Not verified |
| ARCH-AC01 | [#37](https://github.com/operationReact/MechTruth/issues/37) | Record architecture decision for React Native Android/iOS + Swift/Kotlin bridges | ARCH-AC01-P, ARCH-AC01-N | Not verified |
| ARCH-AC02 | [#37](https://github.com/operationReact/MechTruth/issues/37) | Next.js React19/TS/Tailwind or obtain documented deviation | ARCH-AC02-P, ARCH-AC02-N | Not verified |
| ARCH-AC03 | [#37](https://github.com/operationReact/MechTruth/issues/37) | NestJS booking/dispatch and Python3.12 FastAPI OCR/telemetry or approved change | ARCH-AC03-P, ARCH-AC03-N | Not verified |
| ARCH-AC04 | [#37](https://github.com/operationReact/MechTruth/issues/37) | Postgres16/PostGIS, TimescaleDB, Redis7, Kafka/SQS, S3 Object Lock, CloudFront | ARCH-AC04-P, ARCH-AC04-N | Not verified |
| ARCH-AC05 | [#37](https://github.com/operationReact/MechTruth/issues/37) | migration/ADR for existing database | ARCH-AC05-P, ARCH-AC05-N | Not verified |
| ARCH-AC06 | [#37](https://github.com/operationReact/MechTruth/issues/37) | API Gateway/Kong, OAuth/JWT | ARCH-AC06-P, ARCH-AC06-N | Not verified |
| ARCH-AC07 | [#37](https://github.com/operationReact/MechTruth/issues/37) | define seven core TRD endpoint contracts (onboarding, bookings, reassign, proxy signing, ingest, quote audit, VIN locker) | ARCH-AC07-P, ARCH-AC07-N | Not verified |
| ARCH-AC08 | [#37](https://github.com/operationReact/MechTruth/issues/37) | preserve private boundaries and backwards compatibility. | ARCH-AC08-P, ARCH-AC08-N | Not verified |
| SEC-AC01 | [#38](https://github.com/operationReact/MechTruth/issues/38) | Require production identity/role and object authorization, customer/advocate/ops/fleet separation | SEC-AC01-P, SEC-AC01-N | Not verified |
| SEC-AC02 | [#38](https://github.com/operationReact/MechTruth/issues/38) | OTP anti-abuse, encrypted SQLCipher offline store, TLS1.3/AES256, idempotent uploads, WORM evidence/hash chain, GPS/time integrity, share scopes/revocation and audit | SEC-AC02-P, SEC-AC02-N | Not verified |
| SEC-AC03 | [#38](https://github.com/operationReact/MechTruth/issues/38) | reconcile permanent VIN report history with seven-year telemetry retention | SEC-AC03-P, SEC-AC03-N | Not verified |
| SEC-AC04 | [#38](https://github.com/operationReact/MechTruth/issues/38) | legal DPDP review | SEC-AC04-P, SEC-AC04-N | Not verified |
| SEC-AC05 | [#38](https://github.com/operationReact/MechTruth/issues/38) | no real credentials in mock. | SEC-AC05-P, SEC-AC05-N | Not verified |
| INT-AC01 | [#39](https://github.com/operationReact/MechTruth/issues/39) | Maintain provider contracts for Vahan/manual fallback, WhatsApp/OTP, e-sign, Razorpay/Cashfree, map/GPS, OCR, approved OEM references, diagnostic VCI/SGW and object storage | INT-AC01-P, INT-AC01-N | Not verified |
| INT-AC02 | [#39](https://github.com/operationReact/MechTruth/issues/39) | simulate pending/timeout/retry/unsupported states | INT-AC02-P, INT-AC02-N | Not verified |
| INT-AC03 | [#39](https://github.com/operationReact/MechTruth/issues/39) | production authenticated webhooks, idempotency, dead-letter/reconciliation, provider health and privacy. | INT-AC03-P, INT-AC03-N | Not verified |
| UX-AC01 | [#40](https://github.com/operationReact/MechTruth/issues/40) | All existing and proposed screens linked to requirements | UX-AC01-P, UX-AC01-N | Not verified |
| UX-AC02 | [#40](https://github.com/operationReact/MechTruth/issues/40) | customer-first welcome, four login forms, optional OTP preview, arbitrary/blank mock login and actor switch | UX-AC02-P, UX-AC02-N | Not verified |
| UX-AC03 | [#40](https://github.com/operationReact/MechTruth/issues/40) | role-specific destinations | UX-AC03-P, UX-AC03-N | Not verified |
| UX-AC04 | [#40](https://github.com/operationReact/MechTruth/issues/40) | approved brand assets including launcher, compact mobile and responsive web, light/dark/system, accessible touch/focus/contrast, reduced motion | UX-AC04-P, UX-AC04-N | Not verified |
| UX-AC05 | [#40](https://github.com/operationReact/MechTruth/issues/40) | no dead ends or false claims | UX-AC05-P, UX-AC05-N | Not verified |
| UX-AC06 | [#40](https://github.com/operationReact/MechTruth/issues/40) | screen-by-screen screenshots and action inventory | UX-AC06-P, UX-AC06-N | Not verified |
| UX-AC07 | [#40](https://github.com/operationReact/MechTruth/issues/40) | all mock interactions use synthetic data. | UX-AC07-P, UX-AC07-N | Not verified |
| QA-AC01 | [#41](https://github.com/operationReact/MechTruth/issues/41) | Trace 11 FR/13 BR and all TRD clauses | QA-AC01-P, QA-AC01-N | Not verified |
| QA-AC02 | [#41](https://github.com/operationReact/MechTruth/issues/41) | run all three tracks across actors including corporate | QA-AC02-P, QA-AC02-N | Not verified |
| QA-AC03 | [#41](https://github.com/operationReact/MechTruth/issues/41) | test report review, approval, rejection, duplicate, privacy and failure cases | QA-AC03-P, QA-AC03-N | Not verified |
| QA-AC04 | [#41](https://github.com/operationReact/MechTruth/issues/41) | exact evidence per criterion and screen | QA-AC04-P, QA-AC04-N | Not verified |
| QA-AC05 | [#41](https://github.com/operationReact/MechTruth/issues/41) | measure 120s onboarding, report 90m, audit standard 2h/pro45m, API p95<250ms, dispatch<800ms, peak availability 99.95% | QA-AC05-P, QA-AC05-N | Not verified |
| QA-AC06 | [#41](https://github.com/operationReact/MechTruth/issues/41) | track NPS≥75, verified savings, conversion/renewal and workload as business targets not guarantees | QA-AC06-P, QA-AC06-N | Not verified |
| QA-AC07 | [#41](https://github.com/operationReact/MechTruth/issues/41) | document client decisions/waivers | QA-AC07-P, QA-AC07-N | Not verified |
| QA-AC08 | [#41](https://github.com/operationReact/MechTruth/issues/41) | signed release with approved visual and security gates. | QA-AC08-P, QA-AC08-N | Not verified |

## Decisions and blockers

| Decision | Topic | Ticket |
|---|---|---|
| DEC-01 | Permanent VIN report history vs seven-year raw telemetry retention; approve retention/privacy model | [#38](https://github.com/operationReact/MechTruth/issues/38) |
| DEC-02 | Utilization target vs reserved escalation capacity; clarify measurement | [#32](https://github.com/operationReact/MechTruth/issues/32) |
| DEC-03 | Shield marketing vs included proxy allowance; approve pricing/benefit and tax matrix | [#34](https://github.com/operationReact/MechTruth/issues/34) |
| DEC-04 | Workshop interaction only through advocate vs limited external portal | [#36](https://github.com/operationReact/MechTruth/issues/36) |
| DEC-05 | PPI health score method, weights, unknown coverage and validation | [#31](https://github.com/operationReact/MechTruth/issues/31) |
| DEC-06 | Confirm proposed staff role hierarchy and separation of duties | [#38](https://github.com/operationReact/MechTruth/issues/38) |
| DEC-07 | Approve client-prescribed stack or formally record deviation; retain/review legacy Spring Boot and repair/handover scope | [#37](https://github.com/operationReact/MechTruth/issues/37) |
| DEC-08 | Confirm diagnostic equipment/vendor access and authorised active test boundaries | [#26](https://github.com/operationReact/MechTruth/issues/26) |
| DEC-09 | Review all proposed views; classify distinct routes versus in-screen states after workflow design, without dropping coverage | [#40](https://github.com/operationReact/MechTruth/issues/40) |

## Evidence and closure rules

- [web regression](https://github.com/operationReact/MechTruth/actions/runs/47792326126): **PASS** — Existing suite only; not every acceptance criterion.
- [database migrations](https://github.com/operationReact/MechTruth/actions/runs/47792326268): **PASS** — Existing schema tests.
- [catalogue API](https://github.com/operationReact/MechTruth/actions/runs/47792326092): **PASS** — Existing API suite.
- [installed Android](https://github.com/operationReact/MechTruth/actions/runs/47792311754): **FAIL** — Test harness failure; not full navigation acceptance.

A mock acceptance record needs exact commit, test ID, run link, screenshots or logs and actual result; production acceptance additionally needs API/device/provider/security/SLA evidence. Failed checks remain open. Client sign-off or written waiver is mandatory for unresolved decisions. Never claim a screen or feature is production-ready based on mock fixtures. Do not close master #24 until every in-scope criterion and view is verified or explicitly waived with reason and approver. Keep original client docs and real vehicle/PII data out of this public repository.

### FR-1 intake increment (ticket #25)

- X01: mock subview in C06/C07/C08; track-specific urgency and mode, with express availability explicitly unverified.
- X04: mock subview in C08; seller name, location and permission separate from customer payment consent.
- Implementation status only. Evidence and acceptance remain unverified until CI and visual checks; no production integration.

- X02: mock profiling subview in C04/C06/C07/C08. Lookup fixtures, timeout/not-found, persistent manual inputs, unverified profile creation and provisional kit routing. Runtime vehicle IDs use an exported route shell. No live registration lookup or verified catalogue/fitment.

- X03: local quote document selection, PDF/PNG/JPEG signature and size checks, retry, preview, persisted metadata and bytes in IndexedDB, and booking-linked document display in C07/C11/C16/A14/D04. PDF preview opens the device viewer; no external upload, OCR, server-side validation or provider acceptance. Demo size cap: 5 MB.

- X05: local WhatsApp-style three-track/urgency preview in W04, reachable from W01 and C01; same-device draft continuation, explicit replacement guard, and handoff to C06/C07/C08. Channel carried into the booking. No WhatsApp messages, provider webhook or cross-device handoff. All verification remains pending CI and evidence review.

### FR-2 diagnostic increment (ticket #26)

- X06: six architecture-specific mock matrices organized by the PRD's six subsystems, stable architecture/item identifiers, distinct observation/limitation states, explanation gates and archive-on-architecture-change. A22 requires matrix completion for fault and PPI cases. Old positional checklist results are not reused. Review-pending/approved reports lock architecture and matrix editing. No OEM capability, measurements, active commands or actual safety clearance. Acceptance remains unverified.

- X07: mock ECU module discovery in A09, gated by A08 sample adapter state and inspection architecture. Explicit readable/unavailable/not-tested statuses, synthetic DTC and freeze-frame records with units, source and timestamp, duplicate-save prevention, historical records and architecture-change archive. No actual module support, OEM permission, telemetry or diagnostic evidence. X08/X09 remain outstanding.

- X08: A09 synthetic parameter trends with illustrative actual/target series, missing-value gaps, accessible tables, case-scoped snapshot history and architecture-change archival. Module/connection/review gates apply. Active-test requirements preview only; command execution permanently disabled. No real data, OEM targets, safety authorization or diagnostic evidence. CI pending.

- X09: sample gateway state machine in A08 with pending/granted/denied/expired states, 15-minute fictional expiry, restricted SRS fixture read only, BMS remains unavailable, operations credential expiry blocks new reads and snapshots, architecture correction archives gateway state. No actual license, token, gateway bypass or hardware command. CI pending.
