public with sharing class SearchLeadsAction {
    @InvocableMethod(label='Search Leads' description='Search leads by name, company, status, or owner')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        String likeT = String.isNotBlank(req.searchTerm) ? '%' + req.searchTerm + '%' : null;
        String status = String.isNotBlank(req.status) ? req.status : null;
        String ownerId = String.isNotBlank(req.ownerId) ? req.ownerId : null;
        String q = 'SELECT Id, FirstName, LastName, Company, Email, Phone, Status, Rating, LeadSource, Owner.Name FROM Lead WHERE IsConverted = false';
        if (likeT != null) q += ' AND (FirstName LIKE :likeT OR LastName LIKE :likeT OR Company LIKE :likeT)';
        if (status != null) q += ' AND Status = :status';
        if (ownerId != null) q += ' AND OwnerId = :ownerId';
        q += ' ORDER BY LastModifiedDate DESC LIMIT 20';
        List<Lead> leads = Database.query(q);
        Result r = new Result();
        r.resultJson = JSON.serialize(leads);
        r.recordCount = leads.size();
        r.message = 'Found ' + leads.size() + ' lead(s).';
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Search Term') public String searchTerm;
        @InvocableVariable(label='Status') public String status;
        @InvocableVariable(label='Owner Id') public String ownerId;
    }
    public class Result {
        @InvocableVariable(label='Result JSON') public String resultJson;
        @InvocableVariable(label='Record Count') public Integer recordCount;
        @InvocableVariable(label='Message') public String message;
    }
}
