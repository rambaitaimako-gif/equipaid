
EquipAid is a decentralized relief equipment tracking system built on the Stacks blockchain using Clarity smart contracts. The platform addresses critical fraud and mismanagement issues in humanitarian logistics by providing transparent, immutable records of relief equipment throughout its lifecycle—from donation to deployment.

## Problem Statement

In disaster relief operations, equipment fraud and misallocation cost millions annually. Traditional tracking systems are fragmented, prone to manipulation, and lack real-time visibility. EquipAid solves this by creating an auditable, tamper-proof registry where every piece of equipment is tracked from origin to destination.

## Core Features

### Equipment Registration
- Register relief equipment with comprehensive metadata
- Track equipment type, quantity, condition, and location
- Assign unique identifiers to each equipment entry
- Record donor information and equipment value

### Transfer Management
- Document equipment transfers between organizations
- Maintain complete chain of custody
- Record transfer timestamps and locations
- Track equipment condition at each transfer point

### Verification System
- Organizations can verify equipment authenticity
- Check equipment history and current status
- Validate ownership and transfer records
- Access real-time equipment location data

### Status Tracking
- Monitor equipment deployment status
- Track maintenance and condition updates
- Record equipment usage and operational status
- Flag lost, damaged, or retired equipment

### Organization Management
- Register humanitarian organizations
- Assign organization roles and permissions
- Track organization participation in the network
- Monitor organization reputation based on transfer history

## Technical Architecture

### Smart Contract Components

**Data Structures:**
- Equipment registry with detailed specifications
- Organization directory with verification status
- Transfer history with complete audit trail
- Status update logs with timestamps

**Key Functions:**
- Equipment registration and updates
- Organization onboarding and verification
- Transfer initiation and completion
- Status reporting and queries

### Security Features
- Role-based access control
- Equipment ownership verification
- Transfer authorization checks
- Immutable audit trails

## Use Cases

1. **Disaster Response**: Track medical supplies, generators, water purification systems
2. **Refugee Support**: Monitor tent distributions, food supplies, hygiene kits
3. **Infrastructure Recovery**: Manage construction equipment, tools, materials
4. **Medical Aid**: Track pharmaceutical equipment, diagnostic devices, hospital supplies

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Navigate to project directory
cd equipaid

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create new contract
clarinet contract new [contract-name]

# Check contracts
clarinet check

# Run Clarinet console
clarinet console
```

## Project Structure

```
equipaid/
├── contracts/           # Clarity smart contracts
├── tests/              # Contract tests
├── settings/           # Network configurations
├── docs/               # Documentation
└── Clarinet.toml       # Project configuration
```

## Benefits

**For Donors:**
- Verify equipment reaches intended recipients
- Track donation impact in real-time
- Access transparent spending reports

**For Relief Organizations:**
- Reduce administrative overhead
- Improve equipment allocation efficiency
- Build trust through transparency

**For Recipients:**
- Ensure fair distribution
- Verify equipment authenticity
- Report issues directly

**For Auditors:**
- Complete transaction history
- Real-time monitoring capabilities
- Immutable evidence trail

## Roadmap

- Phase 1: Core equipment registry and transfer system
- Phase 2: Integration with IoT tracking devices
- Phase 3: Multi-organization coordination features
- Phase 4: Analytics and reporting dashboard
- Phase 5: Mobile application for field workers

## Contributing

Contributions are welcome. Please ensure all contracts pass `clarinet check` before submitting pull requests.

## License

MIT License

## Contact

For questions or support, please open an issue in the repository.

---

Built with Clarity on Stacks blockchain to bring transparency and accountability to humanitarian relief logistics.
