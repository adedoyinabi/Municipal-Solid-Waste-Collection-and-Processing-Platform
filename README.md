# Municipal Solid Waste Collection and Processing Platform

A comprehensive blockchain-based platform for managing municipal solid waste operations using Stacks smart contracts.

## Overview

This platform consists of five interconnected smart contracts that manage different aspects of municipal waste operations:

1. **Waste Collection Route Optimization** - Plans efficient garbage and recycling pickup schedules
2. **Recycling Contamination Monitoring** - Tracks and reduces contamination in recycling streams
3. **Landfill Capacity Management** - Monitors waste disposal capacity and plans for future needs
4. **Hazardous Waste Disposal Coordination** - Ensures proper handling of toxic and dangerous materials
5. **Waste Reduction Incentive** - Rewards households and businesses for reducing waste generation

## Features

### Waste Collection Route Optimization
- Route planning and scheduling
- Vehicle assignment and tracking
- Collection efficiency metrics
- Dynamic route adjustments

### Recycling Contamination Monitoring
- Contamination rate tracking
- Quality assessments
- Facility performance monitoring
- Improvement recommendations

### Landfill Capacity Management
- Real-time capacity monitoring
- Waste volume tracking
- Future planning projections
- Capacity alerts and notifications

### Hazardous Waste Disposal
- Secure waste type registration
- Disposal facility coordination
- Compliance tracking
- Safety protocol enforcement

### Waste Reduction Incentives
- Household and business enrollment
- Waste reduction tracking
- Reward point system
- Achievement recognition

## Contract Architecture

Each contract is designed to be standalone while maintaining data consistency across the platform. The contracts use:

- **Maps** for efficient data storage and retrieval
- **Error handling** with descriptive error codes
- **Access control** with owner and authorized user management
- **Read-only functions** for data querying
- **Public functions** for state modifications

## Getting Started

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Stacks wallet for testing

### Installation

1. Clone the repository
2. Install dependencies: \`npm install\`
3. Run tests: \`npm test\`
4. Deploy contracts: \`clarinet deploy\`

### Testing

The platform includes comprehensive tests using Vitest:

\`\`\`bash
npm test
\`\`\`

## Usage

### For Municipalities
1. Deploy contracts to Stacks blockchain
2. Configure initial parameters
3. Register waste collection routes
4. Set up monitoring systems
5. Launch incentive programs

### For Citizens
1. Register for waste reduction programs
2. Track personal waste metrics
3. Earn rewards for reduction efforts
4. Report contamination issues

### For Waste Management Companies
1. Register vehicles and routes
2. Update collection status
3. Report capacity metrics
4. Coordinate hazardous waste disposal

## Error Codes

Each contract uses specific error codes for different failure scenarios:

- \`u100-u199\`: Authorization errors
- \`u200-u299\`: Data validation errors
- \`u300-u399\`: State management errors
- \`u400-u499\`: Business logic errors

## Security Considerations

- All contracts implement proper access control
- Input validation on all public functions
- Safe arithmetic operations
- Immutable data where appropriate

## Contributing

Please read the PR-DETAILS.md file for contribution guidelines and development practices.

## License

This project is licensed under the MIT License.
