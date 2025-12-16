# Software Engineer Test

This document presents the resolution of the proposed challenge, containing the answers for the first and second topic.

## Understand the Industry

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
