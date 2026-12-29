public with sharing class ConvertLeadAction {
    @InvocableMethod(label='Convert Lead' description='Convert a Lead to a Contact, Account, and optionally an Opportunity')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            List<LeadStatus> convertedStatuses = [SELECT MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
            if (convertedStatuses.isEmpty()) {
                r.success = false;
                r.message = 'No converted lead status found in org.';
                return new List<Result>{r};
            }
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(req.leadId);
            lc.setConvertedStatus(convertedStatuses[0].MasterLabel);
            Boolean createOpp = req.createOpportunity != null ? req.createOpportunity : false;
            lc.setDoNotCreateOpportunity(!createOpp);
            if (createOpp && String.isNotBlank(req.opportunityName)) lc.setOpportunityName(req.opportunityName);
            Database.LeadConvertResult lcr = Database.convertLead(lc);
            if (lcr.isSuccess()) {
                r.success = true;
                r.contactId = lcr.getContactId();
                r.accountId = lcr.getAccountId();
                r.opportunityId = lcr.getOpportunityId();
                r.message = 'Lead converted successfully.';
            } else {
                r.success = false;
                r.message = lcr.getErrors()[0].getMessage();
            }
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Lead Id' required=true) public String leadId;
        @InvocableVariable(label='Create Opportunity') public Boolean createOpportunity;
        @InvocableVariable(label='Opportunity Name') public String opportunityName;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Contact Id') public String contactId;
        @InvocableVariable(label='Account Id') public String accountId;
        @InvocableVariable(label='Opportunity Id') public String opportunityId;
        @InvocableVariable(label='Message') public String message;
    }
}
