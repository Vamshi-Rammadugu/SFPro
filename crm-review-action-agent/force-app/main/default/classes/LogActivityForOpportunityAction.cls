public with sharing class LogActivityForOpportunityAction {
    @InvocableMethod(label='Log Activity For Opportunity' description='Log a completed call or note on an Opportunity record')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Task t = new Task();
            t.WhatId = req.opportunityId;
            t.Subject = String.isNotBlank(req.subject) ? req.subject : 'Activity';
            t.Description = req.description;
            t.Status = 'Completed';
            t.ActivityDate = Date.today();
            insert t;
            r.success = true;
            r.activityId = t.Id;
            r.message = 'Activity logged successfully.';
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Opportunity Id' required=true) public String opportunityId;
        @InvocableVariable(label='Subject') public String subject;
        @InvocableVariable(label='Description') public String description;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Activity Id') public String activityId;
        @InvocableVariable(label='Message') public String message;
    }
}
