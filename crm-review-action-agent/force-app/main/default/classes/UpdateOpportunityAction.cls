public with sharing class UpdateOpportunityAction {
    @InvocableMethod(label='Update Opportunity' description='Update fields on an Opportunity record')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        Result r = new Result();
        try {
            Opportunity o = new Opportunity(Id = req.opportunityId);
            if (String.isNotBlank(req.stageName)) o.StageName = req.stageName;
            if (req.amount != null) o.Amount = req.amount;
            if (req.closeDate != null) o.CloseDate = req.closeDate;
            if (req.probability != null) o.Probability = req.probability;
            if (String.isNotBlank(req.description)) o.Description = req.description;
            if (String.isNotBlank(req.nextStep)) o.NextStep = req.nextStep;
            if (String.isNotBlank(req.ownerId)) o.OwnerId = req.ownerId;
            update o;
            r.success = true;
            r.message = 'Opportunity updated successfully.';
        } catch (Exception e) {
            r.success = false;
            r.message = 'Error: ' + e.getMessage();
        }
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Opportunity Id' required=true) public String opportunityId;
        @InvocableVariable(label='Stage Name') public String stageName;
        @InvocableVariable(label='Amount') public Decimal amount;
        @InvocableVariable(label='Close Date') public Date closeDate;
        @InvocableVariable(label='Probability') public Decimal probability;
        @InvocableVariable(label='Description') public String description;
        @InvocableVariable(label='Next Step') public String nextStep;
        @InvocableVariable(label='Owner Id') public String ownerId;
    }
    public class Result {
        @InvocableVariable(label='Success') public Boolean success;
        @InvocableVariable(label='Message') public String message;
    }
}
