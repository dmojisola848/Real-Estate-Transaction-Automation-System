# Real Estate Transaction Automation System

A comprehensive blockchain-based system for automating real estate transactions, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system automates the entire real estate transaction process, from initial agreement to final settlement, providing:

- **Automated Escrow Services**: Secure fund holding and conditional release
- **Multi-Party Agreement Management**: Coordinated workflows between buyers, sellers, agents, and lenders
- **Transparent Fee Structure**: Clear, automated fee calculation and distribution
- **Regulatory Compliance**: Built-in compliance checks for local regulations
- **Cost Reduction**: Eliminates intermediaries and reduces processing time

## System Architecture

The system consists of five interconnected smart contracts:

### 1. Escrow Manager (`escrow-manager.clar`)
- Manages escrow accounts and fund transfers
- Handles conditional fund release based on agreement milestones
- Provides secure multi-signature functionality

### 2. Property Registry (`property-registry.clar`)
- Maintains property ownership records
- Handles property transfers and title management
- Validates property information and ownership history

### 3. Transaction Fees (`transaction-fees.clar`)
- Calculates and manages all transaction fees
- Distributes payments to relevant parties
- Provides transparent fee breakdown

### 4. Compliance Checker (`compliance-checker.clar`)
- Validates regulatory compliance requirements
- Checks buyer qualifications and documentation
- Ensures transaction meets local regulations

### 5. Multi-Party Agreement (`multi-party-agreement.clar`)
- Manages agreements between all transaction parties
- Tracks milestone completion and approvals
- Coordinates the overall transaction workflow

## Key Features

### Automated Escrow
- Secure fund holding in smart contract escrow
- Conditional release based on milestone completion
- Multi-signature security for large transactions
- Automatic refund mechanisms for failed transactions

### Multi-Party Coordination
- Buyer, seller, real estate agents, lenders, and inspectors
- Digital signature collection and verification
- Milestone-based progress tracking
- Automated notifications and status updates

### Cost Efficiency
- Reduced intermediary fees
- Automated processing eliminates manual overhead
- Transparent fee structure with no hidden costs
- Faster transaction completion (days vs. weeks)

### Regulatory Compliance
- Built-in compliance checks for local regulations
- Automated documentation verification
- Anti-money laundering (AML) compliance
- Know Your Customer (KYC) integration

### Transparency
- All transaction details recorded on blockchain
- Real-time status tracking for all parties
- Immutable transaction history
- Public fee structure and calculations

## Transaction Flow

1. **Initiation**: Buyer and seller create transaction agreement
2. **Escrow Setup**: Funds deposited into smart contract escrow
3. **Compliance Check**: Automated verification of all requirements
4. **Milestone Tracking**: Progress through inspection, appraisal, financing
5. **Final Settlement**: Automated fund distribution and property transfer

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd real-estate-automation

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Testing

The system includes comprehensive tests for all contract functions:

\`\`\`bash
# Run all tests
npm test

# Run specific test file
npm test escrow-manager.test.js
\`\`\`

## Contract Interactions

### Creating a Transaction

\`\`\`clarity
;; Create new real estate transaction
(contract-call? .multi-party-agreement create-transaction
property-id
buyer-principal
seller-principal
purchase-price
agent-principal)
\`\`\`

### Depositing Escrow Funds

\`\`\`clarity
;; Deposit funds to escrow
(contract-call? .escrow-manager deposit-funds
transaction-id
amount)
\`\`\`

### Completing Milestones

\`\`\`clarity
;; Mark milestone as complete
(contract-call? .multi-party-agreement complete-milestone
transaction-id
milestone-type)
\`\`\`

## Security Considerations

- All contracts use proper access controls
- Multi-signature requirements for large transactions
- Automatic refund mechanisms for failed transactions
- Comprehensive input validation and error handling

## Fee Structure

- **Transaction Fee**: 0.5% of purchase price
- **Escrow Fee**: 0.1% of escrowed amount
- **Compliance Fee**: Fixed 50 STX per transaction
- **Agent Commission**: Configurable percentage (typically 3-6%)

## Compliance Features

- Automated AML/KYC checks
- Property lien verification
- Buyer qualification validation
- Local regulation compliance
- Documentation requirements verification

## Future Enhancements

- Integration with external property databases
- Advanced fraud detection mechanisms
- Mobile application interface
- Integration with traditional banking systems
- Support for fractional property ownership

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
