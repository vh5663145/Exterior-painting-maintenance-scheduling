# Exterior Painting Maintenance Scheduling

A blockchain-based building preservation platform that streamlines the assessment of paint condition, coordination with contractors, and maintenance of property appearance through transparent and auditable smart contracts.

## Overview

This system provides a decentralized solution for managing exterior painting projects on buildings, ensuring systematic assessment, competitive bidding, scheduling coordination, color approval workflows, and long-term aesthetic maintenance tracking.

## Features

### Paint Condition Assessment
- Record current paint condition with detailed metrics
- Track degradation levels and environmental factors
- Document areas requiring attention
- Generate condition reports with timestamps

### Contractor Bid Management
- Request and receive contractor bids
- Compare pricing and service offerings
- Track contractor credentials and history
- Transparent bid evaluation process

### Painting Schedule Coordination
- Schedule painting projects with timeline tracking
- Coordinate multiple contractors and resources
- Track project milestones and completion
- Manage weather-dependent scheduling

### Color Approval Workflow
- Submit color proposals for review
- Multi-stakeholder approval process
- Track color selections and changes
- Document historical color schemes

### Building Aesthetics Maintenance
- Long-term maintenance records
- Track painting frequency and patterns
- Monitor building appearance standards
- Generate maintenance recommendations

## Smart Contract Architecture

### Core Functions
- `assess-paint-condition`: Record condition assessments
- `submit-contractor-bid`: Handle bid submissions
- `approve-contractor`: Approve selected contractors
- `schedule-painting-project`: Schedule painting work
- `submit-color-proposal`: Submit color schemes for approval
- `approve-color-scheme`: Approve submitted colors
- `record-project-completion`: Mark projects as complete
- `track-maintenance-history`: Maintain historical records

### Data Structures
- Building condition records with assessment metrics
- Contractor profiles with bid history
- Project schedules with timeline tracking
- Color approval records with stakeholder votes
- Maintenance logs with completion data

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm
- Stacks wallet for testing

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Exterior-painting-maintenance-scheduling

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Run Clarinet console
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

## Usage Examples

### Assess Paint Condition
```clarity
(contract-call? .exterior-painting-scheduler assess-paint-condition 
    building-id 
    condition-score 
    notes)
```

### Submit Contractor Bid
```clarity
(contract-call? .exterior-painting-scheduler submit-contractor-bid 
    project-id 
    bid-amount 
    timeline 
    credentials)
```

### Schedule Painting Project
```clarity
(contract-call? .exterior-painting-scheduler schedule-painting-project 
    building-id 
    contractor-id 
    start-date 
    estimated-duration)
```

## Security Considerations

- Only authorized assessors can record condition assessments
- Contractor verification required before bid acceptance
- Multi-signature approval for high-value projects
- Immutable maintenance history records
- Time-locked approval processes

## Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test -- exterior-painting-scheduler.test.ts

# Check contract syntax
clarinet check
```

## Project Structure

```
Exterior-painting-maintenance-scheduling/
├── contracts/
│   └── exterior-painting-scheduler.clar
├── tests/
│   └── exterior-painting-scheduler.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

MIT License

## Contact

For questions or support, please open an issue in the repository.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
