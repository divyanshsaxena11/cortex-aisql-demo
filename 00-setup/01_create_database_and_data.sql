/*=============================================================================
  CORTEX AI SQL DEMO — SETUP SCRIPT
  Creates database, schema, warehouse, and loads synthetic enterprise data.
=============================================================================*/

-- Use ACCOUNTADMIN for setup (or a role with CREATE DATABASE privilege)
USE ROLE ACCOUNTADMIN;

-- Create dedicated database and schema
CREATE OR REPLACE DATABASE CORTEX_AISQL_DEMO;
CREATE OR REPLACE SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;

-- Create a small warehouse for the demo
CREATE OR REPLACE WAREHOUSE CORTEX_DEMO_WH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE;

USE WAREHOUSE CORTEX_DEMO_WH;
USE SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;

-- Grant CORTEX_USER to current role (if not already granted)
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE ACCOUNTADMIN;

/*-----------------------------------------------------------------------------
  TABLE 1: SUPPORT_TICKETS
  Simulates a customer support system with varied ticket types and urgency.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE TABLE SUPPORT_TICKETS (
    TICKET_ID       INT,
    CUSTOMER_NAME   VARCHAR(100),
    CUSTOMER_EMAIL  VARCHAR(150),
    CUSTOMER_PHONE  VARCHAR(20),
    TICKET_TEXT     VARCHAR(2000),
    PRODUCT         VARCHAR(100),
    CREATED_AT      TIMESTAMP_NTZ
);

INSERT INTO SUPPORT_TICKETS VALUES
(1001, 'Sarah Johnson', 'sarah.johnson@email.com', '555-0101',
 'I am extremely frustrated! I was charged $249.99 twice on my credit card ending in 4532 for order #ORD-78234. This happened on March 15, 2024. I need an immediate refund or I will dispute with my bank. This is unacceptable service.',
 'CloudSync Pro', '2024-03-16 09:15:00'),

(1002, 'Michael Chen', 'mchen@techcorp.io', '555-0102',
 'Hi, I wanted to let you know that the new dashboard feature is amazing! The real-time analytics update on Feb 20 has saved our team at TechCorp about 3 hours per week. Great work by your dev team.',
 'CloudSync Pro', '2024-02-21 14:30:00'),

(1003, 'Emma Williams', 'emma.w@outlook.com', '555-0103',
 'My account has been locked for 48 hours now. I have tried resetting my password 5 times using the email emma.w@outlook.com but never receive the reset link. My employee ID is EMP-45621. I cannot access critical reports for a board meeting tomorrow. Please escalate immediately.',
 'DataVault Enterprise', '2024-03-18 07:45:00'),

(1004, 'James Rodriguez', 'j.rodriguez@martinez-llc.com', '555-0104',
 'The API integration documentation seems outdated. Section 3.2 references endpoints that return 404 errors. Specifically, the /v2/analytics/export endpoint documented on page 12 no longer works. Could you update the docs? Not urgent but would be helpful.',
 'CloudSync Pro', '2024-03-10 11:20:00'),

(1005, 'Priya Patel', 'priya.p@globalfinance.com', '555-0105',
 'URGENT: Our entire organization of 500+ users lost access to the platform at 6:00 AM EST today (March 19). We are a financial services company and regulatory reporting deadlines are in 2 hours. Account ID: ACC-99012. Please treat this as P1 severity.',
 'DataVault Enterprise', '2024-03-19 06:15:00'),

(1006, 'David Kim', 'dkim@startup.io', '555-0106',
 'Just finished onboarding and the setup wizard was smooth. Took about 20 minutes to configure SSO for our team of 12. The only minor issue was the timezone selector defaulting to UTC instead of detecting our local timezone. Overall great experience.',
 'CloudSync Pro', '2024-03-05 16:00:00'),

(1007, 'Lisa Thompson', 'lisa.t@healthcareinc.org', '555-0107',
 'We need to discuss HIPAA compliance for storing patient data. Our compliance officer Dr. Robert Martinez (robert.m@healthcareinc.org) requires a BAA agreement before we can proceed with the enterprise deployment. Budget approved for $150,000 annual license. Please connect us with your legal team.',
 'DataVault Enterprise', '2024-03-12 10:30:00'),

(1008, 'Ahmed Hassan', 'a.hassan@logistics.ae', '555-0108',
 'The shipment tracking module is showing incorrect delivery estimates. Order #SHP-2024-0891 was supposed to arrive in Dubai on March 10 but the system still shows it as "in transit" from the Newark warehouse. My tracking number is TRK-8827364. Customer is threatening to cancel their $50,000 contract.',
 'LogiTrack Suite', '2024-03-14 08:00:00'),

(1009, 'Catherine Dubois', 'c.dubois@frenchretail.fr', '555-0109',
 'Bonjour, I would like to request a feature for multi-currency support in the invoicing module. We operate in EUR, GBP, and CHF. Currently we have to manually convert amounts. This affects about 200 invoices per month. Reference: Feature Request FR-2024-112.',
 'CloudSync Pro', '2024-03-08 09:45:00'),

(1010, 'Robert Blake', 'r.blake@energy.com', '555-0110',
 'Everything is working fine. Just checking in after the March 1st maintenance window. All 15 of our dashboards loaded correctly and the data pipeline completed its overnight run in 3.2 hours (down from 4.5 hours before the update). Good job.',
 'DataVault Enterprise', '2024-03-02 08:00:00'),

(1011, 'Yuki Tanaka', 'y.tanaka@jptech.co.jp', '555-0111',
 'We are experiencing severe performance degradation. Query response times have increased from 200ms to 8 seconds since your platform update on March 17. This is affecting 1,200 concurrent users on our production environment. Our SLA guarantees sub-second responses. We may need to invoke the SLA penalty clause if this is not resolved within 4 hours.',
 'DataVault Enterprise', '2024-03-17 22:00:00'),

(1012, 'Maria Santos', 'm.santos@retailbrazil.com.br', '555-0112',
 'Hello, I would like to upgrade our plan from Professional to Enterprise. We currently have 50 users and want to expand to 200. Can you send a quote to our procurement team at procurement@retailbrazil.com.br? Our current annual spend is $75,000 and budget for next year is $200,000.',
 'CloudSync Pro', '2024-03-20 13:15:00'),

(1013, 'Tom Anderson', 'tanderson@lawfirm.com', '555-0113',
 'The data export feature exported corrupted CSV files three times this week. Each file was approximately 2GB. We need this data for a court case filing due April 1st. Case reference: CASE-2024-LF-0923. If we cannot get clean exports by March 25, we will need to terminate our contract and seek damages.',
 'DataVault Enterprise', '2024-03-20 15:30:00'),

(1014, 'Sophie Martin', 'smartin@edu.ac.uk', '555-0114',
 'Quick question: does the academic license cover student access? We have 5,000 students and 300 faculty. Currently using the trial version which expires April 15. University purchase order #PO-2024-EDU-445 has been submitted for £45,000.',
 'CloudSync Pro', '2024-03-11 12:00:00'),

(1015, 'Alex Novak', 'a.novak@cybersec.cz', '555-0115',
 'Security vulnerability report: We discovered a potential XSS vulnerability in the comment field of the project management module (version 4.2.1). Steps to reproduce: 1) Navigate to /projects/comments 2) Enter <script>alert("test")</script> 3) Save and reload. This is a responsible disclosure — please acknowledge within 24 hours per your security policy.',
 'CloudSync Pro', '2024-03-19 11:00:00');


/*-----------------------------------------------------------------------------
  TABLE 2: PRODUCT_REVIEWS
  Multilingual product reviews from various markets.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE TABLE PRODUCT_REVIEWS (
    REVIEW_ID     INT,
    PRODUCT_NAME  VARCHAR(100),
    REVIEW_TEXT   VARCHAR(2000),
    LANGUAGE      VARCHAR(10),
    RATING        INT,
    REVIEWER_NAME VARCHAR(100),
    REVIEW_DATE   DATE
);

INSERT INTO PRODUCT_REVIEWS VALUES
(2001, 'CloudSync Pro', 'Absolutely love this product. The real-time sync across all devices is seamless. Setup took 5 minutes and our team of 30 was productive immediately. Best investment we made this quarter.', 'EN', 5, 'TechReviewer42', '2024-03-01'),

(2002, 'CloudSync Pro', 'El producto es bueno pero la documentación en español es muy limitada. Necesitamos más recursos para nuestro equipo hispanohablante. La interfaz es intuitiva pero los mensajes de error solo aparecen en inglés.', 'ES', 3, 'CarlosM_Dev', '2024-03-05'),

(2003, 'DataVault Enterprise', 'Excellent solution pour la gestion des données sensibles. La conformité RGPD est native et le chiffrement au repos nous donne confiance. Seul bémol: le prix est élevé pour les PME. Nous payons 2000€ par mois pour 50 utilisateurs.', 'FR', 4, 'Pierre_DataOfficer', '2024-03-08'),

(2004, 'CloudSync Pro', 'Die Performance hat sich seit dem letzten Update deutlich verschlechtert. Synchronisation dauert jetzt 3-4 Minuten statt Sekunden. Der Kundenservice war hilfreich aber das Problem besteht seit 2 Wochen. Frustrating für unser 100-Personen-Team.', 'DE', 2, 'MuellerIT', '2024-03-12'),

(2005, 'LogiTrack Suite', 'Game changer for our supply chain. Reduced delivery prediction errors by 40%. The AI-powered routing saved us $2M in the first quarter alone. Integration with SAP was smoother than expected.', 'EN', 5, 'SupplyChainPro', '2024-03-03'),

(2006, 'DataVault Enterprise', 'このプラットフォームは日本市場のコンプライアンス要件を完全にサポートしています。個人情報保護法への対応も万全で、監査レポートの自動生成機能は非常に便利です。ただし、日本語UIの一部に翻訳の問題があります。', 'JA', 4, 'Tanaka_Compliance', '2024-03-10'),

(2007, 'CloudSync Pro', 'Decent product but overpriced for what it offers. The basic tier lacks essential features like audit logging and custom roles. Had to upgrade to Enterprise just for SSO which should be standard. $99/user/month is steep.', 'EN', 2, 'BudgetBuyer', '2024-03-15'),

(2008, 'LogiTrack Suite', 'La solución de tracking en tiempo real es impresionante. Nuestros clientes ahora pueden ver exactamente dónde están sus paquetes. Reducimos las llamadas al centro de atención en un 60%. Muy recomendable para empresas de logística medianas.', 'ES', 5, 'LogisticaLatam', '2024-03-07'),

(2009, 'DataVault Enterprise', 'After 6 months of use, I can say this is the most robust data governance platform we have tested. The automated data lineage tracking alone justified the cost. However, the learning curve is steep — plan for 2-3 weeks of onboarding per team member.', 'EN', 4, 'DataGovExpert', '2024-03-18'),

(2010, 'CloudSync Pro', 'Le support technique est excellent. Chaque fois que nous avons eu un problème, la réponse était rapide et professionnelle. Le produit lui-même est solide mais manque de fonctionnalités avancées de reporting. Nous utilisons un outil tiers pour les tableaux de bord.', 'FR', 3, 'JeanCloud', '2024-03-14'),

(2011, 'LogiTrack Suite', 'Terrible experience. The system went down twice during Black Friday, costing us an estimated $500K in missed deliveries. Their SLA promises 99.9% uptime but we measured 97.2% over Q4. Currently in discussions with legal about contract terms.', 'EN', 1, 'FrustratedOps', '2024-03-20'),

(2012, 'DataVault Enterprise', 'Hervorragende Datensicherheitsfunktionen. Die automatische Klassifizierung sensibler Daten spart unserem Compliance-Team Stunden pro Woche. Integration mit Azure AD funktioniert einwandfrei. Klare Empfehlung für regulierte Branchen.', 'DE', 5, 'DatenschutzProfi', '2024-03-09'),

(2013, 'CloudSync Pro', 'The mobile app needs serious work. Crashes frequently on Android 14, cannot preview documents larger than 10MB, and the offline mode loses changes when reconnecting. Desktop version is solid though — 5 stars for that alone.', 'EN', 2, 'MobileFirst_Dev', '2024-03-16'),

(2014, 'LogiTrack Suite', 'Bon produit pour le suivi des expéditions internationales. La gestion des douanes est automatisée et nous avons réduit les retards de dédouanement de 5 jours à 1 jour. Interface utilisateur claire mais rapports personnalisés limités.', 'FR', 4, 'TransportEurope', '2024-03-11'),

(2015, 'DataVault Enterprise', 'Producto sólido para gobernanza de datos. La función de catálogo de datos nos permite encontrar información en segundos. Sin embargo, la API es lenta cuando se consultan más de 10,000 registros. Necesitan mejorar el rendimiento del endpoint de búsqueda.', 'ES', 3, 'GobernanzaData', '2024-03-13'),

(2016, 'CloudSync Pro', 'Perfect for distributed teams. We have 200 people across 12 timezones and CloudSync keeps everyone in sync. The conflict resolution is intelligent — it has never lost any of our data. Worth every penny.', 'EN', 5, 'RemoteTeamLead', '2024-03-19'),

(2017, 'LogiTrack Suite', '配送予測の精度が素晴らしい。AIによるルート最適化で配送コストを25%削減できました。ただし、日本の配送業者との連携にはカスタム開発が必要でした。APIドキュメントの改善を期待します。', 'JA', 4, 'DeliveryTech_JP', '2024-03-17'),

(2018, 'DataVault Enterprise', 'We migrated from a competitor and the import process was painful. Took 3 weeks instead of the promised 3 days. Once set up, the platform is excellent. Automated compliance reporting saves us $100K/year in audit costs. Grudging 4 stars.', 'EN', 4, 'MigrationSurvivor', '2024-03-06'),

(2019, 'CloudSync Pro', 'Einfache Integration mit bestehenden Tools. Die Slack- und Teams-Benachrichtigungen funktionieren perfekt. Wir nutzen CloudSync für unser 50-köpfiges Entwicklerteam und die Zufriedenheit ist hoch. Preis-Leistung ist angemessen.', 'DE', 4, 'DevTeamLead_DE', '2024-03-04'),

(2020, 'LogiTrack Suite', 'La predicción de demanda utilizando machine learning ha transformado nuestra planificación de inventario. Reducimos el exceso de stock en un 35% y las roturas de stock en un 50%. ROI positivo en solo 3 meses de uso.', 'ES', 5, 'InventarioSmart', '2024-03-21');


/*-----------------------------------------------------------------------------
  TABLE 3: INTERNAL_COMMS
  Internal company communications (memos, emails) for knowledge base use case.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE TABLE INTERNAL_COMMS (
    COMM_ID     INT,
    SENDER      VARCHAR(100),
    RECIPIENT   VARCHAR(100),
    SUBJECT     VARCHAR(200),
    BODY        VARCHAR(3000),
    SENT_AT     TIMESTAMP_NTZ
);

INSERT INTO INTERNAL_COMMS VALUES
(3001, 'VP Engineering', 'All Engineering', 'Platform Architecture Migration Plan',
 'Team, after extensive evaluation, we have decided to migrate our monolithic architecture to microservices over the next 18 months. Phase 1 (Q2 2024) will decompose the authentication module. Phase 2 (Q3 2024) tackles the billing service. Phase 3 (Q4 2024) addresses the data processing pipeline. Each service will be containerized using Kubernetes on AWS EKS. We expect 40% improvement in deployment frequency and 60% reduction in mean-time-to-recovery. Budget allocated: $2.5M. Hiring 8 additional SREs.',
 '2024-03-01 10:00:00'),

(3002, 'CISO', 'All Staff', 'Mandatory Security Training — Due by March 31',
 'All employees must complete the annual cybersecurity awareness training by March 31, 2024. This year the training covers: 1) Phishing identification and reporting, 2) Password hygiene and MFA best practices, 3) Data classification and handling procedures, 4) Incident reporting protocols. Training is available on the LMS portal. Non-completion will result in temporary access suspension effective April 1. Contact security@company.com with questions.',
 '2024-03-04 08:30:00'),

(3003, 'Head of Product', 'Product & Engineering', 'Q2 2024 Product Roadmap Priorities',
 'Based on customer feedback and market analysis, our Q2 priorities are: 1) Multi-language support (target: 8 languages including Japanese and Korean), 2) Advanced analytics dashboard with customizable widgets, 3) SOC2 Type II certification completion, 4) Mobile app performance overhaul (target: 50% faster load times), 5) AI-powered ticket routing for support team. We are deprioritizing the social media integration and the marketplace feature. Please update your sprint backlogs accordingly.',
 '2024-03-06 14:00:00'),

(3004, 'CFO', 'Executive Team', 'Q1 2024 Financial Summary',
 'Q1 highlights: ARR grew to $45M (up 32% YoY). Net revenue retention: 118%. Customer acquisition cost decreased by 15% to $12,500. Gross margin: 78%. We closed 45 new enterprise deals (avg deal size $180K). Churn rate: 3.2% (down from 4.1% in Q4 2023). Cash position: $28M. Burn rate: $3.2M/month. Runway: 8.75 months at current burn. Board has approved Series C fundraise targeting $50M at $400M pre-money valuation.',
 '2024-03-15 09:00:00'),

(3005, 'VP Customer Success', 'Support & Success Teams', 'New Escalation Policy — Effective Immediately',
 'Due to increased ticket volume (up 45% MoM), we are implementing a new escalation policy: P1 (system down, 500+ users affected) — respond in 15 minutes, resolve in 4 hours. P2 (major feature broken, workaround unavailable) — respond in 1 hour, resolve in 8 hours. P3 (feature degraded, workaround available) — respond in 4 hours, resolve in 48 hours. P4 (minor issue, cosmetic) — respond in 24 hours, resolve in 5 business days. All P1s require immediate Slack notification to #incidents channel.',
 '2024-03-08 11:00:00'),

(3006, 'Director of Data Science', 'Data & ML Team', 'ML Model Performance Review',
 'Sharing monthly model performance metrics: 1) Demand forecasting model: MAPE improved from 12% to 8.5% after retraining with Q4 data. 2) Churn prediction: AUC-ROC at 0.89, precision 0.82, recall 0.76. Identified 340 at-risk accounts this month. 3) Ticket routing classifier: accuracy 94.2%, handling 3,000 tickets/day. 4) Price optimization: A/B test shows 7% revenue uplift in treatment group. Recommendation: productionize the price optimization model in April.',
 '2024-03-12 16:30:00'),

(3007, 'Head of HR', 'All Managers', 'Performance Review Cycle — April 2024',
 'Annual performance review cycle begins April 1. Timeline: Self-assessments due April 7. Manager reviews due April 14. Calibration sessions April 15-18. Employee discussions April 22-30. This year we are introducing a new competency framework with 5 levels. Compensation adjustments (merit + equity refresh) will be communicated by May 15. Budget for merit increases: 4% of total compensation pool. Promotion nominations require VP-level sponsorship.',
 '2024-03-18 09:30:00'),

(3008, 'VP Engineering', 'Platform Team', 'Post-Mortem: March 17 Production Incident',
 'Root cause analysis for the 4-hour outage on March 17: A database migration script (ticket DB-2024-445) was executed without the required read replica failover. This caused connection pool exhaustion affecting all services. Contributing factors: 1) Migration was scheduled during peak hours (violation of change policy), 2) Runbook was outdated, 3) Monitoring alert threshold was too high (triggered at 95% pool utilization instead of 80%). Action items: Update change policy to require off-peak execution, refresh all runbooks by March 31, lower alert thresholds.',
 '2024-03-18 15:00:00'),

(3009, 'CTO', 'Engineering Leadership', 'AI Strategy Update',
 'We are accelerating our AI integration strategy. Key decisions: 1) Adopt Snowflake Cortex AI functions for all text analytics (replacing our custom NLP pipeline). Expected savings: $400K/year in infrastructure + 2 FTE equivalent. 2) Build internal chatbot using Cortex Agents with our documentation as context. 3) Implement AI-powered code review for the CI/CD pipeline. 4) Explore computer vision for document processing in the logistics product. R&D budget for AI initiatives in 2024: $1.8M.',
 '2024-03-20 10:00:00'),

(3010, 'VP Sales', 'Sales & Marketing', 'Enterprise Pipeline Update',
 'Pipeline update for Q2: Total pipeline value $12.5M across 85 opportunities. Key deals: 1) MegaBank ($800K, 70% probability, decision in April), 2) GlobalHealth ($500K, 50% probability, awaiting security review), 3) TechGiant ($1.2M, 30% probability, competitive with Databricks). Win rate last quarter: 28%. Average sales cycle: 67 days. We need to improve demo-to-proposal conversion (currently 45%, target 60%). New SDR hiring: 5 positions approved, start dates in April.',
 '2024-03-21 08:00:00');


-- Verify data loaded
SELECT 'SUPPORT_TICKETS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM SUPPORT_TICKETS
UNION ALL
SELECT 'PRODUCT_REVIEWS', COUNT(*) FROM PRODUCT_REVIEWS
UNION ALL
SELECT 'INTERNAL_COMMS', COUNT(*) FROM INTERNAL_COMMS;
