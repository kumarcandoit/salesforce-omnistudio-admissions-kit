/**
 * BlobToPdfUtility
 *
 * Generates a PDF in memory with Blob.toPdf() and saves it as a File
 * (ContentVersion) on a given record.
 *
 * Visualforce's PageReference.getContentAsPDF() needs a full user session
 * and fails in guest user context. Blob.toPdf() has no such dependency.
 * Note: Blob.toPdf() supports basic HTML/CSS only.
 */
public without sharing class BlobToPdfUtility {

    @AuraEnabled
    public static String generateAndAttachPdf(String htmlContent, String recordId, String fileName) {
        try {
            Blob pdfBlob = Blob.toPdf(htmlContent);

            ContentVersion cv = new ContentVersion();
            cv.Title                  = fileName;
            cv.PathOnClient           = fileName + '.pdf';
            cv.VersionData            = pdfBlob;
            cv.FirstPublishLocationId = recordId;
            insert cv;

            return cv.Id;
        } catch (Exception e) {
            throw new AuraHandledException('PDF generation failed: ' + e.getMessage());
        }
    }
}
