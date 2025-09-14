# Construction Compliance Management System

A decentralized smart contract platform for managing construction project compliance, inspector certification, inspection processes, violation tracking, and regulatory oversight with automated compliance scoring on the Stacks blockchain.

## Overview

This smart contract provides a comprehensive solution for construction project management with built-in compliance tracking, certified inspector management, and automated violation reporting. The system ensures transparency, accountability, and regulatory compliance throughout the construction lifecycle.

## Features

- **Project Registration and Management**: Register construction projects with detailed metadata
- **Inspector Certification System**: Certified inspector registration with stake-based accountability
- **Inspection Management**: Comprehensive inspection recording with cryptographic verification
- **Compliance Violation Tracking**: Report, track, and resolve compliance violations
- **Automated Compliance Scoring**: Calculate project compliance performance metrics
- **Access Control**: Role-based permissions for project management
- **Stake-based Security**: Financial accountability for certified inspectors

## Contract Structure

### Data Structures

#### Construction Projects
- Project identifier, owner, name, description, location
- Current status and compliance status
- Timestamps for registration and updates
- Inspection counts and success metrics

#### Certified Inspectors
- Inspector profile with credentials and specialization
- Professional license information
- Activity status and reputation scoring
- Financial stake requirements

#### Inspection Records
- Detailed inspection results and categories
- Inspector information and timestamps
- Cryptographic verification hashes
- Outcome classification

#### Compliance Violations
- Violation details and severity levels
- Reporting inspector and timestamps
- Resolution status and tracking

### Status Constants

#### Project Status
- `0`: Awaiting Approval
- `1`: Construction Active
- `2`: Construction Completed
- `3`: Temporarily Suspended
- `4`: Permanently Cancelled

#### Compliance Status
- `0`: Under Initial Review
- `1`: Fully Approved
- `2`: Rejected Non-compliant
- `3`: Pending Corrections

#### Inspection Results
- `0`: Pending
- `1`: Passed
- `2`: Failed
- `3`: Conditional Pass

#### Violation Severity
- `1`: Minor
- `2`: Moderate
- `3`: Major
- `4`: Critical

#### Violation Status
- `0`: Currently Open
- `1`: Successfully Resolved
- `2`: Under Dispute

## Public Functions

### Project Management

#### `register-new-construction-project`
Register a new construction project with comprehensive details.

**Parameters:**
- `project-display-name` (string-ascii 100): Project name
- `detailed-project-description` (string-ascii 500): Project description
- `construction-site-location` (string-ascii 200): Site location
- `estimated-completion-timestamp` (uint): Estimated completion block height

**Returns:** Project identifier

#### `update-construction-project-status`
Update the status of an existing construction project.

**Parameters:**
- `construction-project-identifier` (uint): Project ID
- `new-project-status` (uint): New status code

**Access:** Project owner or authorized manager

### Inspector Management

#### `register-as-certified-inspector`
Register as a certified construction inspector with required stake.

**Parameters:**
- `inspector-full-name` (string-ascii 50): Inspector's full name
- `professional-license-identifier` (string-ascii 50): License number
- `inspection-specialization-area` (string-ascii 100): Area of specialization

**Requires:** Minimum stake amount (default: 1,000,000 microSTX)

#### `deactivate-certified-inspector`
Deactivate an inspector and return their stake.

**Parameters:**
- `inspector-wallet-address` (principal): Inspector's address

**Access:** Contract administrator only

### Inspection Operations

#### `conduct-comprehensive-construction-inspection`
Conduct and record a detailed construction inspection.

**Parameters:**
- `construction-project-identifier` (uint): Target project ID
- `inspection-category-type` (string-ascii 50): Type of inspection
- `inspection-outcome-result` (uint): Result classification
- `detailed-inspection-notes` (string-ascii 500): Inspection notes
- `cryptographic-verification-hash` (buff 32): Verification hash

**Access:** Certified active inspectors only
**Requires:** Project must be in active construction status

### Violation Management

#### `report-construction-compliance-violation`
Report a compliance violation for a construction project.

**Parameters:**
- `construction-project-identifier` (uint): Project ID
- `violation-category-classification` (string-ascii 100): Violation type
- `violation-severity-level` (uint): Severity level (1-4)
- `comprehensive-violation-description` (string-ascii 500): Description

**Access:** Certified active inspectors only
**Effects:** May suspend project for major/critical violations

#### `resolve-compliance-violation`
Mark a compliance violation as resolved.

**Parameters:**
- `violation-unique-identifier` (uint): Violation ID

**Access:** Project owner or authorized manager

### Authorization Management

#### `grant-project-management-authorization`
Grant management permissions to additional users.

**Parameters:**
- `construction-project-identifier` (uint): Project ID
- `authorized-manager-address` (principal): User to authorize

**Access:** Project owner only

#### `revoke-project-management-authorization`
Revoke management permissions from users.

**Parameters:**
- `construction-project-identifier` (uint): Project ID
- `authorized-manager-address` (principal): User to revoke

**Access:** Project owner only

## Read-Only Functions

### Data Retrieval
- `get-construction-project-details`: Retrieve project information
- `get-certified-inspector-profile`: Get inspector profile data
- `get-inspection-record-details`: Fetch inspection records
- `get-compliance-violation-details`: Get violation information

### Statistics
- `get-total-registered-projects-count`: Total registered projects
- `get-total-completed-inspections-count`: Total completed inspections
- `get-total-reported-violations-count`: Total reported violations

### Validation
- `verify-project-management-authority`: Check management permissions
- `validate-inspector-certification-status`: Verify inspector status
- `calculate-project-compliance-performance-score`: Calculate compliance score

## Error Codes

- `100`: Unauthorized Access
- `101`: Construction Project Not Found
- `102`: Certified Inspector Not Found
- `103`: Invalid Project Status
- `104`: Resource Already Exists
- `105`: Invalid Input Parameters
- `106`: Insufficient Inspector Stake
- `107`: Project Not Active Status
- `108`: Compliance Violation Not Found

## Security Features

### Stake-based Accountability
- Inspectors must stake minimum STX amount
- Stake returned only upon deactivation by administrator
- Ensures financial accountability for inspection quality

### Access Control
- Project owners have full control over their projects
- Authorized managers can be granted specific permissions
- Only certified active inspectors can conduct inspections
- Contract administrator has system-level controls

### Input Validation
- Comprehensive parameter validation for all functions
- String length limits to prevent spam
- Status code validation for state transitions
- Timestamp validation for future dates

## Usage Examples

### Register a Construction Project
```clarity
(contract-call? .construction-compliance register-new-construction-project
  "Residential Complex Phase 1"
  "200-unit residential development with modern amenities"
  "123 Main Street, City, State"
  u1000000) ;; Estimated completion block height
```

### Register as Inspector
```clarity
(contract-call? .construction-compliance register-as-certified-inspector
  "John Smith"
  "IC-12345-2024"
  "Structural and Safety Inspections")
```

### Conduct Inspection
```clarity
(contract-call? .construction-compliance conduct-comprehensive-construction-inspection
  u1 ;; Project ID
  "Foundation Inspection"
  u1 ;; Passed
  "Foundation meets all structural requirements and safety standards"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

## Deployment Notes

1. Deploy contract with administrator privileges
2. Set appropriate minimum stake amount for inspectors
3. Ensure proper STX balance for stake operations
4. Configure access controls as needed