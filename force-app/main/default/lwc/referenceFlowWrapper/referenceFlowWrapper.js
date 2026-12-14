/**
 * referenceFlowWrapper
 *
 * Reusable wrapper that launches any Screen Flow by API name, so one
 * component serves every form type instead of one component per form.
 * Set flowApiName in Experience Builder / App Builder or from a parent.
 */
import { LightningElement, api } from 'lwc';

export default class ReferenceFlowWrapper extends LightningElement {
    @api flowApiName;
    isLoading = true;

    connectedCallback() {
        // Short delay so the flow can initialise before it is rendered
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        setTimeout(() => {
            this.isLoading = false;
        }, 500);
    }

    handleStatusChange(event) {
        const status = event.detail.status;

        if (status === 'FINISHED' || status === 'FINISHED_SCREEN') {
            this.dispatchEvent(new CustomEvent('flowfinished', { detail: { status } }));
        }

        if (status === 'ERROR') {
            // eslint-disable-next-line no-console
            console.error('Flow encountered an error:', event.detail);
        }
    }
}
