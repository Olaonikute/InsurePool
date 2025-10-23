# Shield Pool

## Overview
Shield Pool is a decentralized peer-to-peer insurance platform that eliminates traditional insurance intermediaries. The system uses risk pooling, community-driven claims assessment, and automated payouts to provide transparent, fair, and efficient insurance coverage.

## Features

### Policy Management
- Create customizable insurance policies
- Define coverage amount and duration
- Set deductible amounts
- Multiple coverage types support
- Risk category classification
- Automatic premium calculation
- Up to 20 policies per holder

### Risk Pooling
- Community-funded insurance pool
- Automatic premium collection
- Transparent pool balance tracking
- Contributor tracking and rewards
- Fair distribution mechanism

### Claims Processing
- Submit claims with evidence
- Cryptographic hash verification
- Evidence URI storage
- Detailed claim descriptions
- Time-bound voting period (~24 hours)
- Automated payout after approval

### Democratic Voting
- Community-driven claim assessment
- One vote per contributor
- Transparent vote counting
- Weighted by contribution
- Prevents double voting
- Fair approval mechanism

### Evidence Management
- Upload claim evidence
- Hash-based verification
- Optional evidence URI
- Detailed descriptions (512 chars)
- Tamper-proof records

## Core Functions

### Read-Only Functions
- `get-policy`: Retrieve policy information
- `get-policy-details`: Get extended policy details
- `get-claim`: View claim information
- `get-claim-evidence`: Access claim evidence
- `has-voted`: Check if user voted on claim
- `get-pool-contributor`: View contributor stats
- `get-holder-policies`: List holder's policies
- `get-pool-balance`: Check total pool funds
- `get-total-policies`: Total policies created
- `is-policy-valid`: Verify policy validity

### Public Functions
- `create-policy`: Create new insurance policy
- `submit-claim`: File insurance claim with evidence
- `vote-on-claim`: Vote on pending claims
- `process-claim`: Execute approved claim payout
- `reject-claim`: Finalize rejected claims
- `cancel-policy`: Cancel policy without claims
- `update-min-premium`: Adjust minimum premium (admin)

## Use Cases

### Health Insurance
- Medical procedure coverage
- Emergency treatment
- Prescription medication
- Preventive care
- Dental and vision

### Travel Insurance
- Trip cancellation
- Lost luggage
- Travel delays
- Emergency evacuation
- Medical emergencies abroad

### Property Insurance
- Home damage
- Natural disasters
- Theft and burglary
- Fire damage
- Water damage

### Crop Insurance
- Weather-related losses
- Pest damage
- Yield shortfalls
- Equipment failure
- Market price drops

### Device Insurance
- Smartphone damage
- Laptop theft
- Screen breakage
- Water damage
- Accidental damage

### Event Insurance
- Event cancellation
- Vendor no-show
- Weather disruption
- Venue issues
- Equipment failure

## Technical Architecture

### Policy Structure
Core policy data:
- Holder principal
- Coverage and premium amounts
- Coverage type classification
- Start and end blocks
- Active status
- Claim count tracking

### Policy Details
Extended information:
- UTF-8 description (256 chars)
- Risk category
- Deductible amount
- Terms and conditions

### Claims System
Comprehensive tracking:
- Policy reference
- Amount requested
- Submission timestamp
- Status tracking
- Vote tallies
- Payout amount

### Evidence Storage
Verification system:
- 32-byte hash
- Optional URI
- Detailed description
- Tamper detection

### Voting Mechanism
Democratic assessment:
- Claim-voter mapping
- Vote tracking
- Double-vote prevention
- Deadline enforcement

## Security Features

### Access Control
- Holder-only claim submission
- Contributor-only voting
- Policy validation checks
- Status verification

### Financial Security
- Pool balance validation
- Deductible enforcement
- Payout amount verification
- Premium minimum enforcement

### Vote Integrity
- One vote per contributor
- Contribution verification
- Voting deadline enforcement
- Double-vote prevention

### Policy Protection
- Expiration checking
- Active status validation
- Claim count tracking
- Cancellation restrictions

## Workflow Examples

### Creating a Policy
1. User defines coverage needs
2. Sets coverage amount and duration
3. Specifies risk category and deductible
4. Premium calculated automatically
5. Premium added to pool
6. Policy becomes active

### Filing a Claim
1. Policyholder experiences covered event
2. Gathers evidence and documentation
3. Submits claim with evidence hash
4. Claim enters pending status
5. 24-hour voting period begins
6. Community votes on validity

### Claim Voting
1. Contributors review claim evidence
2. Assess validity and amount
3. Cast approve/reject vote
4. Votes tallied transparently
5. Voting deadline enforced
6. Majority determines outcome

### Claim Payout
1. Voting period ends
2. Votes counted (for > against)
3. Deductible subtracted
4. Pool balance verified
5. Payout executed
6. Claim marked as approved

## Premium Calculation

### Formula
Base premium = Coverage Amount / 100  
Duration factor = Duration × 100  
Total Premium = Base + Duration Factor

### Example
Coverage: 10,000 STX  
Duration: 144 blocks (~1 day)  
Base: 100 STX  
Duration: 14,400 STX  
**Total: 14,500 STX**

## Voting Mechanism

### Eligibility
- Must have contributed to pool
- One vote per contributor
- Cannot vote on own claims
- Vote during voting period only

### Vote Weight
Currently one vote per contributor
(Future: weighted by contribution)

### Approval Criteria
- Votes For > Votes Against
- Voting deadline passed
- Pool has sufficient funds
- Deductible applied

## Pool Economics

### Pool Funding
- Premiums from all policies
- Contributor tracking
- Transparent balance
- Community ownership

### Payout Management
- Deductible subtraction
- Pool balance verification
- Automated distribution
- Transparent accounting

### Contributor Benefits
- Voting rights on claims
- Pool participation
- Community governance
- Future reward potential

## Risk Management

### Policy Validation
- Coverage amount limits
- Duration restrictions
- Premium minimums
- Active status checks

### Claim Assessment
- Evidence requirements
- Community voting
- Time-bound decisions
- Deductible application

### Pool Protection
- Balance verification
- Payout limits
- Fraud prevention
- Sustainable growth

## Coverage Types

Supported coverage includes:
- Health & Medical
- Travel & Tourism
- Property & Home
- Agriculture & Crops
- Electronics & Devices
- Events & Occasions
- Auto & Vehicle
- Business & Liability
- Life & Disability
- Custom Coverage

## Risk Categories

Classification system:
- Low Risk (minimal exposure)
- Medium Risk (moderate exposure)
- High Risk (significant exposure)
- Custom (specialized cases)

## Evidence Requirements

### Hash Verification
- SHA-256 hash storage
- Document integrity proof
- Tamper detection
- Authenticity verification

### Supporting Documentation
- Optional URI storage
- Off-chain evidence linking
- Detailed descriptions
- Multiple evidence support

## Future Enhancements

### Advanced Features
- Oracle integration for automated claims
- Multi-signature approvals
- Staking mechanisms for voters
- Reward distribution for voters
- Premium refunds for unused coverage
- Policy transferability
- Group policies
- Dynamic premium pricing

### Risk Assessment
- Actuarial modeling
- Historical data analysis
- Risk scoring algorithms
- Premium optimization
- Fraud detection AI

### Governance
- DAO structure
- Token-weighted voting
- Proposal system
- Treasury management
- Fee adjustments
- Coverage expansion

### Enhanced Claims
- Partial claim payments
- Recurring claims
- Claim appeals process
- Expert review panels
- Automated verification

### Integration Options
- Oracle price feeds
- Weather data integration
- IoT device connectivity
- Medical records (privacy-preserving)
- Government data sources
- Third-party validators

### User Experience
- Mobile app integration
- Claim tracking dashboard
- Notification system
- Policy management tools
- Analytics and reporting
- Social proof mechanisms

## Benefits Summary

### For Policyholders
- Lower premiums (no intermediaries)
- Transparent processes
- Fair claim assessment
- Quick payouts
- Custom coverage

### For Contributors
- Voting rights
- Community governance
- Pool growth participation
- Potential returns
- Transparent operations

### For Community
- Decentralized insurance
- Mutual support system
- Democratic decisions
- Fraud reduction
- Financial inclusion

### Compared to Traditional Insurance
- **Lower Costs**: No profit margins or overhead
- **Transparency**: All transactions on-chain
- **Speed**: Automated claim processing
- **Fairness**: Community-driven decisions
- **Accessibility**: Global participation
- **Flexibility**: Custom coverage options

## Compliance Considerations

### Regulatory
- Jurisdiction-dependent
- Self-insurance model
- Peer-to-peer structure
- Transparent operations
- Audit trail

### Privacy
- On-chain minimization
- Off-chain evidence storage
- Selective disclosure
- Hash verification
- GDPR considerations

## Economic Sustainability

### Pool Growth
- Premium accumulation
- Controlled payouts
- Reserve building
- Risk diversification

### Long-term Viability
- Community-driven
- Sustainable premiums
- Fair claim ratios
- Growth incentives
- Risk management