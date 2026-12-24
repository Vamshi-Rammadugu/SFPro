public with sharing class CreateTaskForLeadAction {
    @InvocableMethod(label='Create Task For Lead' description='Create a follow-up Task on a Lead record')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Task t = new Task();
            t.WhoId = req.leadId;
            t.Subject = String.isNotBlank(req.subject) ? req.subject : 'Follow Up';
            t.Description = req.description;
            t.Status = 'Not Started';
            t.Priority = String.isNotBlank(req.priority) ? req.priority : 'Normal';
            if (req.dueDate != null) t.ActivityDate = req.dueDate;
            insert t;
            r.success = true;
            r.taskId = t.Id;
            r.message = 'Task created successfully.';
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Lead Id' required=true) public String leadId;
        @InvocableVariable(label='Subject') public String subject;
        @InvocableVariable(label='Due Date') public Date dueDate;
        @InvocableVariable(label='Priority' description='High, Normal, or Low') public String priority;
        @InvocableVariable(label='Description') public String description;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Task Id') public String taskId;
        @InvocableVariable(label='Message') public String message;
    }
}
