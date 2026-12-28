public with sharing class UpdateLeadAction {
    @InvocableMethod(label='Update Lead' description='Update fields on a Lead record')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Lead l = new Lead(Id = req.leadId);
            if (String.isNotBlank(req.status)) l.Status = req.status;
            if (String.isNotBlank(req.rating)) l.Rating = req.rating;
            if (String.isNotBlank(req.leadSource)) l.LeadSource = req.leadSource;
            if (String.isNotBlank(req.firstName)) l.FirstName = req.firstName;
            if (String.isNotBlank(req.lastName)) l.LastName = req.lastName;
            if (String.isNotBlank(req.company)) l.Company = req.company;
            if (String.isNotBlank(req.email)) l.Email = req.email;
            if (String.isNotBlank(req.phone)) l.Phone = req.phone;
            if (String.isNotBlank(req.title)) l.Title = req.title;
            if (String.isNotBlank(req.description)) l.Description = req.description;
            if (String.isNotBlank(req.ownerId)) l.OwnerId = req.ownerId;
            update l;
            r.success = true;
            r.message = 'Lead updated successfully.';
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Lead Id' required=true) public String leadId;
        @InvocableVariable(label='Status') public String status;
        @InvocableVariable(label='Rating') public String rating;
        @InvocableVariable(label='Lead Source') public String leadSource;
        @InvocableVariable(label='First Name') public String firstName;
        @InvocableVariable(label='Last Name') public String lastName;
        @InvocableVariable(label='Company') public String company;
        @InvocableVariable(label='Email') public String email;
        @InvocableVariable(label='Phone') public String phone;
        @InvocableVariable(label='Title') public String title;
        @InvocableVariable(label='Description') public String description;
        @InvocableVariable(label='Owner Id') public String ownerId;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Message') public String message;
    }
}
