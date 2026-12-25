<h1 align="center">Isnad</h1>

<p align="center"><b>Practice exams built from your own course material, with a quote from the source behind every answer.</b></p>

<p align="center">
  <a href="https://github.com/AbdulrahmanARE/Isnad/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/AbdulrahmanARE/Isnad/actions/workflows/ci.yml/badge.svg"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.47%2B-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.14%2B-0175C2?logo=dart&logoColor=white">
  <img alt="Storage" src="https://img.shields.io/badge/Storage-SQLite%20on%20device-003B57?logo=sqlite&logoColor=white">
  <img alt="Platform" src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white">
  <img alt="Languages" src="https://img.shields.io/badge/UI-Arabic%20%2B%20English-blue">
</p>

Isnad is an Android app for revising a course by solving it. You gather the material for a subject (the professor's slides, notes and question files), hand it to any AI tool with the prompt the app gives you, and import the JSON file it hands back. Isnad turns that file into an exam you solve one question at a time, with a hint, an explanation, and the line from the material the answer came from.

Nothing leaves the phone: no account, no server, no cost per question. The name is the point: an answer is worth what you can attribute it to.

## Highlights

- **The file is checked before it is saved.** Every problem is named with its path in the JSON, so a broken file never becomes a half-saved exam.
- **A source behind the answer.** A question can carry the quote, the file and the page it came from, and whether the answer is supported by the material, inferred from it, or not found in it.
- **Attempts survive closing the app.** A run is written on the first answer and updated as you go, so you can leave a 150-question exam and pick it up where you stopped.
- **One subject list.** Every exam is filed under a subject you keep in settings, so one subject never shows up twice under two names.
- **Arabic and English, light and dark.** The UI is fully translated in both directions, Arabic first by default.

<!--
Screenshots: put the images in docs/screenshots/ and uncomment this table.

| My exams | Exam settings | Solving | Result |
|---|---|---|---|
| <img src="docs/screenshots/exams.png" width="200"> | <img src="docs/screenshots/settings.png" width="200"> | <img src="docs/screenshots/run.png" width="200"> | <img src="docs/screenshots/result.png" width="200"> |

| Stats | Add exam | Exam detail | Dark mode |
|---|---|---|---|
| <img src="docs/screenshots/stats.png" width="200"> | <img src="docs/screenshots/import.png" width="200"> | <img src="docs/screenshots/detail.png" width="200"> | <img src="docs/screenshots/dark.png" width="200"> |
-->

## How an exam gets into the app

1. **Copy the prompt.** The Add exam tab opens on it, and the prompt has its own screen so the text you copy is only the prompt.
2. **Send it to an AI tool** with the course files attached. The prompt fixes the output: only the attached files count, every reference carries a quote copied word for word, a page number is never guessed, and a question the material cannot answer is marked as such instead of being hidden.
3. **Bring the JSON back.** Paste it, or pick the file from the phone.
4. **Save it.** The screen shows the question count, every error, every warning, the exam name (which you can change) and the subject. A file with any error cannot be saved.

## Features

### Adding an exam

The import screen takes a `.json` file through the file picker or text pasted into the box. The file is parsed as you paste it, and the result is one of two things: a list of problems, or a summary you can save. The exam name starts as the name inside the file and stays editable. The subject comes from your own subject list, never from the file, so the same course keeps one name; if the file names a subject you already have, it is picked for you. Saving waits for a subject, so with an empty list the screen sends you to settings to add the first one.

The check is strict about structure and generous about content.

These stop the import, and the file is not saved:

- The text is not valid JSON.
- `schemaVersion` is not `"1.0"`.
- There is no exam, no title, no subject, or no questions.
- A question is not an object.
- A field is missing, of the wrong type, or empty.
- Two questions share an id, or two options in one question share an id.
- A question has fewer than two options.
- A true/false question does not have exactly the options `true` and `false`.
- No correct answer is marked, or the marked answer is not one of the options.

These are shown as warnings, and the file still saves:

- A question has no explanation.
- An answer is marked as not found in the source.
- A reference points at a source id that is not in the exam's source list.

An exam is written in one transaction, so a failed import leaves nothing behind.

### Reading an exam

The exam detail screen shows every question with its answer, its explanation, and its source. Where a source exists, the question shows whether the answer is supported by the material, inferred from it, or not found in it, followed by each quote with its file and page.

### Solving an exam

Exam settings come first: question type (all, multiple choice only, true/false only), question order, option order, and how many questions (all, or 20, 50, 100, 150 when the exam is long enough). Then the run:

- One question at a time, with the progress, how many are answered, and a clock that measures the attempt.
- An answer is final. Once you pick, the question locks, and the explanation appears under it.
- A hint opens on a tap, for questions that have one.
- A grid shows the whole attempt and jumps to any question.
- Leaving mid-run is safe. The attempt is saved, and the exam list offers to continue it.

### Result and history

The result screen gives the score, the split between correct, wrong and unanswered, how you did on multiple choice against true/false, and how long the attempt ran. From there you can jump straight to the first wrong answer, or run the same exam again with the same settings.

Every finished attempt is kept. The attempt history for an exam lists them newest first, and any of them opens its own result screen.

### Progress

The stats tab adds up every finished attempt: how many attempts, how many questions solved, the average score, the best score, and the same numbers per subject. Both the exam list and the stats page refresh with a pull.

### Subjects

Settings holds the subject list. An exam picks from it, a subject cannot be deleted while exams are still filed under it, and renaming a subject renames it on those exams in the same transaction.

### Appearance and language

Theme (match the phone, light, dark) and language (Arabic, English) are the only two settings that are not data. Both are remembered across launches, and switching the theme repaints at once instead of fading.

## The exam file

An exam file is JSON with a fixed shape. This is the top of it:

| Field | What it holds |
|---|---|
| `schemaVersion` | `"1.0"`. The only version the app reads. |
| `exam.title` | Required. The exam name. |
| `exam.description` | Optional. |
| `exam.subject.name` | Required. `exam.subject.code` is optional. |
| `exam.language` | `en`, `ar` or `mixed`. Anything else is read as `mixed`. |
| `exam.sources` | `{ "id", "fileName", "type" }` per source file. |
| `exam.questions` | At least one question. |

A question has `id`, `type` (`mcq` or `tf`), `question`, `options` (`{ "id", "text" }`), `correctAnswer.optionIds`, and optionally `hint`, `explanation`, `difficulty`, `topic`, `chapter` and `sourceEvidence`. A source reference is `sourceId`, `quote`, and optionally `fileName`, `page` and `chapter`.

Two questions, cut down to the fields that matter:

```json
{
  "schemaVersion": "1.0",
  "exam": {
    "title": "Modeling and Simulation, first chapters",
    "subject": { "name": "Modeling and Simulation", "code": "CS316" },
    "language": "mixed",
    "sources": [
      { "id": "source_001", "fileName": "Lecture_1.pdf", "type": "pdf" }
    ],
    "questions": [
      {
        "id": "q_001",
        "type": "mcq",
        "question": "Which of the following is a continuous system?",
        "options": [
          { "id": "a", "text": "Number of customers in a bank" },
          { "id": "b", "text": "Number of cars in a parking lot" },
          { "id": "c", "text": "Temperature of a room" },
          { "id": "d", "text": "Number of computers in a laboratory" }
        ],
        "correctAnswer": { "type": "single", "optionIds": ["c"] },
        "hint": "النظام المستمر بيتغير بشكل سلس مع الزمن، مش على شكل أعداد منفصلة.",
        "explanation": "درجة حرارة الغرفة نظام مستمر لأن قياسها يتغير بشكل غير متقطع، وباقي الاختيارات أعداد منفصلة.",
        "sourceEvidence": {
          "status": "supported",
          "references": [
            {
              "sourceId": "source_001",
              "fileName": "Lecture_1.pdf",
              "page": 12,
              "chapter": "Chapter 1",
              "quote": "A continuous system is one whose state variables change smoothly over time."
            }
          ],
          "notes": null
        }
      },
      {
        "id": "q_002",
        "type": "tf",
        "question": "A dynamic model describes how a system changes over time",
        "options": [
          { "id": "true", "text": "True" },
          { "id": "false", "text": "False" }
        ],
        "correctAnswer": { "type": "single", "optionIds": ["true"] },
        "hint": "افتكر تعريف النموذج الديناميكي وعلاقته بالزمن.",
        "explanation": "عبارة صحيحة. النموذج الديناميكي بيوصف تغيرات النظام عبر الزمن."
      }
    ]
  }
}
```

The source block in the first question is there to show the shape; the sample bank in this repository records no sources. Fields the parser does not read, such as `generation`, are ignored, so a file may carry more than the app uses.

The prompt itself is in `assets/prompt_v1.md`, with `{{EXAM_TITLE}}`, `{{SUBJECT_NAME}}`, `{{NUMBER_OF_QUESTIONS}}` and the rest left for the person to fill in. `test/fixtures/cs316_bank.json` is a full 245-question file (148 multiple choice, 97 true/false) that the tests import.

## Tech stack

- Flutter and Dart `^3.14.0`; the lockfile asks for Flutter `3.47.0` or newer. Android only.
- Widgets and Material localization from `material_ui`; `cupertino_ui` and `cupertino_icons` are declared beside it.
- State: `flutter_bloc` (Cubits) with `equatable` for the states and models. Dependency injection: `get_it`, set up in one place before the app starts.
- Storage: `sqflite` for exams, questions and attempts; `shared_preferences` for the theme and the language. No backend, no network calls.
- Files: `file_picker` for the JSON file, `path` for the database location.
- Localization: `flutter_localizations` with gen-l10n, `app_en.arb` as the template and `app_ar.arb` beside it. 159 strings per language.

## Architecture

The app is split by feature, and each feature is a vertical slice: `Screen -> Cubit -> Repository -> SQLite`.

```
lib/features/<name>/
  domain/         models and the exam parser, with no Flutter in them
  data/           repositories, the only code that touches the database
  presentation/   screens, cubits and their states
```

- Screens read and write through Cubits, and never reach for the database themselves.
- `get_it` registers every repository and cubit as its layer lands, so nothing asks for a concrete implementation directly.
- The parser is pure Dart. It returns an exam plus a list of issues, and each issue is a code rather than a sentence, so the import screen can say it in the user's language.
- A repository that writes more than one row does it in one transaction: saving an exam, renaming a subject, closing an attempt.

```
lib/
  main.dart                startup: dependency injection, then the app
  app.dart                 MaterialApp, theme, language, localization delegates
  core/
    database/              the SQLite file, its schema and its upgrades
    di/                    every repository and cubit registered in one place
    json/                  readers that name the exact field that is wrong
    settings/              theme and language, kept in shared_preferences
    theme/                 the palette and the light and dark themes
    widgets/               the header, the card and the row used everywhere
  features/
    exams/                 models, parser, repositories, list, detail, import, run, result, history
    subjects/              the user's own subject list
    stats/                 the dashboard numbers
    home/                  the shell with the four tabs
    settings/              appearance, subjects, language
  l10n/                    app_en.arb, app_ar.arb and the generated output
test/                      mirrors lib/, plus fixtures/cs316_bank.json
assets/prompt_v1.md        the prompt the app copies for the user
.github/workflows/ci.yml   analyze and test on every pull request
android/                   the Android host project
```

At this commit: 53 Dart files and 7,015 lines under `lib` (generated localization excluded), 18 test files and 2,570 lines under `test`, 159 strings per language.

## Where the data lives

One SQLite file, `isnad.db`, in the app's database directory. Schema version 4, with an upgrade step for each version, and foreign keys on with cascade delete:

| Table | What it holds |
|---|---|
| `exams` | Title, description, subject name and code, language, import time |
| `sources` | The source files of one exam |
| `questions` | One row per question, in the order of the file, with its answer, hint, explanation and evidence status |
| `question_options` | The options of a question, in order |
| `question_sources` | The quote, file, page and chapter behind a question |
| `exam_runs` | One attempt: its settings, question order, answers, position, elapsed seconds, score |
| `subjects` | The subject list the user keeps |

A run keeps the seconds it actually ran, so an attempt picked up tomorrow does not count the night the app sat closed.

## Run it locally

You need Flutter 3.47.0 or newer with Dart 3.14 or newer, and an Android device or emulator.

```bash
flutter pub get
flutter run
```

The localization files are generated by `flutter gen-l10n`, which `flutter pub get` and `flutter run` run for you because `pubspec.yaml` sets `generate: true`. The generated output is committed and never hand-edited.

The database is created on first launch, empty. To start over, clear the app's data or uninstall it.

## Tests and CI

```bash
flutter analyze
flutter test
```

There are 76 tests in 18 files, one file for each class that carries logic, laid out like `lib/`. The database tests run on `sqflite_common_ffi`, so they need no device, and the screens are tested with the real cubits over a temporary database.

`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`, on the stable Flutter channel:

- `analyze`: `flutter pub get`, then `flutter analyze`.
- `test`: `flutter pub get`, then `flutter test`.

## Where it stands

- Nothing is published. `flutter build apk --release` works, but the release build type is signed with the debug key (see the TODO in `android/app/build.gradle.kts`), and the application id is still `com.example.isnad`.
- Android only. The web target was removed.
- The app does not call an AI. It ships the prompt and reads the JSON you bring back, so the quality of an exam comes from the material and the prompt.
- There is no account and no sync. Everything sits in the SQLite file on the phone, so uninstalling the app takes the exams and the attempts with it, and an exam or a result cannot be exported.
- An attempt has no time limit. The clock measures the attempt; it does not end it.

## Author

Isnad is built by Abdulrahman Ramadan Eid ([AbdulrahmanARE](https://github.com/AbdulrahmanARE)), together with Instinct.

Work lands on `main` through pull requests, and commit messages follow the conventional format (`feat: ...`, `fix: ...`, `chore: ...`).
