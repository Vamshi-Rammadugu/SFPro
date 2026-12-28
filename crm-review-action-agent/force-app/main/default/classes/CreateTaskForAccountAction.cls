public with sharing class CreateTaskForAccountAction {
    @InvocableMethod(label='Create Task For Account' description='Create a follow-up Task on an Account record')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Task t = new Task();
            t.WhatId = req.accountId;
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
        @InvocableVariable(label='Account Id' required=true) public String accountId;
        @InvocableVariable(label='Subject') public String subject;
        @InvocableVariable(label='Due Date') public Date dueDate;
        @InvocableVariable(label='Priority') public String priority;
        @InvocableVariable(label='Description') public String description;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Task Id') public String taskId;
        @InvocableVariable(label='Message') public String message;
    }
}
