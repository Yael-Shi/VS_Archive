# VS-Archive – V1 Overview

> Historical documentation of the initial version of VS-Archive.
> This document does not describe the current production system.

## Project status

**Version:** V1 (closed)

V1 provides a minimal, end-to-end vertical slice:

- Browser upload (Desktop + Mobile)
- Inline document viewing (PDF / Image)
- Document list with basic filtering
- Admin backlog for metadata completion
- Server-rendered UI behind authentication

Advanced processing (OCR / translation / entity extraction) was planned for V2+.

## V1 Scope

- Minimal UI (server-rendered) behind login
- Upload via browser using: create → presigned PUT → complete
- Required fields on upload: title, doc_type
- Inline viewing via presigned GET URLs
- Admin backlog for documents needing metadata completion
- Admins can always edit metadata (even after completion)
- Correction requests managed via Django admin

## V1 Key URLs

- Upload UI: /api/ui/upload/
- Documents list: /api/ui/documents/
- Document detail: /api/ui/documents//
- Admin backlog: /api/ui/admin/backlog/
- Django admin: /admin/

## V1 Limitations

- OCR / HTR / translation were not implemented in V1.
- Mobile camera capture was best-effort (device/browser dependent).

## Documentation

- [V1 manual checklist](V1_CHECKLIST.md)
