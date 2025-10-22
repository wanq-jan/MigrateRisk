# MigrateRisk

A comprehensive smart contract system for tracking migration risk data, displacement patterns, climate refugee flows, and adaptation infrastructure on the Stacks blockchain.

## Overview

MigrateRisk is a Clarity smart contract that provides a decentralized platform for recording, verifying, and analyzing migration-related data. The system enables authorized data providers to track displacement events, monitor refugee flows, register adaptation infrastructure projects, and submit regional risk assessments. This creates a transparent, immutable record of migration patterns driven by climate change, political instability, and economic factors.

## Features

### Displacement Event Tracking
- Record displacement incidents with region, cause, and affected population data
- Verify displacement events through authorized providers
- Track risk levels (low, medium, high, critical) for each event
- Maintain verification status and verifier information

### Refugee Flow Monitoring
- Monitor movement patterns between origin and destination regions
- Track flow counts and time periods
- Record primary causes of migration
- Update flow status (active/inactive)

### Adaptation Infrastructure Management
- Register infrastructure projects (shelters, medical facilities, education centers)
- Track project status (planned, under construction, operational, decommissioned)
- Monitor capacity, funding, and completion dates
- Assign project managers for infrastructure oversight

### Risk Assessment System
- Submit comprehensive regional risk assessments
- Evaluate climate, political, and economic risk factors
- Calculate overall risk levels
- Track population at risk by region

### Regional Statistics Aggregation
- Aggregate total displaced population by region
- Track total refugees received by region
- Count infrastructure projects per region
- Monitor last update timestamps

### Authorization Management
- Contract owner controls authorized data providers
- Add or remove data provider permissions
- Ensure data integrity through provider verification

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Risk Levels
- `RISK-LEVEL-LOW` (1): Minimal risk
- `RISK-LEVEL-MEDIUM` (2): Moderate risk
- `RISK-LEVEL-HIGH` (3): High risk
- `RISK-LEVEL-CRITICAL` (4): Critical risk

### Infrastructure Status Codes
- `STATUS-PLANNED` (1): Project in planning phase
- `STATUS-UNDER-CONSTRUCTION` (2): Construction in progress
- `STATUS-OPERATIONAL` (3): Fully operational
- `STATUS-DECOMMISSIONED` (4): No longer in use

### Error Codes
- `ERR-NOT-AUTHORIZED` (100): Caller not authorized
- `ERR-ALREADY-EXISTS` (101): Resource already exists
- `ERR-NOT-FOUND` (102): Resource not found
- `ERR-INVALID-DATA` (103): Invalid data provided
- `ERR-INVALID-STATUS` (104): Invalid status code

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment
- Node.js (optional, for testing scripts)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MigrateRisk
```

2. Navigate to the contract directory:
```bash
cd MigrateRisk_contract
```

3. Verify the contract:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Initialize as Authorized Provider

The contract owner is automatically set as an authorized provider upon deployment.

### Add an Authorized Provider

```clarity
(contract-call? .MigrateRisk add-authorized-provider 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Record a Displacement Event

```clarity
(contract-call? .MigrateRisk record-displacement-event
    "Sub-Saharan Africa"
    "Severe drought and crop failure"
    u150000
    u3  ;; RISK-LEVEL-HIGH
)
```

### Verify a Displacement Event

```clarity
(contract-call? .MigrateRisk verify-displacement-event u1)
```

### Record a Refugee Flow

```clarity
(contract-call? .MigrateRisk record-refugee-flow
    "Country A"
    "Country B"
    u50000
    u1000  ;; start-date (block height)
    u2000  ;; end-date (block height)
    "Political conflict"
)
```

### Register Infrastructure Project

```clarity
(contract-call? .MigrateRisk register-infrastructure
    "Emergency Shelter Complex"
    "Coastal Region"
    "Shelter"
    u10000  ;; capacity
    u5000000  ;; funding amount
    u3000  ;; completion date (block height)
)
```

### Submit Risk Assessment

```clarity
(contract-call? .MigrateRisk submit-risk-assessment
    "Pacific Islands"
    u4  ;; climate-risk (CRITICAL)
    u2  ;; political-risk (MEDIUM)
    u3  ;; economic-risk (HIGH)
    u500000  ;; population-at-risk
)
```

### Query Regional Statistics

```clarity
(contract-call? .MigrateRisk get-region-stats "Sub-Saharan Africa")
```

## Contract Functions Documentation

### Public Functions

#### Authorization Management

**add-authorized-provider**
- **Parameters**: `provider` (principal)
- **Returns**: `(response bool uint)`
- **Description**: Adds a new authorized data provider (contract owner only)

**remove-authorized-provider**
- **Parameters**: `provider` (principal)
- **Returns**: `(response bool uint)`
- **Description**: Removes an authorized data provider (contract owner only)

#### Displacement Events

**record-displacement-event**
- **Parameters**:
  - `region` (string-ascii 100)
  - `cause` (string-ascii 200)
  - `affected-population` (uint)
  - `risk-level` (uint)
- **Returns**: `(response uint uint)`
- **Description**: Records a new displacement event and returns the event ID
- **Authorization**: Requires authorized provider

**verify-displacement-event**
- **Parameters**: `event-id` (uint)
- **Returns**: `(response bool uint)`
- **Description**: Verifies an existing displacement event
- **Authorization**: Requires authorized provider

#### Refugee Flows

**record-refugee-flow**
- **Parameters**:
  - `origin` (string-ascii 100)
  - `destination` (string-ascii 100)
  - `flow-count` (uint)
  - `start-date` (uint)
  - `end-date` (uint)
  - `primary-cause` (string-ascii 200)
- **Returns**: `(response uint uint)`
- **Description**: Records a refugee flow between regions and returns the flow ID
- **Authorization**: Requires authorized provider

**update-flow-status**
- **Parameters**:
  - `flow-id` (uint)
  - `active` (bool)
- **Returns**: `(response bool uint)`
- **Description**: Updates the active status of a refugee flow
- **Authorization**: Requires authorized provider

#### Infrastructure Projects

**register-infrastructure**
- **Parameters**:
  - `name` (string-ascii 200)
  - `location` (string-ascii 100)
  - `project-type` (string-ascii 100)
  - `capacity` (uint)
  - `funding-amount` (uint)
  - `completion-date` (uint)
- **Returns**: `(response uint uint)`
- **Description**: Registers a new infrastructure project and returns the project ID
- **Authorization**: Requires authorized provider

**update-infrastructure-status**
- **Parameters**:
  - `infra-id` (uint)
  - `new-status` (uint)
- **Returns**: `(response bool uint)`
- **Description**: Updates the status of an infrastructure project
- **Authorization**: Requires contract owner or project manager

#### Risk Assessments

**submit-risk-assessment**
- **Parameters**:
  - `region` (string-ascii 100)
  - `climate-risk` (uint)
  - `political-risk` (uint)
  - `economic-risk` (uint)
  - `population-at-risk` (uint)
- **Returns**: `(response uint uint)`
- **Description**: Submits a regional risk assessment and returns the assessment ID
- **Authorization**: Requires authorized provider
- **Note**: Overall risk is calculated as the average of climate, political, and economic risk

### Read-Only Functions

**get-displacement-event**
- **Parameters**: `event-id` (uint)
- **Returns**: Displacement event data or none

**get-refugee-flow**
- **Parameters**: `flow-id` (uint)
- **Returns**: Refugee flow data or none

**get-infrastructure-project**
- **Parameters**: `infra-id` (uint)
- **Returns**: Infrastructure project data or none

**get-risk-assessment**
- **Parameters**: `assessment-id` (uint)
- **Returns**: Risk assessment data or none

**get-region-stats**
- **Parameters**: `region` (string-ascii 100)
- **Returns**: Regional statistics or none

**get-displacement-count**
- **Returns**: Total number of displacement events recorded

**get-refugee-flow-count**
- **Returns**: Total number of refugee flows recorded

**get-infrastructure-count**
- **Returns**: Total number of infrastructure projects registered

**get-risk-assessment-count**
- **Returns**: Total number of risk assessments submitted

**is-authorized-provider**
- **Parameters**: `provider` (principal)
- **Returns**: Boolean indicating authorization status

## Deployment Guide

### Devnet Deployment

1. Start a local devnet:
```bash
clarinet integrate
```

2. Deploy the contract in the Clarinet console:
```clarity
::deploy_contract MigrateRisk
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p testnet
```

3. Verify deployment on [Stacks Explorer Testnet](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Access Control
- Only the contract owner can add or remove authorized data providers
- All data recording functions require authorized provider status
- Infrastructure status updates require either contract owner or project manager authorization

### Data Validation
- Risk levels are validated to be within the range 1-4
- Infrastructure status codes are validated against defined constants
- Refugee flow end dates must be greater than start dates
- Risk assessment values are validated before submission

### Immutability
- Once recorded, displacement events, refugee flows, and risk assessments cannot be modified (only verification status can change)
- Regional statistics are automatically updated and cumulative
- All data is stored on-chain and permanently accessible

### Best Practices
- Carefully vet authorized data providers before granting access
- Verify displacement events through multiple authorized providers when possible
- Regularly audit regional statistics for accuracy
- Maintain infrastructure project status updates to reflect current state
- Store supporting documentation off-chain with references to on-chain IDs

### Limitations
- String fields have maximum length constraints (100 or 200 ASCII characters)
- No built-in mechanism to delete or modify historical records
- Authorization is binary (authorized or not) without role-based permissions
- Block height is used for timestamps (consider external time synchronization)

## Data Models

### Displacement Event
```clarity
{
    region: (string-ascii 100),
    cause: (string-ascii 200),
    affected-population: uint,
    timestamp: uint,
    risk-level: uint,
    verified: bool,
    verifier: (optional principal)
}
```

### Refugee Flow
```clarity
{
    origin-region: (string-ascii 100),
    destination-region: (string-ascii 100),
    flow-count: uint,
    start-date: uint,
    end-date: uint,
    primary-cause: (string-ascii 200),
    active: bool
}
```

### Infrastructure Project
```clarity
{
    name: (string-ascii 200),
    location: (string-ascii 100),
    project-type: (string-ascii 100),
    capacity: uint,
    status: uint,
    funding-amount: uint,
    completion-date: uint,
    manager: principal
}
```

### Risk Assessment
```clarity
{
    region: (string-ascii 100),
    climate-risk: uint,
    political-risk: uint,
    economic-risk: uint,
    overall-risk: uint,
    population-at-risk: uint,
    assessment-date: uint,
    assessor: principal
}
```

### Region Statistics
```clarity
{
    total-displaced: uint,
    total-received: uint,
    infrastructure-count: uint,
    last-updated: uint
}
```

## Contributing

Contributions are welcome. Please ensure:
- All code follows Clarity best practices
- Functions include appropriate error handling
- Changes are tested on devnet before submission
- Documentation is updated to reflect changes

## License

Please refer to the project license file for licensing information.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.

## Acknowledgments

This contract addresses critical needs in tracking and managing migration risks related to climate change and humanitarian crises, providing transparent data for policymakers, aid organizations, and researchers.
