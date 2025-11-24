# Yarn Dyeing Studio Color Batch Documentation

A blockchain-based fiber arts platform for recording dye formulas, tracking batch variations, managing hand-dyed yarn inventory, and coordinating custom orders with complete color consistency documentation.

## Overview

This platform provides a decentralized solution for yarn dyeing studios to maintain comprehensive records of dye formulas, track color batch consistency, manage inventory across production runs, and coordinate custom dye orders. Built on the Stacks blockchain using Clarity smart contracts, it ensures transparent, immutable documentation of the entire dyeing process.

## Features

### Core Functionality

- **Dye Formula Documentation**: Record complete dye recipes with colorant ratios and processing parameters
- **Batch Tracking**: Monitor color consistency across production batches with variation documentation
- **Inventory Management**: Track hand-dyed yarn stock by color, fiber type, and weight
- **Custom Order Coordination**: Manage bespoke dyeing requests with customer specifications
- **Color Consistency**: Maintain historical data for reproducible color matching

### Smart Contract Capabilities

- Immutable formula storage preventing recipe loss
- Batch-to-batch traceability for quality control
- Real-time inventory tracking and availability checks
- Customer order history and repeat formula access
- Secure data sharing with authorized dye house staff

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Project Structure

```
Yarn-dyeing-studio-color-batch-documentation/
├── contracts/
│   └── yarn-dye-batch-coordinator.clar
├── tests/
│   └── yarn-dye-batch-coordinator.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v14 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yakubuahmadumar822/Yarn-dyeing-studio-color-batch-documentation.git
cd Yarn-dyeing-studio-color-batch-documentation
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage

### Deploying Contracts

1. **Local Development**:
```bash
clarinet integrate
```

2. **Testnet Deployment**:
```bash
clarinet deploy --testnet
```

3. **Mainnet Deployment**:
```bash
clarinet deploy --mainnet
```

### Interacting with Contracts

The smart contract provides functions for:

- Creating and storing dye formulas
- Recording batch production details
- Logging color variations and adjustments
- Managing yarn inventory
- Processing custom dye orders
- Retrieving formula and batch history

## Smart Contract Functions

### Public Functions

- `create-dye-formula`: Store new dye recipe with colorant details
- `record-batch`: Log production batch with color specifications
- `update-inventory`: Modify yarn stock quantities
- `create-custom-order`: Process customer dyeing requests
- `complete-order`: Mark orders fulfilled with batch references
- `adjust-formula`: Document recipe modifications

### Read-Only Functions

- `get-formula`: Retrieve complete dye recipe details
- `get-batch-info`: Access batch production records
- `get-inventory-status`: Check available yarn stock
- `get-order-details`: View custom order information
- `get-batch-count`: Query total production batches
- `check-color-consistency`: Compare batch variations

## Data Models

### Dye Formula
- Unique formula identifier
- Color name and code
- Colorant list with quantities
- Process parameters (temperature, time, pH)
- Creator and creation date

### Production Batch
- Batch number
- Formula reference
- Fiber type and weight
- Actual color achieved
- Variation notes
- Production date

### Inventory Item
- Yarn identifier
- Color and batch reference
- Weight available
- Fiber composition
- Location in studio

### Custom Order
- Order identifier
- Customer information
- Color specifications
- Quantity requested
- Completion status
- Batch used

## Security Considerations

- Role-based access control for studio staff
- Formula protection preventing unauthorized copying
- Input validation for all measurements
- Immutable production audit trails
- Customer privacy controls

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Commit changes (`git commit -m 'Add new feature'`)
4. Push to branch (`git push origin feature/improvement`)
5. Open a Pull Request

## Development Workflow

1. Make changes in a feature branch
2. Run `clarinet check` to validate syntax
3. Write comprehensive tests
4. Ensure all tests pass with `npm test`
5. Submit PR for review

## Testing

Run the test suite:
```bash
npm test
```

Run specific test files:
```bash
npm test -- yarn-dye-batch-coordinator.test.ts
```

## License

MIT License - see LICENSE file for details

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Roadmap

- [ ] Integration with color spectrometer devices
- [ ] Automated batch comparison algorithms
- [ ] Customer-facing order tracking portal
- [ ] Photo upload for color documentation
- [ ] Fiber supplier integration
- [ ] Automated reorder alerts for popular colors

## Acknowledgments

Built for the fiber arts community to preserve dyeing knowledge and ensure consistent, beautiful hand-dyed yarn production.
