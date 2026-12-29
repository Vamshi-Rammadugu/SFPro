public with sharing class SearchOpportunitiesAction {
    @InvocableMethod(label='Search Opportunities' description='Search and filter opportunities by stage, owner, close date range, or amount')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        String likeT = String.isNotBlank(req.searchTerm) ? '%' + req.searchTerm + '%' : null;
        String stage = String.isNotBlank(req.stage) ? req.stage : null;
        String ownerId = String.isNotBlank(req.ownerId) ? req.ownerId : null;
        Decimal minAmount = req.minAmount;
        Date closeDateFrom = req.closeDateFrom;
        Date closeDateTo = req.closeDateTo;
        String q = 'SELECT Id, Name, StageName, Amount, CloseDate, Probability, OwnerId, Owner.Name, AccountId, Account.Name FROM Opportunity WHERE IsClosed = false';
        if (likeT != null) q += ' AND Name LIKE :likeT';
        if (stage != null) q += ' AND StageName = :stage';
        if (ownerId != null) q += ' AND OwnerId = :ownerId';
        if (minAmount != null) q += ' AND Amount >= :minAmount';
        if (closeDateFrom != null) q += ' AND CloseDate >= :closeDateFrom';
        if (closeDateTo != null) q += ' AND CloseDate <= :closeDateTo';
        q += ' ORDER BY CloseDate ASC LIMIT 30';
        List<Opportunity> opps = Database.query(q);
        Result r = new Result();
        r.resultJson = JSON.serialize(opps);
        r.recordCount = opps.size();
        r.message = 'Found ' + opps.size() + ' opportunity(ies).';
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Search Term') public String searchTerm;
        @InvocableVariable(label='Stage') public String stage;
        @InvocableVariable(label='Owner Id') public String ownerId;
        @InvocableVariable(label='Close Date From') public Date closeDateFrom;
        @InvocableVariable(label='Close Date To') public Date closeDateTo;
        @InvocableVariable(label='Min Amount') public Decimal minAmount;
    }
    public class Result {
        @InvocableVariable(label='Result JSON') public String resultJson;
        @InvocableVariable(label='Record Count') public Integer recordCount;
        @InvocableVariable(label='Message') public String message;
    }
}
