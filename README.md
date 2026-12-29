# SFPro — Salesforce AI & Agentforce Portfolio

Production Salesforce AI projects: Agentforce agents, Data Cloud integrations, and Apex-backed tooling built and deployed to a live Salesforce org.

[![Salesforce](https://img.shields.io/badge/Salesforce-API_v67-00A1E0?style=flat&logo=salesforce)](https://developer.salesforce.com)
[![Agentforce](https://img.shields.io/badge/Agentforce-NGA-00A1E0?style=flat&logo=salesforce)](https://www.salesforce.com/agentforce/)
[![Data Cloud](https://img.shields.io/badge/Data_Cloud-Snowflake-29B5E8?style=flat&logo=snowflake&logoColor=white)](https://www.salesforce.com/data/)

---

## Projects

### Code-Backed Projects (deployable Apex + metadata)

| Project | What it does | Docs |
|---------|-------------|------|
| [AI Sales Assistant](./ai-sales-assistant) | LWC dashboard with AI risk scoring (0–100), nightly batch recalculation, platform event alerts for high-risk deals, and AI-generated summaries per opportunity | [README](./ai-sales-assistant/README.md) |
| [CRM Review & Action Agent](./crm-review-action-agent) | Multi-subagent Agentforce in NGA format — 3 domain agents (Leads, Opportunities, Accounts) each backed by custom `@InvocableMethod` Apex actions | [README](./crm-review-action-agent/README.md) |
| [Service 360](./service-360) | Customer-facing Agentforce chat on an Experience Site — pulls live ticket status, ARR, and activity history from Snowflake via 3 Data Cloud DMOs | [README](./service-360/README.md) |

### Agentforce Configuration Projects (agent definitions, no custom Apex)

| Project | What it does |
|---------|-------------|
| SDR Agent | Outbound prospecting agent with ECI email tracking — surfaces warm leads based on engagement signals |
| Slack Integration Agent | Agentforce wired to Slack — CRM updates and deal alerts without leaving Slack |
| Appointment Scheduler Agent | Natural-language scheduling using Field Service actions |
| Agentic Era | Early Agentforce prototype; foundation for all subsequent agent work |

### Enterprise Security & Identity

| Project | What it does |
|---------|-------------|
| MFA & SSO Platform | Production MFA/SSO rollouts for enterprise Salesforce customers — full implementation detail below |

---

## Enterprise MFA & SSO Platform

Designed and deployed MFA and SSO solutions for multiple Salesforce enterprise customers. The work spans identity federation, protocol-level JWT attribute enforcement, non-human auth, network controls, and API compatibility — all tested on lower environments before production enforcement.

### SSO Federation

Configured SAML 2.0 federation with **Okta** and **Microsoft Entra ID** (formerly Azure AD) as Identity Providers (IdPs) connected to Salesforce as the Service Provider (SP). Both flows tested end-to-end in sandbox and partial-production environments before full enforcement.

### AMR & ACR Attribute Enforcement

The most technically demanding part of the implementation. These two JWT/SAML claims control *what* authenticated vs *how well* it was authenticated:

- **AMR (Authentication Methods References — RFC 8176):** A JWT claim listing which authentication methods were satisfied during the session. Example values: `["pwd", "mfa"]` (password + second factor), `["swk"]` (software key). Used to verify the token actually reflects MFA completion — not just a password login that skipped the second factor.

- **ACR (Authentication Context Class Reference):** A SAML/OIDC attribute asserting the assurance level of the authentication event. Example: `urn:oasis:names:tc:SAML:2.0:ac:classes:PhysicalMultiFactor`. Configured on the Salesforce SP side to reject tokens that don't meet the minimum context class — ensuring weaker auth contexts can't satisfy a high-assurance policy.

Both attributes validated in sandbox, then enforced progressively in production.

### Mobile MFA

Configured Salesforce Authenticator for mobile users on the Salesforce Mobile App. Handled device trust, push notification approval flows, and fallback to TOTP for environments where push delivery is unreliable.

### Service Account TOTP Automation

Standard interactive MFA cannot be used for non-human integrations (CI pipelines, middleware, scheduled jobs). Implemented Salesforce's [automated TOTP pattern](https://help.salesforce.com/s/articleView?id=xcloud.mfa_automation_totp.htm&type=5) for service accounts — TOTP secrets managed programmatically, tokens generated at runtime for API authentication.

### API Version Compatibility

Audited and updated API calls across customer orgs during Salesforce major releases to confirm compatibility with the latest API versions. Identified deprecated endpoints and coordinated upgrades before version retirement.

### Network Controls — IP Allowlisting

Implemented IP allowlisting at the DNS service level for Salesforce org access — restricting login to trusted network ranges. Configured trusted IP ranges in Salesforce org settings and coordinated with DNS providers to enforce network-layer controls alongside IdP-layer controls.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     Salesforce Org                              │
│                                                                 │
│  ┌──────────────┐    ┌────────────────────┐    ┌─────────────┐ │
│  │  Agentforce  │    │   Apex Classes     │    │   LWC       │ │
│  │  NGA Agent   │───►│  @InvocableMethod  │    │  Dashboard  │ │
│  │  (3 topics)  │    │  (17 actions)      │    │  Components │ │
│  └──────────────┘    └────────────────────┘    └─────────────┘ │
│                                                                 │
│  ┌──────────────┐    ┌────────────────────┐    ┌─────────────┐ │
│  │ Data Cloud   │◄───│    Snowflake        │    │ Experience  │ │
│  │    DMOs      │    │  (External Data)   │    │    Site     │ │
│  │ SF_Ticket_   │    │                    │    │  (Chat UI)  │ │
│  │ SF_Customer_ │    └────────────────────┘    └─────────────┘ │
│  │ SF_Activity_ │                                               │
│  └──────────────┘                                               │
└─────────────────────────────────────────────────────────────────┘
```

---

## Key Technical Patterns

**`@InvocableMethod` as Agentforce Actions**
Every agent action is a plain Apex class with `@InvocableMethod`. No Flow wrappers. The agent calls them directly via `target: "apex://ClassName"` in the NGA bundle.

**Data Cloud DMO Queries**
Service 360 queries `SF_Ticket_Status__dlm`, `SF_Customer_360__dlm`, and `SF_Activity_History__dlm` — Data Lake Model Objects synced from Snowflake via Data Cloud Data Streams.

**NGA Bundle (CRM Agent)**
The CRM agent uses Agentforce's Next-Gen Authoring format — a YAML DSL managed via the `/nextgen-authoring/bundle-versions` REST API. All 17 custom actions use `target: "apex://"` only (no `source:` field).

**Platform Events (AI Sales Assistant)**
`Risk_Alert__e` fires when `OpportunityRiskBatch` scores a deal above the high-risk threshold, triggering async notifications via `NotificationQueueable`.

---

## Deploy

Each project has its own `sfdx-project.json`. Deploy individually:

```bash
# AI Sales Assistant
cd ai-sales-assistant
sf project deploy start --source-dir force-app

# CRM Review & Action Agent (Apex actions only — agent config is in Agentforce Builder)
cd crm-review-action-agent
sf project deploy start --source-dir force-app

# Service 360
cd service-360
sf project deploy start --source-dir force-app
```

**Prerequisites:** Salesforce CLI (`sf`) · Developer Edition or Sandbox org · Agentforce enabled

---

## Repo Structure

```
SFPro/
├── ai-sales-assistant/          # LWC + Apex risk scoring dashboard
│   ├── force-app/main/default/
│   │   ├── classes/             # 10 Apex classes (batch, queueable, service, controller)
│   │   ├── lwc/                 # 7 LWC components
│   │   ├── objects/             # Custom fields on Opportunity + Risk_Alert__e event
│   │   └── permissionsets/      # AI_Sales_Assistant_User
│   └── README.md
├── crm-review-action-agent/     # 17 @InvocableMethod Apex action classes
│   ├── force-app/main/default/classes/
│   └── README.md
├── service-360/                 # Data Cloud query Apex + agent
│   ├── force-app/main/default/classes/
│   └── README.md
└── README.md                    # This file
```
1. Successfully implemented Agentforce SDR and generated prompt templates
2. Implemented the Sales coach
3. Participated in the release cycle and identified various bugs and created known issues which came part of the SF release.
4. Will be highlighting all the known issues I have created as part of Spring 25.
5. Developed prompt template agents using Flows. This will help in auto translating a filed from a different language to english in another field
6. Implmeneted the ECI functionality with SDR where it will automatically track all the mails coming to and fro of a lead and land them in activity.
7. First contact for many of the Agentforce Solutions.
8. Implemented many innovative ideas on salesforce Agentforce implementations.



