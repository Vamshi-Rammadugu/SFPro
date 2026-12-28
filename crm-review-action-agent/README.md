# CRM Review & Action Agent

A multi-subagent Agentforce system that gives sales reps a conversational interface to their CRM data. Built on Salesforce's Next-Gen Authoring (NGA) format with 17 custom Apex `@InvocableMethod` actions.

## What It Does

The agent orchestrates three specialised subagents — one per CRM domain — allowing a rep to ask questions and take actions across Leads, Opportunities, and Accounts in a single chat conversation.

**Example interactions:**
- "Find leads from Acme that are still in Working status"
- "Move opportunity ID 006Hp00001234 to Proposal/Price Quote"
- "Show me trending deals this week and log a call on the top one"
- "Get all contacts for account TechCorp and create a follow-up task"

## Architecture

```
Agentforce NGA Bundle Version
│
├── Leads Subagent
│   ├── SearchLeadsAction       — search by name, company, status, owner
│   ├── UpdateLeadAction        — update any standard field
│   ├── ConvertLeadAction       — convert to Contact + Account + Opportunity
│   ├── LogCallForLeadAction    — log completed call as Task
│   └── CreateTaskForLeadAction — create follow-up Task
│
├── Opportunities Subagent
│   ├── SearchOpportunitiesAction         — filter by stage, date, amount
│   ├── GetTrendingOpportunitiesAction    — latest 30 by created date
│   ├── UpdateOpportunityAction           — update stage, amount, close date
│   ├── CloseOpportunityAction            — mark Closed Won / Lost
│   ├── LogActivityForOpportunityAction   — log completed activity
│   └── CreateTaskForOpportunityAction    — create follow-up Task
│
└── Accounts Subagent
    ├── SearchAccountsAction           — search by name, industry, owner
    ├── GetRelatedContactsAction       — all contacts for an account
    ├── UpdateAccountAction            — update address, revenue, industry
    ├── AddContactToAccountAction      — create and link a new Contact
    ├── LogActivityForAccountAction    — log completed activity
    └── CreateTaskForAccountAction     — create follow-up Task
```

## Apex Actions Reference

### Leads Domain (5 actions)

| Class | Label | Key Inputs |
|-------|-------|------------|
| `SearchLeadsAction` | Search Leads | searchTerm, status, ownerId |
| `UpdateLeadAction` | Update Lead | leadId *(required)*, status, rating, email, phone, … |
| `ConvertLeadAction` | Convert Lead | leadId *(required)*, createOpportunity, opportunityName |
| `LogCallForLeadAction` | Log Call For Lead | leadId *(required)*, subject, description, callDurationSeconds |
| `CreateTaskForLeadAction` | Create Task For Lead | leadId *(required)*, subject, dueDate, priority |

### Opportunities Domain (6 actions)

| Class | Label | Key Inputs |
|-------|-------|------------|
| `SearchOpportunitiesAction` | Search Opportunities | searchTerm, stage, closeDateFrom, closeDateTo, minAmount |
| `GetTrendingOpportunitiesAction` | Get Trending Opportunities | limitCount (default 30, max 50) |
| `UpdateOpportunityAction` | Update Opportunity | opportunityId *(required)*, stageName, amount, closeDate |
| `CloseOpportunityAction` | Close Opportunity | opportunityId *(required)*, closeType (Closed Won / Closed Lost) |
| `LogActivityForOpportunityAction` | Log Activity For Opportunity | opportunityId *(required)*, subject, description |
| `CreateTaskForOpportunityAction` | Create Task For Opportunity | opportunityId *(required)*, subject, dueDate, priority |

### Accounts Domain (6 actions)

| Class | Label | Key Inputs |
|-------|-------|------------|
| `SearchAccountsAction` | Search Accounts | searchTerm, industry, ownerId |
| `GetRelatedContactsAction` | Get Related Contacts | accountId *(required)* |
| `UpdateAccountAction` | Update Account | accountId *(required)*, name, industry, annualRevenue, billingCity, … |
| `AddContactToAccountAction` | Add Contact To Account | accountId *(required)*, contactLastName *(required)*, email, phone |
| `LogActivityForAccountAction` | Log Activity For Account | accountId *(required)*, subject, description |
| `CreateTaskForAccountAction` | Create Task For Account | accountId *(required)*, subject, dueDate, priority |

## How It Works in Agentforce Builder

The agent uses **Next-Gen Authoring (NGA)** format — a YAML-based agent script stored as a bundle version in Salesforce. Each action is registered as an `apex` type action pointing to the class via `target: "apex://ClassName"`.

The bundle version is patched via the Salesforce NGA API:
```
PATCH /services/data/v67.0/nextgen-authoring/bundle-versions/{bundleVersionId}
```

**Key NGA rule**: Custom Apex actions require only `target: "apex://ClassName"`. Do NOT include a `source:` field — that is only valid for standard `GenAiFunctionDefinition` actions. Including `source:` on a custom Apex action causes "Failed to find source action" validation errors in Agentforce Builder.

## Deployment

### Prerequisites
- Salesforce org with Agentforce enabled
- API version 67.0+

### Deploy Apex Classes
```bash
sf project deploy start --source-dir force-app/main/default/classes --target-org <your-org-alias>
```

### Register Actions in Agentforce Builder
1. Go to **Setup → Agent Studio → Agents**
2. Create or edit your agent
3. Add each action by searching for the class label (e.g. "Search Leads")
4. The actions appear automatically once the Apex classes are deployed

## Project Structure

```
crm-review-action-agent/
├── sfdx-project.json
└── force-app/
    └── main/
        └── default/
            └── classes/
                ├── SearchLeadsAction.cls
                ├── SearchLeadsAction.cls-meta.xml
                ├── UpdateLeadAction.cls
                ├── ... (17 classes total)
```
