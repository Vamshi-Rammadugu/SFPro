public with sharing class SearchAccountsAction {
    @InvocableMethod(label='Search Accounts' description='Search accounts by name, industry, or owner')
    public static List<Result> execute(List<Request> requests) {
        Request req = requests[0];
        String likeT = String.isNotBlank(req.searchTerm) ? '%' + req.searchTerm + '%' : null;
        String industry = String.isNotBlank(req.industry) ? req.industry : null;
        String ownerId = String.isNotBlank(req.ownerId) ? req.ownerId : null;
        String q = 'SELECT Id, Name, Industry, AnnualRevenue, Phone, Website, OwnerId, Owner.Name, BillingCity, BillingState FROM Account';
        List<String> conds = new List<String>();
        if (likeT != null) conds.add('Name LIKE :likeT');
        if (industry != null) conds.add('Industry = :industry');
        if (ownerId != null) conds.add('OwnerId = :ownerId');
        if (!conds.isEmpty()) q += ' WHERE ' + String.join(conds, ' AND ');
        q += ' ORDER BY LastModifiedDate DESC LIMIT 20';
        List<Account> accounts = Database.query(q);
        Result r = new Result();
        r.resultJson = JSON.serialize(accounts);
        r.recordCount = accounts.size();
        r.message = 'Found ' + accounts.size() + ' account(s).';
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Search Term') public String searchTerm;
        @InvocableVariable(label='Industry') public String industry;
        @InvocableVariable(label='Owner Id') public String ownerId;
    }
    public class Result {
        @InvocableVariable(label='Result JSON') public String resultJson;
        @InvocableVariable(label='Record Count') public Integer recordCount;
        @InvocableVariable(label='Message') public String message;
    }
}
