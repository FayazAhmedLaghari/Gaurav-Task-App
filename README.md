# Document Scanner (Flutter Technical Assignment)

**Repository:** [github.com/YOUR_USERNAME/gaurav_task_app](https://github.com/YOUR_USERNAME/gaurav_task_app) *(replace with your GitHub URL after push)*

Mobile app that scans credit/debit cards and bank passbooks using on-device OCR (Google ML Kit) and **custom, hand-written parsing logic** (no parsing libraries).
## Features

- **Card Scanner** — camera or gallery image → extracts card number (masked in UI), expiry date, card holder name; Luhn validation
- **Passbook Scanner** — camera or gallery → extracts account holder name, account number (masked), IFSC code
- Image preview, structured results, and clear error states for failed/empty scans
---
## Steps to Run the Project
### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) **3.3+** (`flutter --version`)
- **Android** device or emulator (API 21+) — primary target for this submission
- USB debugging enabled (physical device) or a running Android emulator

### Run locally

```bash
cd gaurav_task_app
flutter pub get
flutter run
```

Select an Android device when prompted. Grant **camera** permission when using “Take Photo”.

### Run unit tests

```bash
flutter test
```

### Build release APK (optional)

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

---

## Libraries Used

| Package | Version (pubspec) | Purpose |
|---------|-------------------|---------|
| `google_mlkit_text_recognition` | ^0.13.1 | On-device OCR — extracts raw text from images only |
| `image_picker` | ^1.0.8 | Camera capture and gallery image selection |
| `cupertino_icons` | ^1.0.6 | Standard Flutter icon set |
| `flutter_test` | SDK (dev) | Unit tests for parsers and Luhn logic |
| `flutter_lints` | ^3.0.0 (dev) | Static analysis / lint rules |

**Intentionally not used:** backend APIs, cloud OCR, regex/parsing packages beyond Dart core, or third-party card/bank parsers. All field extraction is implemented manually in `lib/parsers/`.

---

## Assumptions Made

- Documents use **Latin script**; ML Kit `TextRecognitionScript.latin` is sufficient.
- **Payment cards** follow common layouts: grouped card number, expiry near `VALID THRU` / `EXP`, holder name as multi-word uppercase text.
- **Indian passbooks** use IFSC (`AAAA0BBBBBB`), labels such as “Account No” / “Name of Account Holder”, and 9–18 digit account numbers.
- **10-digit numbers** starting with 6–9 are treated as likely mobile numbers unless near an account label.
- **OCR noise** is corrected heuristically (e.g. `O`→`0`, `I`→`1`) in digit-heavy fields, not via ML retraining.
- Parsing is **fully on-device**; no network calls or persistent storage of scans.
- User provides a **single still image** per scan (not continuous video).

---

## What Was Skipped (and Why)

| Item | Reason |
|------|--------|
| **iOS-specific tuning & testing** | Assignment lists iOS as optional; Android permissions and manifest are configured; limited time for App Store–style polish. |
| **Live camera preview with ROI overlay** | `image_picker` still capture meets “open camera and scan”; continuous overlay scanning is a larger UX/engineering effort. |
| **Backend / cloud OCR** | Explicitly disallowed by assignment requirements. |
| **Advanced image preprocessing** (deskew, contrast, crop) | Would improve low-light/blur accuracy but exceeds a 3–4 hour scope; noted as production follow-up. |
| **Widget / integration tests** | Focused test budget on **parsing correctness** (40% parsing + 15% tests in rubric); UI flows verified manually on device. |
| **Duplicate-scan history / deduplication** | Edge case; user can rescan via refresh on scanner screens. |
| **Bank-specific passbook templates** | Generic heuristics cover common SBI/HDFC-style layouts; per-bank templates need more samples and time. |

---

## Evaluation Criteria (How This Submission Maps)

| Area | Weight | Implementation |
|------|--------|----------------|
| **Parsing logic** | 40% | `lib/parsers/` — manual `parseCard`, `parsePassbook`, `isValidCard` (Luhn), label scoring, OCR digit fixes, IFSC regex |
| **Code quality** | 25% | Layered structure: `models/`, `parsers/`, `services/`, `screens/`, `widgets/`, `theme/`; shared UI components; linted with `flutter_lints` |
| **OCR + camera integration** | 20% | `OcrService` (ML Kit) + `image_picker` on card and passbook screens; runtime camera permission on Android |
| **Tests** | 15% | `test/luhn_test.dart`, `test/card_parser_test.dart`, `test/passbook_parser_test.dart` — run with `flutter test` |

---

## Project Structure

```
lib/
  main.dart
  models/          # CardDetails, BankDetails
  parsers/         # parseCard, parsePassbook, isValidCard (Luhn), TextNormalizer
  services/        # OcrService (ML Kit wrapper)
  screens/         # Home, Card Scanner, Passbook Scanner
  widgets/         # Shared scanner UI (preview, results, actions)
  theme/           # App colors and typography
test/
  luhn_test.dart
  card_parser_test.dart
  passbook_parser_test.dart
```

## Core Algorithms (Manual)

- `CardDetails parseCard(String rawText)` — card number candidates, expiry formats (`12/25`, `12-25`, `1225`, labeled `VALID THRU`), holder name heuristics, OCR digit fixes
- `BankDetails parsePassbook(String rawText)` — IFSC pattern `[A-Z]{4}0[A-Z0-9]{6}`, account number scoring near labels, name near `Name` fields
- `bool isValidCard(String cardNumber)` — Luhn checksum (manual implementation)

## Edge Cases Handled

- OCR character confusion (O/0, I/1) in digit and IFSC fields
- Multiple numeric strings (Luhn + label scoring)
- Missing fields (partial results with `—` in UI)
- Invalid card numbers (Luhn failure warning)
- Empty or unreadable scans (error banners)

## Production Follow-Ups

- Image deskewing, contrast enhancement, and region-of-interest cropping before OCR
- Bank-specific templates and labeled-field detection
- Framing guide overlay and retry prompts for low-quality captures
