# ProductVote

ProductVote is a customer-driven platform for software feature prioritization and development roadmaps built on the Stacks blockchain. This smart contract enables teams to create projects, propose features, vote on priorities, and track development progress in a transparent and decentralized manner.

## Features

- **Project Management**: Create and manage multiple development projects with role-based access control
- **Feature Proposals**: Submit detailed feature requests with descriptions and project associations
- **Community Voting**: Democratic voting system for feature prioritization with anti-fraud mechanisms
- **Status Tracking**: Complete feature lifecycle management from proposal to completion
- **Role-Based Access**: Project owners and admins can manage feature status and team members
- **Transparent Roadmaps**: Public visibility into feature development progress and voting results

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Network**: Compatible with Stacks mainnet and testnet

### Smart Contract Architecture

The contract consists of several key data structures:

- **Projects**: Organizational units for grouping related features
- **Features**: Individual feature proposals with voting and status tracking
- **Votes**: User voting records with timestamp tracking
- **Project Members**: Role-based access control for project management

## Installation

### Prerequisites

- Node.js (v16 or higher)
- Clarinet CLI
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ProductVote
```

2. Install dependencies:
```bash
cd ProductVote_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Creating a Project

```clarity
;; Create a new project
(contract-call? .ProductVote create-project
  "Mobile App v2.0"
  "Next generation mobile application with enhanced UX")
```

### Proposing a Feature

```clarity
;; Propose a feature for project ID 1
(contract-call? .ProductVote propose-feature
  "Dark Mode Theme"
  "Add dark mode theme option for better user experience in low-light environments"
  u1)
```

### Voting for a Feature

```clarity
;; Vote for feature ID 1
(contract-call? .ProductVote vote-for-feature u1)
```

### Managing Feature Status

```clarity
;; Update feature status to "in development" (status code 3)
(contract-call? .ProductVote update-feature-status u1 u3)
```

## Contract Functions Documentation

### Public Functions

#### Project Management

- **`create-project`** `(name description)` → `uint`
  - Creates a new project and returns the project ID
  - Automatically adds creator as project admin

- **`add-project-member`** `(project-id member role)` → `bool`
  - Adds a member to a project with specified role
  - Only project owners and admins can add members

- **`deactivate-project`** `(project-id)` → `bool`
  - Deactivates a project (only project owner)

#### Feature Management

- **`propose-feature`** `(title description project-id)` → `uint`
  - Submits a new feature proposal
  - Returns the feature ID

- **`vote-for-feature`** `(feature-id)` → `bool`
  - Casts a vote for a feature
  - Prevents double voting by the same user

- **`update-feature-status`** `(feature-id new-status)` → `bool`
  - Updates feature development status
  - Only project members can update status

#### Feature Status Codes

- `0` - Proposed
- `1` - In Review
- `2` - Approved
- `3` - In Development
- `4` - Completed
- `5` - Rejected

### Read-Only Functions

- **`get-project`** `(project-id)` → Project details
- **`get-feature`** `(feature-id)` → Feature details
- **`has-user-voted`** `(feature-id voter)` → Boolean voting status
- **`get-member-role`** `(project-id member)` → Member role information
- **`get-vote`** `(feature-id voter)` → Vote timestamp details
- **`get-next-feature-id`** → Current feature ID counter
- **`get-next-project-id`** → Current project ID counter
- **`get-contract-owner`** → Contract owner address

## Deployment Guide

### Testnet Deployment

1. Configure Clarinet.toml for testnet:
```toml
[network.testnet]
node_rpc_api = "https://stacks-node-api.testnet.stacks.co"
```

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure for mainnet in Clarinet.toml:
```toml
[network.mainnet]
node_rpc_api = "https://stacks-node-api.mainnet.stacks.co"
```

2. Deploy with sufficient STX for transaction fees:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Verification

1. Verify contract deployment:
```bash
clarinet console
```

2. Test basic functionality:
```clarity
(contract-call? .ProductVote get-contract-owner)
(contract-call? .ProductVote get-next-project-id)
```

## Security Notes

### Access Control

- Project creation is open to all users
- Project management is restricted to owners and designated admins
- Feature status updates require project membership
- Voting is open but restricted to one vote per user per feature

### Anti-Fraud Measures

- **Double Voting Prevention**: Each user can only vote once per feature
- **Status Validation**: Feature status updates are validated against defined constants
- **Project State Checks**: Features can only be proposed for active projects
- **Voting Windows**: Voting is disabled once features enter development phase

### Best Practices

1. **Role Management**: Carefully manage project admin roles
2. **Feature Lifecycle**: Follow proper status progression (proposed → review → approved → development → completed)
3. **Community Engagement**: Encourage detailed feature descriptions for better voting decisions
4. **Regular Updates**: Keep feature statuses current to maintain community trust

### Known Limitations

- No vote withdrawal mechanism once cast
- Project deactivation is permanent
- Feature proposals cannot be edited after submission
- No built-in dispute resolution mechanism

## Contributing

This is a production smart contract. Any modifications should be thoroughly tested and audited before deployment.

## License

See project license file for details.

## Support

For technical support or questions about the ProductVote platform, please refer to the project documentation or contact the development team.