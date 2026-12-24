# Service 360

A customer-facing Agentforce chat experience deployed on a Salesforce Experience Site. Customers chat with an AI agent that answers questions about their support tickets, account entitlements, ARR tier, and interaction history — all sourced live from Snowflake via Data Cloud.

## What It Does

**Customer experience:**
- "What's the status of my case 00012345?"
- "What support entitlements does my account have?"
- "Show me the recent support history for TechCorp"
- "List our open tickets"

The agent never invents data — every response cites the specific Data Cloud DMO it was sourced from. If a record is not found, it says so and offers to escalate to a human agent.

## Architecture

```
Snowflake (source of truth)
      │
      ▼ Data Streams
Data Cloud
      │
      ├── SF_Ticket_Status__dlm      ← case/ticket data
      ├── SF_Customer_360__dlm       ← account 360: tier, ARR, entitlement, risk
      └── SF_Activity_History__dlm   ← interaction history with sentiment
      │
      ▼ SOQL via @InvocableMethod
Service360DataCloudQuery.cls
      │
      ▼ Agentforce Action
Service 360 Agent (Agentforce)
      │
      ▼ Experience Builder chat widget
Service360Demo Experience Site
(storm-4ebc922d099da7.my.site.com/service360)
```

## Data Schema

### SF_Ticket_Status__dlm
Stores support ticket data synced from Snowflake.

| Field | Description |
|-------|-------------|
| `SF_CASE_NUMBER__c` | 8-digit case number (Decimal) |
| `TICKET_ID__c` | Internal ticket ID (e.g. TKT-1001) |
| `ACCOUNT_NAME__c` | Customer account name |
| `CONTACT_NAME__c` | Contact who raised the ticket |
| `SUBJECT__c` | Ticket subject line |
| `STATUS__c` | Current status (Open, In Progress, Resolved, etc.) |
| `PRIORITY__c` | Priority level |
| `PRODUCT__c` | Product associated with ticket |
| `LAST_PUBLIC_UPDATE__c` | Last customer-visible update timestamp |
| `ENTITLEMENT__c` | Support entitlement level |
| `TIER__c` | Customer tier |

### SF_Customer_360__dlm
Complete account profile including entitlements and risk indicators.

| Field | Description |
|-------|-------------|
| `ACCOUNT_ID__c` | Account identifier |
| `ACCOUNT_NAME__c` | Account name |
| `TIER__c` | Support tier (e.g. Premier, Standard) |
| `CONTRACT_STATUS__c` | Active / Expired / Pending |
| `ARR__c` | Annual Recurring Revenue |
| `ENTITLEMENT__c` | Entitlement description |
| `PRODUCTS__c` | Products under contract |
| `OPEN_CASE_COUNT__c` | Current open case count |
| `RISK_FLAG__c` | Churn risk indicator |
| `VERIFIED__c` | Whether account identity is verified |

### SF_Activity_History__dlm
Customer interaction log with sentiment scoring.

| Field | Description |
|-------|-------------|
| `activity_id__c` | Unique activity ID |
| `account_id__c` | Account reference |
| `ticket_id__c` | Related ticket |
| `activity_type__c` | Type: Call, Email, Chat, etc. |
| `channel__c` | Channel used |
| `occurred_at__c` | Timestamp |
| `summary__c` | Activity summary |
| `sentiment__c` | Positive / Neutral / Negative |

## Query Modes

The `Service360DataCloudQuery` Apex class supports 5 query modes via the `queryType` input:

| Mode | Description | Required Input |
|------|-------------|----------------|
| `ticket` | Look up a specific case by number | `caseNumber` |
| `account` | Look up account entitlements and 360 view | `accountName` |
| `activity` | Recent interaction history with sentiment | `accountName` or `ticketId` |
| `list_tickets` | List recent tickets (optionally filtered by account) | optional `accountName` |
| `list_accounts` | List all accounts with tier and risk summary | none |

### Example Agent Conversation

```
Customer: What is the status of case 00012345?
→ queryType: "ticket", caseNumber: "00012345"
→ Returns: status, last public update, entitlement, tier
→ Citation: "SF Ticket Status DMO, case 00012345"

Customer: What entitlements does TechCorp have?
→ queryType: "account", accountName: "TechCorp"
→ Returns: tier, ARR, entitlement, products, open case count
→ Citation: "SF Customer 360 DMO, account TechCorp"
```

## Citation Guardrails

The class enforces strict citation behaviour:
- Every response includes a `citation` field naming the exact DMO and record
- If no record is found, `citation` is always "No Data Cloud record cited."
- If an account is not `VERIFIED__c`, the agent is instructed not to cite entitlements
- Negative sentiment on activity history triggers an escalation prompt
- The `@InvocableMethod` description tells the agent: *"Cite returned fields only. Never invent status, entitlements, or history."*

## Deployment

### Prerequisites
- Salesforce org with Data Cloud enabled
- Snowflake connected as a Data Cloud external data source
- Data Streams configured for the three DMOs above
- Experience Site created (Service360Demo recommended)
- Agentforce enabled

### Deploy the Apex Class
```bash
sf project deploy start --source-dir force-app/main/default/classes --target-org <your-org-alias>
```

### Create the Agent
1. Go to **Setup → Agent Studio**
2. Create a new agent of type "Customer"
3. Add the action: search for "Query Service 360 Data Cloud"
4. Configure the agent topic with instructions referencing the 5 query modes
5. Set citation guardrail instructions in the agent topic

### Add to Experience Site
1. Go to **Experience Builder → Service360Demo**
2. Add the **Embedded Messaging** or **Einstein Bot** component
3. Connect it to your Service 360 Agent
4. Publish the site

## Project Structure

```
service-360/
├── sfdx-project.json
└── force-app/
    └── main/
        └── default/
            └── classes/
                ├── Service360DataCloudQuery.cls
                └── Service360DataCloudQuery.cls-meta.xml
```
