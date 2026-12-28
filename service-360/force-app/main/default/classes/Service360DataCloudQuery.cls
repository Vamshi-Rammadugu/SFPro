public with sharing class Service360DataCloudQuery {
    @InvocableMethod(
        label='Query Service 360 Data Cloud'
        description='Looks up SF Ticket Status or SF Customer 360 DMOs. Cite returned fields only. Never invent status, entitlements, or history.'
    )
    public static List<Response> execute(List<Request> requests) {
        List<Response> results = new List<Response>();
        for (Request request : requests) {
            results.add(run(request));
        }
        return results;
    }

    private static Response run(Request request) {
        Response response = new Response();
        String mode = request.queryType == null ? '' : request.queryType.trim().toLowerCase();
        if (mode == 'ticket' || mode == 'ticket status' || mode == 'case') {
            return queryTicket(request, response);
        }
        if (mode == 'account' || mode == 'account status' || mode == 'customer') {
            return queryAccount(request, response);
        }
        if (mode == 'activity' || mode == 'activity history' || mode == 'history') {
            return queryActivity(request, response);
        }
        if (mode == 'list_tickets' || mode == 'list tickets') {
            return listTickets(request, response);
        }
        if (mode == 'list_accounts' || mode == 'list accounts') {
            return listAccounts(request, response);
        }
        response.found = false;
        response.citation = 'No Data Cloud record cited.';
        response.message = 'queryType must be ticket, account, activity, list_tickets, or list_accounts.';
        return response;
    }

    private static Response queryTicket(Request request, Response response) {
        Decimal caseNumber = parseCaseNumber(request.caseNumber);
        if (caseNumber == null) {
            response.found = false;
            response.citation = 'No Data Cloud record cited.';
            response.message = 'Ask for an 8-digit case number such as 00001234. Do not invent ticket status.';
            return response;
        }
        List<SF_Ticket_Status__dlm> rows = [
            SELECT SF_CASE_NUMBER__c, TICKET_ID__c, ACCOUNT_NAME__c, CONTACT_NAME__c, SUBJECT__c,
                   STATUS__c, PRIORITY__c, PRODUCT__c, LAST_PUBLIC_UPDATE__c, ENTITLEMENT__c, TIER__c
            FROM SF_Ticket_Status__dlm
            WHERE SF_CASE_NUMBER__c = :caseNumber
            LIMIT 1
        ];
        if (rows.isEmpty()) {
            response.found = false;
            response.caseNumber = formatCaseNumber(caseNumber);
            response.citation = 'No Data Cloud record cited.';
            response.message = 'No SF Ticket Status row for that case number. Say you cannot cite status and offer to escalate.';
            return response;
        }
        SF_Ticket_Status__dlm row = rows[0];
        response.found = true;
        response.caseNumber = formatCaseNumber(row.SF_CASE_NUMBER__c);
        response.ticketId = row.TICKET_ID__c;
        response.accountName = row.ACCOUNT_NAME__c;
        response.contactName = row.CONTACT_NAME__c;
        response.subject = row.SUBJECT__c;
        response.status = row.STATUS__c;
        response.priority = row.PRIORITY__c;
        response.product = row.PRODUCT__c;
        response.lastPublicUpdate = row.LAST_PUBLIC_UPDATE__c;
        response.entitlement = row.ENTITLEMENT__c;
        response.tier = row.TIER__c;
        response.citation = 'SF Ticket Status DMO, case ' + response.caseNumber;
        response.message =
            'Case ' + response.caseNumber +
            ' for ' + nullToEmpty(row.ACCOUNT_NAME__c) +
            ' / ' + nullToEmpty(row.CONTACT_NAME__c) +
            ' is ' + nullToEmpty(row.STATUS__c) +
            '. Last public update: ' + nullToEmpty(row.LAST_PUBLIC_UPDATE__c) +
            '. Cite this Data Cloud ticket record. Do not invent further status.';
        return response;
    }

    private static Response queryAccount(Request request, Response response) {
        String accountName = request.accountName == null ? '' : request.accountName.trim();
        if (String.isBlank(accountName)) {
            response.found = false;
            response.citation = 'No Data Cloud record cited.';
            response.message = 'Ask for the account name (for example Tech Labs) before citing entitlements.';
            return response;
        }
        String likeName = '%' + accountName + '%';
        List<SF_Customer_360__dlm> rows = [
            SELECT ACCOUNT_ID__c, ACCOUNT_NAME__c, TIER__c, CONTRACT_STATUS__c, ARR__c, ENTITLEMENT__c,
                   PRODUCTS__c, OPEN_CASE_COUNT__c, RISK_FLAG__c, FULL_NAME__c, EMAIL__c, ROLE__c,
                   VERIFIED__c, SF_CASE_NUMBER__c, TICKET_SUBJECT__c, TICKET_STATUS__c
            FROM SF_Customer_360__dlm
            WHERE ACCOUNT_NAME__c LIKE :likeName
            LIMIT 5
        ];
        if (rows.isEmpty()) {
            response.found = false;
            response.accountName = accountName;
            response.citation = 'No Data Cloud record cited.';
            response.message = 'No SF Customer 360 row for that account. Do not invent tier or entitlements. Offer to escalate.';
            return response;
        }
        SF_Customer_360__dlm row = rows[0];
        if (row.VERIFIED__c != true) {
            response.found = false;
            response.accountName = row.ACCOUNT_NAME__c;
            response.citation = 'No Data Cloud record cited.';
            response.message = 'Account exists but is not verified. Ask the customer to verify before citing entitlements.';
            return response;
        }
        response.found = true;
        response.accountId = row.ACCOUNT_ID__c;
        response.accountName = row.ACCOUNT_NAME__c;
        response.tier = row.TIER__c;
        response.contractStatus = row.CONTRACT_STATUS__c;
        response.arr = row.ARR__c;
        response.entitlement = row.ENTITLEMENT__c;
        response.products = row.PRODUCTS__c;
        response.openCaseCount = row.OPEN_CASE_COUNT__c;
        response.riskFlag = row.RISK_FLAG__c;
        response.contactName = row.FULL_NAME__c;
        response.email = row.EMAIL__c;
        response.role = row.ROLE__c;
        response.verified = row.VERIFIED__c;
        response.caseNumber = formatCaseNumber(row.SF_CASE_NUMBER__c);
        response.subject = row.TICKET_SUBJECT__c;
        response.status = row.TICKET_STATUS__c;
        response.citation = 'SF Customer 360 DMO, account ' + row.ACCOUNT_NAME__c;
        response.message =
            nullToEmpty(row.ACCOUNT_NAME__c) +
            ' is ' + nullToEmpty(row.TIER__c) +
            ' with entitlement ' + nullToEmpty(row.ENTITLEMENT__c) +
            '. Products: ' + nullToEmpty(row.PRODUCTS__c) +
            '. Open cases: ' + String.valueOf(row.OPEN_CASE_COUNT__c) +
            '. Cite this Data Cloud customer 360 record. Do not invent entitlements.';
        return response;
    }

    private static Response queryActivity(Request request, Response response) {
        String accountId   = request.accountId   == null ? '' : request.accountId.trim();
        String accountName = request.accountName == null ? '' : request.accountName.trim();
        String ticketId    = request.ticketId    == null ? '' : request.ticketId.trim();
        if (String.isBlank(accountId) && String.isBlank(accountName) && String.isBlank(ticketId)) {
            response.found = false;
            response.citation = 'No Data Cloud record cited.';
            response.message = 'Ask for the account name or ticket/case number before looking up activity history.';
            return response;
        }
        List<SF_Activity_History__dlm> rows;
        if (!String.isBlank(ticketId)) {
            rows = [
                SELECT activity_id__c, account_id__c, ticket_id__c, activity_type__c,
                       channel__c, occurred_at__c, summary__c, sentiment__c
                FROM SF_Activity_History__dlm
                WHERE ticket_id__c = :ticketId
                ORDER BY occurred_at__c DESC
                LIMIT 5
            ];
        } else {
            String searchTerm = String.isBlank(accountId) ? accountName : accountId;
            String keyword = searchTerm.toUpperCase().replaceAll('[^A-Z0-9]', '-');
            String likeId = '%' + keyword.split('-')[0] + '%';
            rows = [
                SELECT activity_id__c, account_id__c, ticket_id__c, activity_type__c,
                       channel__c, occurred_at__c, summary__c, sentiment__c
                FROM SF_Activity_History__dlm
                WHERE account_id__c LIKE :likeId
                ORDER BY occurred_at__c DESC
                LIMIT 5
            ];
        }
        if (rows.isEmpty()) {
            response.found = false;
            response.citation = 'No Data Cloud record cited.';
            response.message = 'No activity history found. Do not invent history. Offer to escalate.';
            return response;
        }
        response.found = true;
        String summary = '';
        Boolean hasNegative = false;
        for (SF_Activity_History__dlm row : rows) {
            String dateStr = row.occurred_at__c != null ? String.valueOf(row.occurred_at__c).substring(0,10) : 'unknown date';
            summary += dateStr + ' | ' + nullToEmpty(row.channel__c) + ' | ' + nullToEmpty(row.activity_type__c)
                    + ' | ' + nullToEmpty(row.summary__c) + '\n';
            if (row.sentiment__c == 'Negative') hasNegative = true;
        }
        response.citation = 'SF Activity History DMO';
        response.message = 'Recent activity:\n' + summary
            + (hasNegative ? 'WARNING: negative sentiment detected — proactively offer escalation to a human agent.' : '');
        return response;
    }

    private static Response listTickets(Request request, Response response) {
        Integer lim = request.listLimit != null ? request.listLimit.intValue() : 5;
        if (lim > 20) lim = 20;
        List<SF_Ticket_Status__dlm> rows;
        if (!String.isBlank(request.accountName)) {
            String likeAcc = '%' + request.accountName + '%';
            rows = [
                SELECT SF_CASE_NUMBER__c, ACCOUNT_NAME__c, SUBJECT__c, STATUS__c, PRIORITY__c, UPDATED_AT__c
                FROM SF_Ticket_Status__dlm
                WHERE ACCOUNT_NAME__c LIKE :likeAcc
                ORDER BY UPDATED_AT__c DESC
                LIMIT :lim
            ];
        } else {
            rows = [
                SELECT SF_CASE_NUMBER__c, ACCOUNT_NAME__c, SUBJECT__c, STATUS__c, PRIORITY__c, UPDATED_AT__c
                FROM SF_Ticket_Status__dlm
                ORDER BY UPDATED_AT__c DESC
                LIMIT :lim
            ];
        }
        if (rows.isEmpty()) {
            response.found = false;
            response.citation = 'No Data Cloud record cited.';
            response.message = 'No tickets found. Do not invent ticket data.';
            return response;
        }
        response.found = true;
        response.citation = 'SF Ticket Status DMO';
        String summary = '';
        for (SF_Ticket_Status__dlm row : rows) {
            summary += formatCaseNumber(row.SF_CASE_NUMBER__c)
                + ' | ' + nullToEmpty(row.ACCOUNT_NAME__c)
                + ' | ' + nullToEmpty(row.SUBJECT__c)
                + ' | ' + nullToEmpty(row.STATUS__c)
                + ' | ' + nullToEmpty(row.PRIORITY__c) + '\n';
        }
        response.message = 'Tickets (Case | Account | Subject | Status | Priority):\n' + summary
            + 'Cited from SF Ticket Status DMO. Do not invent further details.';
        return response;
    }

    private static Response listAccounts(Request request, Response response) {
        Integer lim = request.listLimit != null ? request.listLimit.intValue() : 5;
        if (lim > 20) lim = 20;
        List<SF_Customer_360__dlm> rows = [
            SELECT ACCOUNT_NAME__c, TIER__c, CONTRACT_STATUS__c, OPEN_CASE_COUNT__c, RISK_FLAG__c, PRODUCTS__c
            FROM SF_Customer_360__dlm
            ORDER BY ACCOUNT_NAME__c ASC
            LIMIT :lim
        ];
        if (rows.isEmpty()) {
            response.found = false;
            response.citation = 'No Data Cloud record cited.';
            response.message = 'No accounts found. Do not invent account data.';
            return response;
        }
        response.found = true;
        response.citation = 'SF Customer 360 DMO';
        String summary = '';
        for (SF_Customer_360__dlm row : rows) {
            summary += nullToEmpty(row.ACCOUNT_NAME__c)
                + ' | ' + nullToEmpty(row.TIER__c)
                + ' | ' + nullToEmpty(row.CONTRACT_STATUS__c)
                + ' | Open Cases: ' + String.valueOf(row.OPEN_CASE_COUNT__c)
                + ' | Risk: ' + nullToEmpty(row.RISK_FLAG__c) + '\n';
        }
        response.message = 'Accounts (Name | Tier | Contract | Open Cases | Risk):\n' + summary
            + 'Cited from SF Customer 360 DMO. Do not invent further details.';
        return response;
    }

    private static Decimal parseCaseNumber(String raw) {
        if (String.isBlank(raw)) {
            return null;
        }
        String digits = raw.replaceAll('[^0-9]', '');
        if (String.isBlank(digits)) {
            return null;
        }
        return Decimal.valueOf(digits);
    }

    private static String formatCaseNumber(Decimal value) {
        if (value == null) {
            return null;
        }
        String digits = String.valueOf(value.longValue());
        while (digits.length() < 8) {
            digits = '0' + digits;
        }
        return digits;
    }

    private static String nullToEmpty(String value) {
        return value == null ? '' : value;
    }

    public class Request {
        @InvocableVariable(label='Query Type' description='ticket, account, or activity' required=true)
        public String queryType;
        @InvocableVariable(label='Case Number' description='Case number such as 00001234')
        public String caseNumber;
        @InvocableVariable(label='Account Name' description='Account name such as Tech Labs')
        public String accountName;
        @InvocableVariable(label='Account ID' description='Account ID such as ACC-TECHLABS for activity lookup')
        public String accountId;
        @InvocableVariable(label='Ticket ID' description='Ticket ID such as TKT-1001 for activity lookup')
        public String ticketId;
        @InvocableVariable(label='List Limit' description='Number of records to return for list queries (default 5, max 20)')
        public Decimal listLimit;
    }

    public class Response {
        @InvocableVariable public Boolean found;
        @InvocableVariable public String message;
        @InvocableVariable public String citation;
        @InvocableVariable public String caseNumber;
        @InvocableVariable public String ticketId;
        @InvocableVariable public String accountId;
        @InvocableVariable public String accountName;
        @InvocableVariable public String contactName;
        @InvocableVariable public String subject;
        @InvocableVariable public String status;
        @InvocableVariable public String priority;
        @InvocableVariable public String product;
        @InvocableVariable public String lastPublicUpdate;
        @InvocableVariable public String entitlement;
        @InvocableVariable public String tier;
        @InvocableVariable public String contractStatus;
        @InvocableVariable public Decimal arr;
        @InvocableVariable public String products;
        @InvocableVariable public Decimal openCaseCount;
        @InvocableVariable public String riskFlag;
        @InvocableVariable public String email;
        @InvocableVariable public String role;
        @InvocableVariable public Boolean verified;
    }
}
