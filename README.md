# Salesforce OmniStudio Admissions Forms Kit

A Salesforce reference implementation for event-driven admissions form intake in Experience Cloud, with reusable Screen Flow hosting, Apex Platform Event publishing, asynchronous submission persistence and a separate PDF generation utility.

**Salesforce Education Cloud · Experience Cloud · OmniStudio integration patterns · Apex · Lightning Web Components · Platform Events**

> Reference implementation for sandbox evaluation. This repository does not contain a complete admissions application or a production-hardened guest-user endpoint.

## Architecture

![Admissions form intake architecture](docs/admissions-architecture.svg)

The event publisher serializes form data and publishes `Form_Submission__e`. An after-insert subscriber converts each event into a `Reference_Submission__c` record with status `Pending`. This separates intake from downstream application processing and avoids carrying large payloads in URL parameters.

The PDF utility is independent of the event subscriber. It converts HTML to a PDF using `Blob.toPdf()` and inserts a `ContentVersion` linked to a supplied record. The repository does not automatically generate a PDF when an event is received.

## Engineering components

| Component | Responsibility |
|---|---|
| `referenceFlowWrapper` | Configurable LWC hosting a Screen Flow by API name; loading indicator and completion event. |
| `GuestPlatformEventPublisher` | Aura-enabled Apex method serializing a form map and publishing a Platform Event. |
| `Form_Submission__e` | Standard-volume Platform Event configured for Publish After Commit. |
| `FormSubmissionTrigger` | After-insert event subscriber collecting submissions and inserting them in one DML operation per trigger invocation. |
| `Reference_Submission__c` | Persistent JSON payload, form type, timestamp and processing status. |
| `BlobToPdfUtility` | Independent Aura-enabled Apex utility generating and attaching PDF files via ContentVersion. |
| Apex test classes | Publisher/subscriber and PDF creation test cases. |

## Submission lifecycle

1. Configure a Screen Flow and host it through `referenceFlowWrapper`, or integrate an OmniScript through an appropriate adapter.
2. Connect the form to `GuestPlatformEventPublisher.publishFormSubmission` through a separately implemented caller. The publisher accepts a `Map<String, Object>` containing `formType` and form data.
3. The publisher serializes the payload, sets a submission timestamp and calls `EventBus.publish`.
4. A successful publish result means the event was accepted for publishing; it does not confirm downstream record creation.
5. The asynchronous subscriber creates a `Reference_Submission__c` record with `Pending` status.
6. Implement application-specific validation, mapping, processing and status transitions separately.

## Data model

| Object | Fields / purpose |
|---|---|
| `Form_Submission__e` | `Form_Type__c`, `Payload__c`, `Submitted_At__c` |
| `Reference_Submission__c` | Auto-number name, form type, JSON payload, submitted timestamp, status and error message |
| `ContentVersion` | PDF title, client path, binary file content and first publish location |

The submission status picklist includes `Pending`, `Processed` and `Failed`. The supplied subscriber sets only `Pending`; processing, failure recovery and retry behavior are extension points.

## Implementation scope

| Included in source | Requires additional implementation |
|---|---|
| Apex publisher and event subscriber | Active Screen Flow or OmniScript configuration |
| Reusable LWC flow wrapper | Form-to-publisher wiring, Flow invocable or OmniStudio adapter |
| Platform Event and submission object metadata | IndividualApplication mapping and creation |
| Standalone PDF attachment utility | Authorized PDF orchestration and secure record association |
| Two Apex test classes | Guest-context integration tests, negative tests and security validation |

The `omnistudio/` directory documents a suggested layout for sanitized exports; no OmniScript, FlexCard or Integration Procedure exports are included in this snapshot.

## Security and production readiness

This kit illustrates an event-driven pattern, not a mechanism for bypassing Salesforce authorization. Do not expose the supplied Apex methods to unauthenticated visitors as-is.

- Both service classes use `without sharing` and expose `@AuraEnabled` methods. Implement explicit authorization and CRUD/FLS enforcement where appropriate; sharing mode alone is not an authorization policy.
- Validate allowed form types, payload schema, field lengths and size before publishing. Minimize collection and retention of applicant data.
- The supplied submission object has a `ReadWrite` sharing model. Review and restrict internal and external access, including guest access, before storing personal data.
- The PDF method accepts caller-supplied HTML and record ID and performs privileged file insertion. Restrict callers, validate record association and permitted destinations, and use controlled templates rather than arbitrary HTML.
- Add abuse prevention, rate limiting, bot protection, idempotency and monitoring. Avoid exposing raw exception details to visitors.
- Define event failure handling, processing retries and retention policies. Validate event delivery and file access in the target org.

No production security certification or live guest-context validation is implied by the source or its unit tests.

## Repository structure

```text
force-app/main/default/
  classes/       Apex services and test classes
  lwc/           referenceFlowWrapper
  objects/       Platform Event and submission metadata
  triggers/      FormSubmissionTrigger
omnistudio/      Export guidance (no actual exports)
docs/            Architecture documentation and screenshots
sfdx-project.json
```

## Sandbox setup and testing

Requires Salesforce CLI and an authorized development org with the relevant Salesforce features. The project declares source API version 59.0. Use synthetic data only.

```bash
sf org login web --alias admissions-dev
sf project deploy start --source-dir force-app --target-org admissions-dev
sf apex run test --tests GuestPlatformEventPublisherTest,BlobToPdfUtilityTest --target-org admissions-dev --result-format human --wait 10
```

Configure the form, caller and permissions separately. The LWC exposes `flowApiName` for supported App Builder and Experience Builder targets. The supplied wrapper does not itself invoke the Apex publisher.

The two included tests assert submission persistence after event delivery and PDF `ContentVersion` creation. Tests have not been executed against a Salesforce org during this documentation review; deployment compatibility and coverage are not verified.

## Further documentation

- [Architecture notes](docs/architecture.md) — original design notes; downstream record creation and PDF orchestration described there are extension points, not connected execution paths in the supplied code.
- [OmniStudio export guidance](omnistudio/README.md)

## Attribution

The original README credits **Nitin Singh** as author. This attribution is retained pending confirmation of ownership and contribution history. No license is included in the supplied snapshot; confirm publication and reuse rights before redistribution.
