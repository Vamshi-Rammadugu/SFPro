public with sharing class UpdateAccountAction {
    @InvocableMethod(label='Update Account' description='Update fields on an Account record')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Account a = new Account(Id = req.accountId);
            if (String.isNotBlank(req.name)) a.Name = req.name;
            if (String.isNotBlank(req.industry)) a.Industry = req.industry;
            if (req.annualRevenue != null) a.AnnualRevenue = req.annualRevenue;
            if (String.isNotBlank(req.phone)) a.Phone = req.phone;
            if (String.isNotBlank(req.website)) a.Website = req.website;
            if (String.isNotBlank(req.description)) a.Description = req.description;
            if (String.isNotBlank(req.billingStreet)) a.BillingStreet = req.billingStreet;
            if (String.isNotBlank(req.billingCity)) a.BillingCity = req.billingCity;
            if (String.isNotBlank(req.billingState)) a.BillingState = req.billingState;
            if (String.isNotBlank(req.billingPostalCode)) a.BillingPostalCode = req.billingPostalCode;
            if (String.isNotBlank(req.billingCountry)) a.BillingCountry = req.billingCountry;
            if (String.isNotBlank(req.ownerId)) a.OwnerId = req.ownerId;
            update a;
            r.success = true;
            r.message = 'Account updated successfully.';
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Account Id' required=true) public String accountId;
        @InvocableVariable(label='Name') public String name;
        @InvocableVariable(label='Industry') public String industry;
        @InvocableVariable(label='Annual Revenue') public Decimal annualRevenue;
        @InvocableVariable(label='Phone') public String phone;
        @InvocableVariable(label='Website') public String website;
        @InvocableVariable(label='Description') public String description;
        @InvocableVariable(label='Billing Street') public String billingStreet;
        @InvocableVariable(label='Billing City') public String billingCity;
        @InvocableVariable(label='Billing State') public String billingState;
        @InvocableVariable(label='Billing Postal Code') public String billingPostalCode;
        @InvocableVariable(label='Billing Country') public String billingCountry;
        @InvocableVariable(label='Owner Id') public String ownerId;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Message') public String message;
    }
}
