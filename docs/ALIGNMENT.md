# How the semester demonstration relates to the December 19 design

The FYP 36 draft backlog informed the sequence of interactions. The semester app is an independent group project and does not use FYP code, infrastructure, new clinical data or AI. IDs identify related design themes, not claims of completed FYP stories.

| FYP design theme | Standalone MAD example | Deliberate limits |
|---|---|---|
| PB-E01, parent and child information | One fictional case, permission checkbox, intake note, frozen snapshot of counts, withdrawal and reset | No identity verification, patient registration, file upload or clinical screening |
| PB-E02, therapist assessment | A shared intake becomes available to one demo therapist. Each submission increases its version. A request for more detail reopens it. | No multi-clinic roster, files or medical assessment instrument |
| PB-E03, physician review | A physician checks evidence, requests revision or releases a family-facing summary. Staff assessment text stays out of the parent view. | No formal diagnosis, electronic signature or administrator functions |
| PB-E04, planning and execution | A parent sets a practice target, the therapist selects total attempts, a caretaker logs timed attempts, and a physician provides feedback. | Classroom exercise only. No prescribing or treatment changes. The caretaker is a supporting MAD role. |
| PB-E05, follow-up | Parent confirms a simulated date seven days after release. A seven-day chart and attempt history show recorded activity. | No external appointment booking, predictive analytics or clinical change score |
| PB-E06, AI support | Out of scope. The sequence works with human input alone. | No AI diagnosis, triage, automatic clinical recommendations or model dependency |

## Data boundary

Practice and daily records use a shared local workspace. Review permission covers only the case review. The review.v1 setting stores the state, original aggregate snapshot, latest assessment, revision count, request, released summary and date. The displayed parent view omits internal assessment and revision fields. Withdrawal clears the current review. The unencrypted SQLite database is for fictional records only.

## Source guide

- lib/data/review.dart defines the permitted transitions, role checks and date arithmetic.
- lib/data/store.dart provides the visible review for each role and saves the updated record.
- lib/ui/review_page.dart implements conditional controls and confirmation dialogs.
- test/review_test.dart covers invalid permission, wrong actor, revision, release, restart, reset and the year boundary.
