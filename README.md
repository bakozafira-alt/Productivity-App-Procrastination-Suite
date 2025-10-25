# Productivity App Procrastination Suite

A blockchain-based productivity system that helps you spend more time organizing tasks than actually doing them. Built on Stacks blockchain using Clarity smart contracts.

## Overview

The Productivity App Procrastination Suite is a decentralized task management system designed to maximize aesthetic satisfaction and enable seamless migration between productivity methodologies. This project demonstrates how blockchain technology can bring transparency and permanence to the art of productive procrastination.

## Features

### Kanban Board Aesthetic Optimizer
- **Color-Coded Card Management**: Organize tasks with visually pleasing color schemes
- **Automated Rearrangement**: Smart algorithms to optimize visual satisfaction
- **Priority Visualization**: Track task importance through blockchain-verified aesthetics
- **Satisfaction Scoring**: Earn satisfaction points for perfectly organized boards

### Todo Migration Assistant
- **System Switching**: Seamlessly transition between productivity methodologies
- **Migration History**: Track all 15+ productivity systems you've tried this year
- **Cross-System Analytics**: Compare effectiveness across different approaches
- **Automated Import/Export**: Preserve your organizational preferences

## Smart Contracts

### kanban-board-aesthetic-optimizer.clar
Manages color-coded task cards with the following capabilities:
- Create and organize task cards with color schemes
- Rearrange cards for visual optimization
- Track satisfaction scores
- Manage board states and card positions

### todo-migration-assistant.clar
Handles productivity system migrations:
- Register new productivity systems
- Migrate tasks between systems
- Track migration history
- Store system preferences and configurations

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Version Control**: Git & GitHub

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/bakozafira-alt/Productivity-App-Procrastination-Suite.git

# Navigate to project directory
cd Productivity-App-Procrastination-Suite

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Start local development environment
clarinet integrate
```

## Project Structure

```
Productivity-App-Procrastination-Suite/
├── contracts/
│   ├── kanban-board-aesthetic-optimizer.clar
│   └── todo-migration-assistant.clar
├── tests/
│   ├── kanban-board-aesthetic-optimizer.test.ts
│   └── todo-migration-assistant.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage Examples

### Creating a Color-Coded Task Card
```clarity
(contract-call? .kanban-board-aesthetic-optimizer create-card 
  u1 
  "Review blockchain documentation" 
  "purple" 
  u5)
```

### Migrating to a New Productivity System
```clarity
(contract-call? .todo-migration-assistant register-system 
  "pomodoro-technique" 
  "Time-based task management")
```

## Testing

Run the test suite to verify contract functionality:

```bash
clarinet test
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - feel free to use this project for your own productive procrastination needs.

## Acknowledgments

Built with Clarity on the Stacks blockchain, enabling trustless task organization since 2025.

## Contact

For questions or suggestions, please open an issue on GitHub.

---

**Note**: This project is designed for educational and entertainment purposes, demonstrating smart contract development on the Stacks blockchain.
