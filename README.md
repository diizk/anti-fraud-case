# Software Engineer Test

This document presents the resolution of the proposed challenge, containing the answers for the first and second topic.

# Understand the Industry

## 1. Money Flow and Information Flow in the Acquiring Market and the Role of the Main Players

### Overview of the Acquiring Market

The acquiring market is the set of processes, rules, and companies responsible for enabling electronic payments, especially those made by credit card, debit card, and digital means. It exists to allow a purchase to be authorized, recorded, cleared, and settled, even when buyer and seller use different banks or are in different countries.

This market is fundamental to the functioning of modern commerce, both physical and digital, as it guarantees interoperability, security, and global scale.

#### Main Ecosystem Participants

- **Customer (cardholder)**: individual or legal entity making the payment
- **Merchant (store owner)**: who sells the product or service
- **Acquirer**: company that captures and processes the merchant's transaction
- **Card Scheme (Brand)**: global network that defines rules and connects acquirers and issuers
- **Issuing Bank**: financial institution that issued the customer's card

```mermaid
graph LR
    A[Customer/Cardholder] <--> B[Merchant]
    B <--> C[Acquirer]
    C <--> D[Card Scheme]
    D <--> E[Issuing Bank]

    style A fill:#4A90E2,stroke:#2E5C8A,stroke-width:2px,color:#000
    style B fill:#F5A623,stroke:#C17D11,stroke-width:2px,color:#000
    style C fill:#E94B9C,stroke:#B8357A,stroke-width:2px,color:#000
    style D fill:#9B59B6,stroke:#6C3483,stroke-width:2px,color:#000
    style E fill:#50C878,stroke:#2E8B57,stroke-width:2px,color:#000
```

---

### Information Flow (Transaction Authorization)

The information flow is responsible for deciding whether a purchase can happen or not. It occurs in real-time and involves the exchange of messages between distributed systems.

When a customer tries to pay for a purchase, the transaction data travels through a validation chain until it reaches the issuing bank, which makes the final decision.

#### Information Flow Steps

1. The customer inserts the card, taps their phone, or enters data online
2. The merchant sends the data to the acquirer
3. The acquirer forwards the request to the card scheme
4. The card scheme directs it to the issuing bank
5. The issuing bank analyzes limit, card status, and risk
6. The response (approved or denied) returns through the same path

This entire process typically occurs in **1 to 3 seconds**.

**Everyday Example:**
A Brazilian buys a product on an international website. Even with systems in different countries, authorization happens almost instantaneously.

```mermaid
sequenceDiagram
    participant C as Customer
    participant M as Merchant
    participant A as Acquirer
    participant CS as Card Scheme
    participant IB as Issuing Bank

    C->>M: Payment attempt
    M->>A: Transaction data
    A->>CS: Authorization request
    CS->>IB: Validation request
    IB->>IB: Analyzes limit, status, risk
    IB-->>CS: Response (Approved/Denied)
    CS-->>A: Response
    A-->>M: Response
    M-->>C: Transaction result (1-3 seconds)
```

---

### Money Flow (Financial Settlement)

Unlike the information flow, the money flow does not occur in real-time. After the purchase is authorized, the amount goes through a financial clearing process until it reaches the merchant.

This process involves deadlines, fees, and, in some cases, receivables anticipation.

#### Money Flow Steps

1. The issuing bank charges the customer (cash or installments)
2. The issuer transfers amounts to the card scheme
3. The card scheme transfers to the acquirer
4. The acquirer pays the merchant, deducting fees

#### Average Deadlines Practiced in the Market

| Payment Method | Typical Timeline |
|---------------|------------------|
| Debit | D+0 to D+1 |
| Credit (cash) | D+2 to D+30 |
| Installments | According to installment schedule |

```mermaid
graph LR
    A[Issuing Bank] -->|Charges customer| B[Card Scheme]
    B -->|Transfers funds| C[Acquirer]
    C -->|Pays merchant<br/>minus fees| D[Merchant]

    style A fill:#50C878,stroke:#2E8B57,stroke-width:2px,color:#000
    style B fill:#9B59B6,stroke:#6C3483,stroke-width:2px,color:#000
    style C fill:#E94B9C,stroke:#B8357A,stroke-width:2px,color:#000
    style D fill:#F5A623,stroke:#C17D11,stroke-width:2px,color:#000
```

---

### Role of the Main Players

- **Issuing Bank**: grants credit to the customer and assumes cardholder risk
- **Card Scheme**: defines global standards, dispute rules, and interoperability
- **Acquirer**: processes payments, settles amounts, and manages merchant risk

---

### How CloudWalk Changes This Game?

While the traditional market works with legacy systems (Mainframes) and D+30:

**Verticalization**: CloudWalk acts as both Acquirer and Processor. They built their own "switch" (the software that routes the transaction). This eliminates the cost of paying third parties to process.

**Accelerated Settlement (Smart Settlement)**: Thanks to technological efficiency, InfinitePay popularized the model of paying merchants immediately or in 1 business day (D+0 / D+1) with rates that compete with the traditional D+30 from large banks.

**Blockchain/Ledger**: Internally, CloudWalk uses blockchain concepts and its own stablecoin (BRLC) to move balances between accounts instantly and auditably, ensuring that financial flow matches the speed of information flow.

---

## 2. Difference Between Acquirer, Sub-acquirer, and Payment Gateway and Impact on Flows

### Acquirer

The acquirer is the institution that has a direct connection with card schemes and is responsible for processing and settling payments for merchants.

It assumes financial risks, operates under strict regulatory rules, and typically serves larger companies.

**Practical Example:**
Large retail chains negotiate directly with acquirers like Cielo, Adyen, or Worldline.

```mermaid
graph LR
    M[Merchant] --> A[Acquirer]
    A --> CS[Card Scheme]
    CS --> IB[Issuer]

    style M fill:#F5A623,stroke:#C17D11,stroke-width:2px,color:#000
    style A fill:#E94B9C,stroke:#B8357A,stroke-width:2px,color:#000
    style CS fill:#9B59B6,stroke:#6C3483,stroke-width:2px,color:#000
    style IB fill:#50C878,stroke:#2E8B57,stroke-width:2px,color:#000
```

---

### Sub-acquirer

The sub-acquirer acts as an intermediary between the merchant and the acquirer. Its role is to facilitate access for small and medium businesses to the payment system.

It simplifies registration, offers integrated solutions, and centralizes receivables.

**Everyday Example:**
A small online seller uses a platform that already handles payments and transfers.

#### Impact on Flow

```mermaid
graph LR
    C[Customer] --> M[Merchant]
    M --> SA[Sub-acquirer]
    SA --> A[Acquirer]
    A --> CS[Card Scheme]
    CS --> IB[Issuer]

    style C fill:#4A90E2,stroke:#2E5C8A,stroke-width:2px,color:#000
    style M fill:#F5A623,stroke:#C17D11,stroke-width:2px,color:#000
    style SA fill:#FF6B6B,stroke:#C92A2A,stroke-width:2px,color:#000
    style A fill:#E94B9C,stroke:#B8357A,stroke-width:2px,color:#000
    style CS fill:#9B59B6,stroke:#6C3483,stroke-width:2px,color:#000
    style IB fill:#50C878,stroke:#2E8B57,stroke-width:2px,color:#000
```

---

### Payment Gateway

The payment gateway is a purely technological layer. It does not move money, it only transmits information between systems.

#### Main Functions

- Technical integration
- Transaction routing
- Data tokenization
- Anti-fraud

**International Example:**
Platforms like Stripe or Checkout.com, in certain models, act as gateways.

```mermaid
graph TD
    M[Merchant] -->|Information only| GW[Payment Gateway]
    GW -->|Routes to| A[Acquirer]
    A --> CS[Card Scheme]

    style M fill:#F5A623,stroke:#C17D11,stroke-width:2px,color:#000
    style GW fill:#9B59B6,stroke:#6C3483,stroke-width:2px,color:#000
    style A fill:#E94B9C,stroke:#B8357A,stroke-width:2px,color:#000
    style CS fill:#4A90E2,stroke:#2E5C8A,stroke-width:2px,color:#000
```

---

### Consolidated Comparison

| Criterion | Acquirer | Sub-acquirer | Gateway |
|-----------|----------|--------------|---------|
| Moves money | Yes | Yes | No |
| Connection with card scheme | Direct | Indirect | No |
| Assumes risk | High | Medium | None |
| **Target Audience** | Large Companies | SMBs / Individuals | Developers / E-commerce |
| **Regulatory Complexity** | Very High | High | Low |
| **Example of Revenue** | MDR (%) | MDR (%) + Platform Fee | Fixed per transaction |
| **Cashout Speed** | D+2 to D+30 | D+1 to D+30 | Does not apply |
| **Tech Infrastructure** | Mainframe / Legacy | Hybrid (Cloud + Legacy) | 100% Cloud / API |

#### Everyday Example:

- **Amazon**: Uses direct integration or robust Gateway (low cost, high volume)
- **Instagram Seller**: Uses a Sub-acquirer Payment Link (high cost, high ease)

---

### The InfinitePay (CloudWalk) Differential

#### Where does InfinitePay fit?

CloudWalk is a powerful hybrid case.

**It is an Acquirer**: Has direct Visa/Mastercard license. Doesn't depend on third parties to process. This allows for better profit margins.

**Sub-acquirer Soul in UX**: For the end customer, the experience is as simple as a sub-acquirer (quick registration, intuitive app, all digital).

**Built-in Gateway Technology**: In the e-commerce product (plugins for WooCommerce/VTEX), InfinitePay acts by providing the connection technology.

**CloudWalk Comparison**: While a Gateway charges "X cents per transaction" and an Acquirer charges "MDR (rate)", InfinitePay offers an all-in-one solution.

**Key Point**: By owning the entire stack (from the POS hardware to the Visa connection), CloudWalk removed the "Brazil Cost" of intermediation.

---

## 3. Chargebacks, Cancellations, and Relationship with Fraud in the Acquiring Market

### Cancellation

Cancellation occurs when the merchant itself reverses a transaction before financial settlement.

- Simple process
- Low cost
- No card scheme involvement

**Example:**
Customer cancels the purchase right after completing the order.

---

### Chargeback

Chargeback is a dispute initiated by the customer with the issuing bank after the transaction has already been settled.

In this case, the amount is temporarily returned to the customer while an investigation occurs.

#### Chargeback Flow

```mermaid
sequenceDiagram
    participant C as Customer
    participant IB as Issuing Bank
    participant CS as Card Scheme
    participant A as Acquirer
    participant M as Merchant

    C->>IB: Disputes transaction
    IB->>CS: Chargeback request
    CS->>A: Notification
    A->>M: Chargeback notification
    M->>A: Evidence (or accepts)
    A->>CS: Response
    CS->>IB: Decision
    IB->>C: Final resolution

    Note over C,M: Money flows back temporarily
```

#### Dispute Cycle Flowchart

```mermaid
flowchart LR
    A[Merchant] -->|Sells| B[Acquirer]
    B -->|Debits Merchant| C[Merchant Blacklisted]

    D[Merchant] -->|Proves Delivery| E[Dispute Won]
    E -->|Merchant Keeps Money| F[Store Tries to Prove Short Time]

    G[Chargeback Decision]

    style A fill:#F5A623,stroke:#C17D11,stroke-width:2px,color:#000
    style B fill:#E94B9C,stroke:#B8357A,stroke-width:2px,color:#000
    style C fill:#E74C3C,stroke:#C0392B,stroke-width:2px,color:#000
    style D fill:#F5A623,stroke:#C17D11,stroke-width:2px,color:#000
    style E fill:#27AE60,stroke:#1E8449,stroke-width:2px,color:#000
    style F fill:#4A90E2,stroke:#2E5C8A,stroke-width:2px,color:#000
    style G fill:#9B59B6,stroke:#6C3483,stroke-width:2px,color:#000
```

---

### Main Chargeback Causes

| Cause | Description |
|-------|-------------|
| **Fraud** | Unauthorized card use |
| **Non-recognition** | Customer forgot about the purchase |
| **Commercial Problem** | Product not delivered |

**Consolidated Data**: Fraud is the main cause of chargebacks in e-commerce.

---

### Relationship Between Fraud and Acquiring

High fraud and chargeback rates indicate failures in risk control mechanisms.

**Consequences include:**
- Fines
- Loss of accreditation
- Contract termination

That's why the market invests heavily in machine learning, behavioral analysis, and real-time monitoring.

**E-commerce Brazil**: Fraud attempts in Brazil are around 2% to 3% of online transactions (much higher than the global average).

**1% Rule**: If a merchant has more than 1% chargebacks on their sales, card schemes (Visa/Mastercard) apply severe fines or de-credential the merchant.

**CloudWalk Market Curiosity**

Some companies, like CloudWalk, became known for investing heavily in proprietary artificial intelligence models for fraud prevention, seeking to reduce chargebacks without harming the approval rate of legitimate transactions.

This understanding is fundamental not only for business areas but also for developers who work on building payment infrastructure.

---

### The InfinitePay (CloudWalk) Differential

#### How does CloudWalk handle Fraud while paying in D+0?

While traditional acquirers use simple rules ("If > R$10k, block"), CloudWalk uses neural networks that analyze thousands of variables in milliseconds:

- POS geolocation
- Accelerometer (how the POS is being held)
- Password typing pattern
- Card purchase history across the entire network


```mermaid
flowchart TD
    A[Merchant Attempts Transaction] --> B{CloudWalk AI Analysis}
    B -->|Low Risk| C[D+0 Payment]
    B -->|Medium Risk| D[Additional Verification]
    B -->|High Risk| E[Transaction Denied or D+30]

    D --> F{Pass Verification?}
    F -->|Yes| C
    F -->|No| E

    C --> G[Real-time Monitoring]
    G --> H{Chargeback Detected?}
    H -->|Yes| I[AI Model Retraining]
    H -->|No| J[Transaction Complete]

    style A fill:#4A90E2,stroke:#2E5C8A,stroke-width:2px,color:#000
    style B fill:#E94B9C,stroke:#B8357A,stroke-width:2px,color:#000
    style C fill:#27AE60,stroke:#1E8449,stroke-width:2px,color:#000
    style D fill:#F39C12,stroke:#D68910,stroke-width:2px,color:#000
    style E fill:#E74C3C,stroke:#C0392B,stroke-width:2px,color:#000
    style F fill:#9B59B6,stroke:#6C3483,stroke-width:2px,color:#000
    style G fill:#3498DB,stroke:#21618C,stroke-width:2px,color:#000
    style H fill:#E67E22,stroke:#BA4A00,stroke-width:2px,color:#000
    style I fill:#F5A623,stroke:#C17D11,stroke-width:2px,color:#000
    style J fill:#50C878,stroke:#2E8B57,stroke-width:2px,color:#000
```

---

# Get your hands dirty

## Analysis of the data provided and conclusions (considering that all transactions are made using a mobile device)

## Dataset Snapshot
```
Total Transactions:     3,198
Fraudulent:              391 (12.23%)
Legitimate:            2,807 (87.77%)
```

## Critical Findings

### Transaction Amount Analysis
```
Average Fraud Transaction:      $1,453.07
Average Legit Transaction:        $671.84
Ratio:                              2.16x

Fraudsters target HIGH-VALUE transactions
```

### Repeat Offenders (Most Critical)
```
Users with multiple frauds:        78
Fraud txns from these users:      316 / 391 (80.8%)

80% OF FRAUD comes from REPEAT OFFENDERS
```

### Merchant Risk
```
Total Merchants:                  ~2,800
High-risk merchants (>50% fraud):     96

3.4% of merchants account for disproportionate fraud
```

### Device Intelligence
```
Missing device_id:              830 transactions
Fraud rate (missing device):         8.07%
Fraud rate (with device):           13.68%

Device presence alone is NOT protective
(suggests device spoofing/emulation)

Anomaly: Typically, transactions without device fingerprint identification are riskier. The fact that there is less fraud where there is no ID may indicate that the device's data capture system is failing precisely with legitimate users, or that fraudsters are emulating valid devices to appear real (spoofing).
```

---

## Top Suspicious Patterns

### Rapid Fire Transactions
**Example - User 81152:**
```
Time: 47 minutes
Transactions: 4
Cards used: 2
Fraud rate: 100%
Same device: YES
Same merchant: YES

Multiple transactions + Multiple cards + Same device = FRAUD
```

### Account Draining
**Example - User 5541:**
```
Transactions: 3
Different merchants: 3
Fraud rate: 100%
Pattern: Hit multiple merchants quickly

Compromised account being liquidated
```

### Merchant Compromise
```
96 merchants with >50% fraud rate
Indicates:
  - Payment integration vulnerabilities
  - Merchant collusion
  - Targeted attacks on specific categories

Need merchant-level risk scoring
```

### Merchant Fraud
```
Merchants exhibiting atypical behavior, indicating Affiliate Fraud or Collusion.
Negative Highlight: Merchant ID 1308 processed 15 transactions, and all 15 (100%) resulted in chargebacks, totaling over R$ 34,000.00 in losses.

Other Cases: IDs 44927, 73271 and 75917 also have a 100% dispute rate with high volumes.

Conclusion: These are not real merchants being scammed; they are most likely the scammers themselves "laundering" money from cloned cards. They should be blocked immediately (Kill Switch).
```
---

## Key Metrics to Track

```
Current fraud rate:              12.23%
Target fraud rate (Phase 1):      <8%  (block repeat offenders)
Target fraud rate (Phase 2):      <5%  (add velocity checks)
Target fraud rate (Phase 3):      <2%  (ML model)

Expected Impact:
- Blocking repeat offenders alone → ~80% fraud reduction
- Adding velocity + amount checks → ~90% fraud reduction
- ML model with full data → ~95%+ fraud reduction
```

---

## ROI Calculation

```
Current Fraud Loss (391 frauds × $1,453 avg):   $568,123
Current Fraud Rate:                                12.23%

After Phase 1 (block repeaters - 80% reduction):
  Prevented fraud: $454,498
  Remaining fraud: $113,625
  New fraud rate: ~2.45%

After Phase 2 (velocity checks - 90% reduction):
  Prevented fraud: $511,311
  Remaining fraud: $56,812
  New fraud rate: ~1.22%

After Phase 3 (ML model - 95% reduction):
  Prevented fraud: $539,717
  Remaining fraud: $28,406
  New fraud rate: ~0.61%
```

---

## In addition to the spreadsheet data, I'd look for the following data to try to find patterns of possible frauds

### Core Device Information

* **Device Model and OS Version:** Identifies the hardware and software environment. Anomalies (e.g., outdated or non-standard combinations) can be flagged.
* **Rooted/Jailbroken Status:** Indicates a modified operating system, which is often used to bypass security measures. High-risk factor.
* **Device Age (First Seen Date):** Tracks the history of the device within the ecosystem. Very new devices coupled with suspicious activity can be flagged.
* **SIM Card Information:** Includes IMSI (International Mobile Subscriber Identity) and operator data. Used for cross-validation against IP geolocation.
* **Screen Resolution:** Detection of highly specific or large resolutions that frequently correspond to Android emulators running on PCs.

### Geolocation and Network Indicators

* **GPS Coordinates + IP Geolocation:** Provides location context. Discrepancies between the GPS and IP location (e.g., device registered in Brazil with a Russian IP) are strong fraud indicators.
* **Impossible Travel:** Flags impossible physical travel patterns. Example: A user purchasing in São Paulo at 14:00 and in Rio de Janeiro at 14:10 indicates the use of proxies or multiple compromised accounts/devices.

### Behavioral Biometrics (Biometria Comportamental)

* **Typing Patterns (Human vs. Bot):** Humans have unique, slight variations ("hand tremor") in their typing speed and pressure. Instantaneous data entry, especially for sensitive fields like credit card numbers (suggesting copy/paste or script injection), is a very high-risk signal.
* **Accelerometer/Movement Data (Emulator Detection):** Emulators run on stationary PCs. A device reporting **100% battery at all times** and a **static accelerometer** (never moving) is a near-certain indicator of an emulator used for "click farms" or organized fraud.

### Graph and Connection Analysis (Grafo de Conexões)

* **Device-to-Account Mapping:** Tracks how devices interact with user accounts.
    * *Question:* Has `device_id X` previously logged into `user_id Y`?
* **Card-to-Device/Account Mapping:** Tracks the usage history of payment methods.
    * *Question:* How many different devices has `card Z` been used on?
* **High-Volume Account Hopping:** A single device logging into **50 different accounts** in a single day is a clear indication of organized fraud, account takeover (ATO), or credential stuffing.

### Summary of Key Fraud Patterns

| Fraud Pattern | Data Indicator | Risk Level |
| :--- | :--- | :--- |
| **Emulator/Click Farm** | Static accelerometer, 100% constant battery, Emulator-specific screen resolution | **Critical** |
| **Location Spoofing/Proxy** | Mismatch between GPS/SIM location and IP geolocation (e.g., São Paulo device with Russia IP) | **High** |
| **Script/Bot Data Entry** | Instantaneous, non-human-like typing/pasting of credit card or personal data | **High** |
| **Account Takeover (ATO)** | Single device logging into many distinct accounts (Account Hopping) | **Critical** |
| **Transaction Velocity** | Impossible Travel (e.g., transactions in two distant cities within minutes) | **High** |

### Behavioral Data Analysis

* **Account Age:** Newly created accounts engaging in high-value or unusual transactions are higher risk. Established accounts suddenly changing behavior are also flagged.
* **Session Duration Before Purchase:** Very short sessions followed by a purchase (especially for high-risk items) can indicate scripted or bot-driven behavior, lacking typical human browsing time.
* **Login Method:** Using a password carries slightly higher risk than successful biometric (e.g., fingerprint, Face ID) authentication, as passwords can be compromised.
* **Recent Password Resets:** A spike in recent password reset activity preceding a transaction often indicates an Account Takeover (ATO) attempt.
* **Failed Login Attempts:** A high number of failed attempts immediately followed by a successful login suggests a brute-force or credential stuffing attack.

### Payment Intelligence

* **Card Type (Credit/Debit/Prepaid):** Prepaid cards often carry higher fraud risk due to their anonymity and ease of disposal.
* **Issuing Bank and Country:** Location of the issuing bank is compared against the user's location (IP/GPS). Discrepancies are flagged. High-risk issuing countries are noted.
* **CVV/AVS Check Results:** Verification of Card Verification Value (CVV) and Address Verification Service (AVS) match status. Failure of these checks significantly increases risk.
* **3D Secure Authentication Status:** Successful 3D Secure (e.g., Verified by Visa, Mastercard SecureCode) authentication shifts liability away from the merchant and lowers risk.
* **Card BIN Data:** The first six to eight digits (Bank Identification Number) provide detailed information about the card's issuer and type, which is used for risk profiling.

### Order Context

* **Product Categories:** Certain categories (e.g., electronics, gift cards, luxury goods, digital products) are inherently higher risk for fraud due to their high resale value or immediate transferability.
* **Digital vs. Physical Goods:** Digital goods (e.g., software keys, e-gift cards) carry higher fraud risk because delivery is instantaneous, making chargeback recovery impossible.
* **Shipping vs. Billing Address Match:** A mismatch between the shipping and billing address is a common fraud tactic (e.g., using a stolen card but shipping to a drop address). 
* **Shipping Speed Selected:** Fraudsters often select expedited shipping to maximize the chance of receiving goods before the legitimate cardholder detects the fraudulent transaction and initiates a chargeback.
* **Comparison to Past Cardholder Transactions (Historical Velocity):** The current transaction is assessed against the legitimate cardholder's historical data for anomalies:
    * **Amount:** Is the order amount significantly higher than usual?
    * **Frequency:** Is the user suddenly placing multiple, rapid orders?
    * **Location:** Is the delivery or access location different from past orders?

---
