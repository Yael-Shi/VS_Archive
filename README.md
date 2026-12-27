# VS-Archive

**A digital historical archive — from handwritten documents to searchable, connected historical knowledge.**

[Live Website](https://vs-archive.com/) | [Tech Talk](https://www.youtube.com/watch?v=O6n2N_BQhkI) | [Presentation Slides](docs/talks/techgym-2026-12/slides.pdf)

## About the Project

VS-Archive is an independent software project dedicated to preserving and making accessible the historical collection of my grandfather, Dr. Haim (Victor) Saadia.

What began as an attempt to transcribe handwritten historical documents evolved into a cloud-based application combining document processing, AI-assisted transcription, translation, search, historical research, and structured knowledge.

The project is developed and maintained by me, using AI-assisted software development workflows.

## Key Features

- **Digital archive** – Preservation and management of historical documents, photographs, and manually transcribed texts.
- **Multilingual document processing** – Support for Hebrew, English, French, and Arabic.
- **AI-assisted transcription** – Processing printed and handwritten documents using different recognition engines.
- **Translation** – Hebrew translations of foreign-language documents.
- **Source comparison** – Reading transcriptions alongside the original documents.
- **Human verification** – Reviewing and correcting machine-generated transcriptions.
- **Search and discovery** – Full-text search, browsing, filtering, and exploration of historical content.
- **Historical connections** – Linking archive items to people, events, and other historical entities.
- **Access control** – Separate public, family, and private content visibility.

## Architecture

VS-Archive is a Django-based application deployed on AWS, with separate web and background-processing services.

The architecture separates user-facing operations from long-running document-processing tasks.

```mermaid
flowchart TD
    U[Users] --> ALB[Application Load Balancer]
    ALB --> WEB[Django Web Service]
    WEB --> DB[(PostgreSQL)]
    WEB --> S3[(Amazon S3)]
    WEB --> SQS[Amazon SQS]
    SQS --> WORKER[Background Worker]
    WORKER --> GEMINI[Google Gemini]
    WORKER --> TR[Transkribus]
    WORKER --> S3
    WORKER --> DB
```

### Technology Stack

| Area | Technologies |
| --- | --- |
| Backend | Python, Django |
| Database | PostgreSQL |
| Cloud infrastructure | AWS ECS, Fargate, ALB |
| Storage | Amazon S3 |
| Asynchronous processing | Amazon SQS |
| Containerization | Docker |
| AI and OCR | Google Gemini, Transkribus |
| API | REST |
| Version control | Git, GitHub |

## Engineering Challenges

Working with historical documents introduces challenges beyond conventional document management. The system must handle uncertain AI-generated results, external service failures, asynchronous operations, and the relationship between processed data and its original source.

### 1. Trust the Result

AI-generated transcriptions can appear convincing while containing significant errors.

The system addresses this through:

- Recognition-engine selection based on document language and text characteristics.
- A custom-trained Transkribus model for Hebrew handwriting.
- Separation between machine-generated and human-verified results.
- Review and correction workflows.

### 2. Trust the Process

Document processing involves asynchronous operations and external services that can fail independently.

The system addresses challenges including:

- External API timeouts and failures.
- Duplicate message delivery.
- Recovery from interrupted processing.
- Conflicting worker updates.
- Atomic state transitions and result persistence.

### 3. Trust the Link

A transcription is only useful when its relationship to the original historical document remains reliable.

The system addresses this through:

- Preservation of original source files.
- Versioned transcription data.
- Structured page and line information.
- Explicit relationships between source documents and processed results.
- Consistency between verified text and its source.

## AI and Handwritten Text Recognition

VS-Archive integrates multiple recognition engines rather than relying on a single model for every document.

Google Gemini and Transkribus are used according to the characteristics of the input, including language and handwriting.

As part of the project, I have trained and iteratively improved a custom Transkribus model for Hebrew handwritten historical documents.

## Related Projects

The archive has also led to the development of separate experimental tools for improving transcription quality and historical entity identification.

These projects are maintained in independent repositories and are not presented as built-in production features of VS-Archive.

- **[Transcription Review Agent](https://github.com/Yael-Shi/vs-archive-transcription-review-agent)** – Multi-model transcription comparison, discrepancy identification, evidence-based review, and human adjudication.
- **[People Identification Agent](https://github.com/Yael-Shi/vs-archive-people-agent)** – Historical person identification, mention extraction, and identity resolution.

## Talks & Presentations

### Who Decided This Result Was Correct?

**Building Reliable Systems When You Can't Trust Every Result**

TechGym – December 2026

A technical talk exploring three real-world engineering challenges encountered during the development of VS-Archive:

- Trust the Result
- Trust the Process
- Trust the Link

[![Watch the talk on YouTube](https://img.youtube.com/vi/O6n2N_BQhkI/hqdefault.jpg)](https://www.youtube.com/watch?v=O6n2N_BQhkI)

[Watch the talk (Hebrew)](https://www.youtube.com/watch?v=O6n2N_BQhkI) · [Presentation slides (English)](docs/talks/techgym-2026-12/slides.pdf) · [Talk details](docs/talks/techgym-2026-12/README.md)

## Technical Documentation

- [Technical documentation](docs/)
- [V1 overview (historical)](docs/V1_OVERVIEW.md)
- [V1 manual checklist](docs/V1_CHECKLIST.md)

## Project Status

VS-Archive is a live application under active development.

Ongoing work focuses on improving document-processing reliability, transcription quality, historical entity identification, and knowledge discovery.

## Developer

**Yael Shifman**

Software Engineer and creator of VS-Archive.

[GitHub](https://github.com/Yael-Shi) · [VS-Archive](https://vs-archive.com/)
