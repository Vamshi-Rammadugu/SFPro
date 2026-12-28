public with sharing class AddContactToAccountAction {
    @InvocableMethod(label='Add Contact To Account' description='Create a new Contact and link it to an Account')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Contact c = new Contact();
            c.AccountId = req.accountId;
            c.FirstName = req.contactFirstName;
            c.LastName = req.contactLastName;
            if (String.isNotBlank(req.contactEmail)) c.Email = req.contactEmail;
            if (String.isNotBlank(req.contactPhone)) c.Phone = req.contactPhone;
            if (String.isNotBlank(req.contactTitle)) c.Title = req.contactTitle;
            insert c;
            r.success = true;
            r.contactId = c.Id;
            r.message = 'Contact created and linked to account successfully.';
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Account Id' required=true) public String accountId;
        @InvocableVariable(label='Contact First Name') public String contactFirstName;
        @InvocableVariable(label='Contact Last Name' required=true) public String contactLastName;
        @InvocableVariable(label='Contact Email') public String contactEmail;
        @InvocableVariable(label='Contact Phone') public String contactPhone;
        @InvocableVariable(label='Contact Title') public String contactTitle;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Contact Id') public String contactId;
        @InvocableVariable(label='Message') public String message;
    }
}
