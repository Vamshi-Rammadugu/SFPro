public with sharing class CloseOpportunityAction {
    @InvocableMethod(label='Close Opportunity' description='Mark an Opportunity as Closed Won or Closed Lost')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Opportunity o = new Opportunity(Id = req.opportunityId);
            o.StageName = req.closeType;
            if (String.isNotBlank(req.closeReason)) o.Description = req.closeReason;
            update o;
            r.success = true;
            r.message = 'Opportunity marked as ' + req.closeType + '.';
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Opportunity Id' required=true) public String opportunityId;
        @InvocableVariable(label='Close Type' description='Closed Won or Closed Lost' required=true) public String closeType;
        @InvocableVariable(label='Close Reason') public String closeReason;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Message') public String message;
    }
}
