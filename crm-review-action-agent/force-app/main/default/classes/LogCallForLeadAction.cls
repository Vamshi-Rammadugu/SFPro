public with sharing class LogCallForLeadAction {
    @InvocableMethod(label='Log Call For Lead' description='Log a completed call as a Task on a Lead record')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Task t = new Task();
            t.WhoId = req.leadId;
            t.Subject = String.isNotBlank(req.subject) ? req.subject : 'Call';
            t.Description = req.description;
            t.Status = 'Completed';
            t.Type = 'Call';
            t.ActivityDate = Date.today();
            if (req.callDurationSeconds != null) t.CallDurationInSeconds = req.callDurationSeconds;
            insert t;
            r.success = true;
            r.activityId = t.Id;
            r.message = 'Call logged successfully.';
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Lead Id' required=true) public String leadId;
        @InvocableVariable(label='Subject') public String subject;
        @InvocableVariable(label='Description') public String description;
        @InvocableVariable(label='Call Duration Seconds') public Integer callDurationSeconds;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Activity Id') public String activityId;
        @InvocableVariable(label='Message') public String message;
    }
}
