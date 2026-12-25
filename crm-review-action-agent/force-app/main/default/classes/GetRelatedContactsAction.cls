public with sharing class GetRelatedContactsAction {
    @InvocableMethod(label='Get Related Contacts' description='Retrieve all contacts linked to a given Account')
    public static List<Result> execute(List<Request> requests) {
        String accountId = requests[0].accountId;
        List<Contact> contacts = [SELECT Id, Name, Title, Email, Phone, Department, OwnerId FROM Contact WHERE AccountId = :accountId ORDER BY Name ASC];
        Result r = new Result();
        r.resultJson = JSON.serialize(contacts);
        r.recordCount = contacts.size();
        r.message = 'Found ' + contacts.size() + ' contact(s) for this account.';
        return new List<Result>{r};
    }
    public class Request {
        @InvocableVariable(label='Account Id' required=true) public String accountId;
    }
    public class Result {
        @InvocableVariable(label='Result JSON') public String resultJson;
        @InvocableVariable(label='Record Count') public Integer recordCount;
        @InvocableVariable(label='Message') public String message;
    }
}
