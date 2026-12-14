@IsTest
private class GuestPlatformEventPublisherTest {

    @IsTest
    static void publishesEventAndSubscriberCreatesRecord() {
        Map<String, Object> formData = new Map<String, Object>{
            'formType' => 'Reference Form',
            'name'     => 'Test Applicant'
        };

        Test.startTest();
        String result = GuestPlatformEventPublisher.publishFormSubmission(formData);
        Test.stopTest(); // delivers the event to the trigger

        System.assertEquals('SUCCESS', result);

        List<Reference_Submission__c> saved = [
            SELECT Form_Type__c, Status__c, Payload__c
            FROM Reference_Submission__c
        ];
        System.assertEquals(1, saved.size());
        System.assertEquals('Reference Form', saved[0].Form_Type__c);
        System.assertEquals('Pending', saved[0].Status__c);
    }
}
