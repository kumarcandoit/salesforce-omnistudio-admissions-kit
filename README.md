# Salesforce OmniStudio Admissions Forms Kit

A reusable toolkit for building Salesforce Education Cloud admissions forms
that work in a **guest user (unauthenticated) context**.

Built with OmniStudio, Screen Flows, LWC, Apex and Platform Events.

---

## The problem

Guest users on an Experience Cloud site cannot directly create records on
restricted objects such as `IndividualApplication`. Form submissions fail
or silently drop data.

## The approach

A Platform Event bridge:

1. The guest user submits a form (OmniScript or Screen Flow).
2. `GuestPlatformEventPublisher` publishes a `Form_Submission__e` event.
3. `FormSubmissionTrigger` runs in system context and saves the payload to
   `Reference_Submission__c`, ready for further processing.
4. `BlobToPdfUtility` generates a PDF in memory, with no Visualforce session needed.

Full diagram and design decisions: [docs/architecture.md](docs/architecture.md)

## What's included

| Component | Type | Purpose |
|---|---|---|
| `referenceFlowWrapper` | LWC | Launches any Screen Flow by API name; one component for every form type |
| `GuestPlatformEventPublisher` | Apex | Publishes the Platform Event from guest context |
| `FormSubmissionTrigger` | Apex trigger | Event subscriber; creates `Reference_Submission__c` records |
| `BlobToPdfUtility` | Apex | In-memory PDF generation with `Blob.toPdf()` |
| `Form_Submission__e` | Platform Event | Message bus between guest and system context |
| `Reference_Submission__c` | Custom object | Persistent payload store; avoids URL length limits |
| Test classes | Apex | Coverage for the publisher/trigger and the PDF utility |

## Technologies

Salesforce Education Cloud · OmniStudio · Lightning Web Components · Apex ·
Platform Events · Experience Cloud (guest user context)

## Setup

Requires the [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli).

```bash
# 1. Authorise your org (sandbox or scratch org)
sf org login web --alias my-org

# 2. Deploy everything
sf project deploy start --source-dir force-app --target-org my-org
```

Then:

1. Create a Screen Flow for your form.
2. Add `referenceFlowWrapper` to your Experience Cloud page and set its
   **Flow API Name** property.
3. Call `GuestPlatformEventPublisher.publishFormSubmission` from your
   OmniScript Integration Procedure or flow (via an invocable wrapper).
4. Grant the guest user profile access to the Apex classes it calls.

## Notes

- Guest user security is sensitive. Read the security notes in
  [docs/architecture.md](docs/architecture.md) before using this in production.
- `Blob.toPdf()` supports basic HTML and CSS only.

## Author

**Nitin Singh**, Salesforce Developer (8+ years)
Certifications: Platform Developer I & II, OmniStudio Developer, Experience Cloud Consultant
