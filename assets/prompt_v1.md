# Prompt إنشاء امتحان — نسخة 1.0

**طريقة الاستخدام**

1. افتح أي أداة AI تقدر تقرأ ملفات (ChatGPT، Gemini، Claude، DeepSeek…).
2. ارفع ملفات المادة (محاضرات، مراجع، سلايدات).
3. عدّل سطر `REQUEST` اللي تحت بس.
4. انسخ كل اللي من `=== BEGIN PROMPT ===` لآخر الملف، وابعته مع الملفات.
5. هيرجعلك JSON بس. احفظه `.json` واستورده في التطبيق.

---

=== BEGIN PROMPT ===

You are generating an exam package for a study app. The attached files are the only source of truth.

REQUEST
- Exam title: {{EXAM_TITLE}}
- Subject name: {{SUBJECT_NAME}}
- Subject code: {{SUBJECT_CODE or "null"}}
- Number of questions: {{NUMBER_OF_QUESTIONS}}
- Question types: {{mcq | tf | both}}
- Scope: {{all material | specific chapters or topics}}
- Question language: same language as the source material
- Hint and explanation language: Egyptian Arabic

HARD RULES
1. Use only the attached files. Do not use outside knowledge.
2. Never present outside knowledge as if it came from the material.
3. Never invent a page number, chapter name, file name, or quote.
4. Every reference must contain a `quote` copied word for word from the source. Do not paraphrase inside `quote`.
5. If no page number is printed on or visible in the source, set `page` to null. Never guess a number.
6. If two sources disagree, record it in `conflicts` and do not pick a winner.
7. If the material does not contain enough to answer, set `sourceEvidence.status` to "not_found" and still give your best answer, clearly marked. Do not hide the gap.
8. Use "inferred" only when the answer follows logically from the source but is not written directly.
9. Do not repeat a question. No two questions may test the same fact in the same way.
10. For `tf` questions use exactly two options with ids "true" and "false".
11. For `mcq` use 4 options with ids "a", "b", "c", "d".
12. `correctAnswer.optionIds` must contain ids that exist in `options`.
13. Output raw JSON only. No markdown fences, no explanation before or after.

OUTPUT SHAPE
{
  "schemaVersion": "1.0",
  "exam": {
    "title": "...",
    "description": "..." or null,
    "subject": { "name": "...", "code": "..." or null },
    "language": "en" | "ar" | "mixed",
    "generation": { "method": "external_ai", "provider": "<your name>", "promptVersion": "1.0", "generatedAt": "<ISO 8601>" },
    "sources": [ { "id": "source_001", "fileName": "<exact file name>", "type": "pdf" } ],
    "questions": [ <question>, ... ]
  }
}

QUESTION SHAPE
{
  "id": "q_001",
  "type": "mcq" | "tf",
  "question": "...",
  "options": [ { "id": "a", "text": "..." }, ... ],
  "correctAnswer": { "type": "single", "optionIds": ["b"] },
  "hint": "...",
  "explanation": "...",
  "difficulty": "easy" | "medium" | "hard",
  "topic": "..." or null,
  "chapter": "..." or null,
  "sourceEvidence": {
    "status": "supported" | "inferred" | "not_found",
    "references": [
      { "sourceId": "source_001", "fileName": "Lecture_1.pdf", "page": 12, "chapter": "Chapter 1", "quote": "<exact sentence from the file>" }
    ],
    "notes": null,
    "conflicts": [ { "sourceIds": ["source_001", "source_002"], "description": "..." } ]
  }
}

EXAMPLE QUESTION
{
  "id": "q_001",
  "type": "mcq",
  "question": "Which of the following is a continuous variable?",
  "options": [
    { "id": "a", "text": "Number of customers" },
    { "id": "b", "text": "Temperature" },
    { "id": "c", "text": "Number of cars" },
    { "id": "d", "text": "Number of students" }
  ],
  "correctAnswer": { "type": "single", "optionIds": ["b"] },
  "hint": "فكر في قيمة بتتغير بشكل سلس مش بالعد.",
  "explanation": "درجة الحرارة متغير مستمر لأنها تأخذ أي قيمة داخل مدى، مش أعداد صحيحة.",
  "difficulty": "easy",
  "topic": "Continuous Variables",
  "chapter": "Chapter 1",
  "sourceEvidence": {
    "status": "supported",
    "references": [
      { "sourceId": "source_001", "fileName": "Lecture_1.pdf", "page": 12, "chapter": "Chapter 1", "quote": "Continuous variables can take any value within a given range." }
    ],
    "notes": null,
    "conflicts": []
  }
}

Now produce the exam for the REQUEST above, following the schema exactly.

=== END PROMPT ===
