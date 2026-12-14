# Architecture: Guest User Form Submission with Platform Events

## Problem

Guest users (unauthenticated visitors on an Experience Cloud site) cannot
create or update many objects directly, for example `IndividualApplication`
in Education Cloud. Object permissions for the guest profile are tightly
restricted by design, so a form that writes straight to those objects fails.

## Solution

```
Guest user (Experience Cloud site)
        |
        v
OmniScript / Screen Flow
        |  (wrapped by referenceFlowWrapper LWC)
        v
GuestPlatformEventPublisher (Apex, without sharing)
        |  publishes
        v
Form_Submission__e (Platform Event)
        |
        v
FormSubmissionTrigger (runs as Automated Process)
        |  creates
        v
Reference_Submission__c  -->  target records (e.g. IndividualApplication)
        |
        v
BlobToPdfUtility  -->  PDF saved as ContentVersion on the record
```

## Object model

| Object | Type | Purpose |
|---|---|---|
| `Form_Submission__e` | Platform Event | Carries the payload from guest context to system context |
| `Reference_Submission__c` | Custom object | Persistent copy of the payload; lets you pass a record Id instead of long data |
| `ContentVersion` | Standard | Stores the generated PDF |

## Key design decisions

| Decision | Reason |
|---|---|
| Publisher class is `without sharing` | The guest user has no sharing context to publish under |
| Platform Event instead of direct DML | Moves the privileged write into a subscriber that runs outside the guest user's permissions |
| `Blob.toPdf()` instead of `getContentAsPDF()` | The Visualforce method needs a full session and fails for guest users |
| One wrapper LWC with a `flowApiName` property | One component serves every form type, no duplicated code |
| `Reference_Submission__c` | Large payloads passed through URL parameters hit character limits; storing them first avoids that |

## Security notes

- Guest user access is a real security surface. Validate and sanitise all input
  in the publisher before publishing, and limit what the guest profile can reach.
- The publisher class is `without sharing` on purpose. Keep it small, and do not
  add queries or DML that return or expose existing data.
- Add rate limiting or CAPTCHA on public forms to prevent event flooding.

## Extending

- Add a field-mapping step in `FormSubmissionTrigger` per `Form_Type__c` to
  create your target records.
- Set `Status__c` to `Processed` or `Failed` (and fill `Error_Message__c`)
  after processing, so failed submissions can be retried.
