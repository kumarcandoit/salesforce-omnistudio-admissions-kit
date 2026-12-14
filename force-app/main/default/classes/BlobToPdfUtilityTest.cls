@IsTest
private class BlobToPdfUtilityTest {

    @IsTest
    static void createsPdfFileOnRecord() {
        Reference_Submission__c rec = new Reference_Submission__c(Form_Type__c = 'Reference Form');
        insert rec;

        Test.startTest();
        String cvId = BlobToPdfUtility.generateAndAttachPdf(
            '<html><body><h1>Test</h1></body></html>', rec.Id, 'Test PDF'
        );
        Test.stopTest();

        System.assertNotEquals(null, cvId);
        System.assertEquals(1, [SELECT COUNT() FROM ContentVersion WHERE Id = :cvId]);
    }
}
