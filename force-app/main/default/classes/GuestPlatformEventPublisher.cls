/**
 * GuestPlatformEventPublisher
 *
 * Publishes a Platform Event from a guest (unauthenticated) user context.
 *
 * Guest users on an Experience Cloud site cannot create or update many
 * objects directly (for example IndividualApplication in Education Cloud).
 * Instead, the form hands its data to this class, which publishes a
 * Form_Submission__e event. A trigger subscribed to that event runs in the
 * automated process context and creates the records there.
 *
 * Call it from an OmniScript Integration Procedure, a Screen Flow
 * (invocable wrapper) or an LWC.
 */
public without sharing class GuestPlatformEventPublisher {

    @AuraEnabled
    public static String publishFormSubmission(Map<String, Object> formData) {
        try {
            Form_Submission__e evt = new Form_Submission__e();
            evt.Payload__c      = JSON.serialize(formData);
            evt.Form_Type__c    = (String) formData.get('formType');
            evt.Submitted_At__c = System.now();

            Database.SaveResult result = EventBus.publish(evt);

            if (result.isSuccess()) {
                return 'SUCCESS';
            }

            String errors = '';
            for (Database.Error err : result.getErrors()) {
                errors += err.getMessage() + '; ';
            }
            throw new AuraHandledException('Event publish failed: ' + errors);
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}
