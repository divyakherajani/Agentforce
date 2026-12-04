# Data Cloud: data model objects (DMOs) in the agentforce org

**Org:** agentforce · **Checked:** 2026-12-04 via the Salesforce CLI (`sf sobject list` / `sf sobject describe`)

## State of the org

| Item | Count | Notes |
|---|---|---|
| Data model objects (`__dlm`) | 22 | Standard Salesforce DMOs (`ssot__` prefix) plus one currency table |
| Data lake objects (`__dll`) | 0 | No data streams yet, so nothing has been ingested |

Flow of data in Data Cloud: **Source → Data Stream → DLO (raw) → mapping → DMO (standard shape) → identity resolution → unified profile**.

## Screenshots

Add these to [`docs/screenshots/`](screenshots/) (App Launcher → Data Cloud):

| File | Screen |
|---|---|
| `01-data-lake-objects.png` | **Data Lake Objects** tab (empty list) |
| `02-data-model.png` | **Data Model** tab, list of DMOs |
| `03-individual-dmo.png` | Data Model → **Individual**, fields and relationships |
| `04-contact-point-email-dmo.png` | Data Model → **Contact Point Email**, fields and relationships |
| `05-data-explorer.png` | **Data Explorer** with the Individual DMO selected |

## Five key standard DMOs

| DMO | API name | Primary key | Key fields | Links to |
|---|---|---|---|---|
| **Individual** | `ssot__Individual__dlm` | `ssot__Id__c` | First Name, Last Name, Birth Date | Account via `ssot__PrimaryAccountId__c` |
| **Contact Point Email** | `ssot__ContactPointEmail__dlm` | `ssot__Id__c` | Email Address | Individual via `ssot__PartyId__c` |
| **Contact Point Phone** | `ssot__ContactPointPhone__dlm` | `ssot__Id__c` | Telephone Number, Formatted E164 Phone Number | Individual via `ssot__PartyId__c` |
| **Contact Point Address** | `ssot__ContactPointAddress__dlm` | `ssot__Id__c` | City Name, Postal Code Text, Country | Individual via `ssot__PartyId__c` |
| **Account** | `ssot__Account__dlm` | `ssot__Id__c` | Account Name, Account Type | Parent account via `ssot__ParentAccountId__c` |

Every DMO also carries `ssot__DataSourceId__c` and `ssot__DataSourceObjectId__c`, recording which source and stream each row came from.

**Why Individual and Contact Point Email are separate:** Individual is *who* the person is, and Contact Point Email is *how to reach them*. A person can have many emails. Identity resolution matches people across sources on shared contact points, for example the same email in CRM and in a web sign-up, to build one unified profile.

## All 22 DMOs in the org

| # | Label | API name | Fields | Links |
|---|---|---|---|---|
| 1 | Account | `ssot__Account__dlm` | 39 | Parent Account |
| 2 | Account Contact | `ssot__AccountContact__dlm` | 44 | Account, Individual |
| 3 | Bulk Email Message | `ssot__BulkEmailMessage__dlm` | 20 | none |
| 4 | Business Period | `ssot__BusinessPeriod__dlm` | 10 | none |
| 5 | Campaign | `ssot__Campaign__dlm` | 18 | none |
| 6 | Category | `ssot__Category__dlm` | 9 | none |
| 7 | Contact Point Address | `ssot__ContactPointAddress__dlm` | 23 | Party (Individual) |
| 8 | Contact Point Email | `ssot__ContactPointEmail__dlm` | 14 | Party (Individual) |
| 9 | Contact Point Phone | `ssot__ContactPointPhone__dlm` | 15 | Party (Individual) |
| 10 | Digital Content | `ssot__DigitalContent__dlm` | 7 | none |
| 11 | Engagement Channel Type | `ssot__EngagementChannelType__dlm` | 8 | none |
| 12 | Financial Customer | `ssot__FinancialCustomer__dlm` | 9 | Account |
| 13 | Individual | `ssot__Individual__dlm` | 24 | Party, Primary Account |
| 14 | Market Segment | `ssot__MarketSegment__dlm` | 14 | none |
| 15 | Operating Hours | `ssot__OperatingHours__dlm` | 23 | none |
| 16 | Opportunity Contact | `ssot__OpportunityContact__dlm` | 11 | none |
| 17 | Party | `ssot__Party__dlm` | 9 | Individual |
| 18 | Price Book | `ssot__PriceBook__dlm` | 12 | none |
| 19 | Price Book Entry | `ssot__PriceBookEntry__dlm` | 20 | none |
| 20 | Product Category | `ssot__ProductCategory__dlm` | 15 | none |
| 21 | Promotion | `ssot__Promotion__dlm` | 19 | none |
| 22 | Static Currency Rates Home | `StaticCurrencyRates_Home__dlm` | 10 | none |

Naming: `ssot__` = standard Salesforce DMO, `__dlm` = data model object, `__dll` = data lake object. `KQ_` fields are key-qualifier fields that Data Cloud adds for identity resolution.
