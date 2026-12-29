public with sharing class GetTrendingOpportunitiesAction {
    @InvocableMethod(label='Get Trending Opportunities' description='Retrieve the latest 30 opportunities sorted by created date descending')
    public static List<Result> execute(List<Request> requests) {
        Integer lim = (requests[0].limitCount != null && requests[0].limitCount > 0) ? requests[0].limitCount : 30;
        if (lim > 50) lim = 50;
        List<Opportunity> opps = [SELECT Id, Name, StageName, Amount, CloseDate, Probability, OwnerId, Owner.Name, AccountId, Account.Name, CreatedDate FROM Opportunity ORDER BY CreatedDate DESC LIMIT :lim];
        Result r = new Result();
        r.resultJson = JSON.serialize(opps);
        r.recordCount = opps.size();
        r.message = 'Retrieved ' + opps.size() + ' trending opportunity(ies).';
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Limit' description='Number of records to return, default 30, max 50') public Integer limitCount;
    }
    public class Result {
        @InvocableVariable(label='Result JSON') public String resultJson;
        @InvocableVariable(label='Record Count') public Integer recordCount;
        @InvocableVariable(label='Message') public String message;
    }
}
