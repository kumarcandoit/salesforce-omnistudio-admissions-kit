/**
 * Subscriber for Form_Submission__e.
 * Runs in the Automated Process context (not as the guest user), so it can
 * write to objects the guest profile cannot touch.
 * Extend this to create IndividualApplication or other target records.
 */
trigger FormSubmissionTrigger on Form_Submission__e (after insert) {
    List<Reference_Submission__c> records = new List<Reference_Submission__c>();

    for (Form_Submission__e evt : Trigger.new) {
        records.add(new Reference_Submission__c(
            Payload__c      = evt.Payload__c,
            Form_Type__c    = evt.Form_Type__c,
            Submitted_At__c = evt.Submitted_At__c,
            Status__c       = 'Pending'
        ));
    }

    insert records;
}
