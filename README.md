# Salesforce AI & Agentforce Portfolio

A collection of AI-powered Salesforce projects built on Agentforce, Apex, LWC, and Data Cloud.

## Projects

| Project | Description | Stack |
|---------|-------------|-------|
| [AI Sales Assistant](./ai-sales-assistant) | LWC dashboard with Apex risk scoring and AI recommendations for sales reps | Apex, LWC, Platform Events, Batch Jobs |
| [CRM Review & Action Agent](./crm-review-action-agent) | 3-subagent Agentforce for Leads, Opportunities, and Accounts with 17 custom Apex actions | Agentforce NGA, Apex @InvocableMethod |
| [Service 360](./service-360) | Agentforce agent on Experience Site querying Data Cloud DMOs fed live from Snowflake | Data Cloud, Snowflake, Agentforce, Experience Site |

## Architecture Highlights

- **Agentforce NGA (Next-Gen Authoring)**: Multi-subagent orchestration with custom Apex actions
- **Data Cloud DMOs**: Live Snowflake data surfaced via Data Lake Model Objects
- **@InvocableMethod pattern**: Apex as callable tools for Agentforce agents
- **Platform Events**: Real-time risk notifications in the AI Sales Assistant

## Org
Deployed on Salesforce Developer Edition: `storm-4ebc922d099da7.my.salesforce.com`
