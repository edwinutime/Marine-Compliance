# Sustainable Fisheries Management System

## Overview

The Sustainable Fisheries Management System is a comprehensive smart contract built on the Stacks blockchain for managing commercial fishing operations. This contract provides a transparent, decentralized platform for tracking fishing certifications, monitoring sustainable practices, enforcing catch quotas, and incentivizing environmentally responsible fishing operations.

## Core Features

### Fisher Registration and Management
- Register commercial fishers with vessel and license information
- Track cumulative catch data and sustainability ratings
- Maintain detailed fisher profiles with historical records

### Certification System
- Issue sustainability certifications to compliant fishers
- Track certification validity and expiration dates
- Revoke certifications for non-compliance
- Verify active certification status for any fisher

### Activity Logging
- Record detailed fishing activities including species, location, and equipment
- Track catch quantities against species quotas
- Calculate and update sustainability ratings based on fishing practices
- Monitor geographic fishing locations

### Quota Management
- Establish species-specific annual quotas
- Define fishing seasons with opening and closing periods
- Set minimum legal size requirements for species
- Track quota utilization in real-time

### Equipment Approval
- Register approved fishing equipment types
- Assign sustainability and environmental impact ratings
- Enforce use of approved equipment for fishing activities

### Reward System
- Calculate sustainability rewards based on fisher performance
- Incentivize high sustainability ratings and responsible practices
- Track cumulative rewards issued across the system

## Contract Constants

### Error Codes
- `ERR-UNAUTHORIZED-ACCESS (u100)`: Caller lacks required permissions
- `ERR-FISHER-PROFILE-NOT-FOUND (u101)`: Fisher profile does not exist
- `ERR-FISHER-PROFILE-ALREADY-EXISTS (u102)`: Fisher already registered
- `ERR-INVALID-GEOGRAPHIC-COORDINATES (u103)`: Invalid latitude or longitude
- `ERR-INVALID-CATCH-QUANTITY (u104)`: Catch quantity out of valid range
- `ERR-ANNUAL-QUOTA-EXCEEDED (u105)`: Species quota limit reached
- `ERR-CERTIFICATION-RECORD-NOT-FOUND (u106)`: Certification ID not found
- `ERR-CERTIFICATION-HAS-EXPIRED (u107)`: Certification no longer valid
- `ERR-SUSTAINABILITY-SCORE-TOO-LOW (u108)`: Score below minimum threshold
- `ERR-REWARD-COMPUTATION-FAILED (u109)`: Unable to calculate reward
- `ERR-TOKEN-TRANSFER-FAILED (u110)`: Token transfer unsuccessful
- `ERR-INVALID-SPECIES-IDENTIFIER (u111)`: Invalid species name format
- `ERR-FISHING-SEASON-CLOSED (u112)`: Outside permitted fishing season
- `ERR-FISHING-GEAR-NOT-APPROVED (u113)`: Equipment not approved for use
- `ERR-INVALID-INPUT-DATA (u114)`: General input validation failure

### Operational Limits
- Minimum certification score: 70
- Maximum sustainability score: 100
- Certification duration: 365 days
- Maximum annual quota: 1,000,000 units
- Maximum single catch quantity: 10,000 units
- Latitude range: -90 to 90 degrees
- Longitude range: -180 to 180 degrees

## Public Functions

### register-new-fisher
Registers a new commercial fisher in the system.

**Parameters:**
- `full-name` (string-ascii 50): Fisher's full name
- `vessel-name` (string-ascii 50): Registered vessel name
- `license-identifier` (string-ascii 20): Fishing license ID

**Returns:** Principal address of registered fisher

**Validations:**
- All string fields must be non-empty
- Fisher must not already be registered
- Called by fisher's own principal

### issue-sustainability-certification
Issues a sustainability certification to a verified fisher.

**Parameters:**
- `fisher-address` (principal): Address of fisher to certify
- `certification-category` (string-ascii 30): Type of certification
- `awarded-score` (uint): Sustainability score (70-100)

**Returns:** Certification ID

**Validations:**
- Only contract authority can issue certifications
- Fisher profile must exist
- Score must be between 70 and 100

**Authorization:** Contract authority only

### record-fishing-activity
Logs a fishing activity with location, species, and equipment details.

**Parameters:**
- `species-name` (string-ascii 30): Name of caught species
- `catch-quantity` (uint): Weight or quantity of catch
- `latitude-coordinate` (int): Fishing location latitude
- `longitude-coordinate` (int): Fishing location longitude
- `equipment-type` (string-ascii 30): Type of fishing equipment used

**Returns:** Activity log ID

**Validations:**
- Fisher profile must exist
- Coordinates must be within valid ranges
- Catch must not exceed species quota
- Equipment must be approved

### compute-sustainability-reward
Calculates reward amount based on fisher's performance metrics.

**Parameters:**
- `fisher-address` (principal): Address of fisher to evaluate

**Returns:** Calculated reward amount

**Validations:**
- Fisher profile must exist
- Sustainability rating must be at least 70

### establish-species-quota
Sets annual quota and seasonal restrictions for a species.

**Parameters:**
- `species-name` (string-ascii 30): Name of species
- `yearly-quota` (uint): Annual catch limit
- `season-opening-block` (uint): Block height when season opens
- `season-closing-block` (uint): Block height when season closes
- `minimum-size-cm` (uint): Minimum legal size in centimeters

**Returns:** Success boolean

**Authorization:** Contract authority only

### register-approved-equipment
Registers fishing equipment with sustainability ratings.

**Parameters:**
- `equipment-type` (string-ascii 30): Equipment type name
- `sustainability-rating` (uint): Equipment sustainability score (70-100)
- `environmental-impact` (uint): Environmental impact score (0-100)

**Returns:** Success boolean

**Authorization:** Contract authority only

### revoke-fisher-certification
Deactivates a previously issued certification.

**Parameters:**
- `certification-id` (uint): ID of certification to revoke

**Returns:** Success boolean

**Authorization:** Contract authority only

## Read-Only Functions

### verify-fisher-certification-status
Checks if a fisher has any valid, unexpired certifications.

**Parameters:**
- `fisher-address` (principal): Address to check

**Returns:** Boolean indicating certification status

### validate-specific-certification
Validates a specific certification for a fisher.

**Parameters:**
- `fisher-address` (principal): Fisher's address
- `certification-id` (uint): Certification to validate

**Returns:** Boolean indicating if certification is valid

### get-fisher-profile-data
Retrieves complete profile information for a fisher.

**Parameters:**
- `fisher-address` (principal): Fisher's address

**Returns:** Optional fisher profile data

### get-certification-details
Retrieves detailed information about a certification.

**Parameters:**
- `certification-id` (uint): Certification ID

**Returns:** Optional certification data

### get-activity-log-entry
Retrieves a fishing activity log entry.

**Parameters:**
- `log-id` (uint): Activity log ID

**Returns:** Optional activity log data

### get-species-quota-information
Retrieves quota and regulatory data for a species.

**Parameters:**
- `species-name` (string-ascii 30): Species name

**Returns:** Optional quota information

### get-equipment-approval-data
Retrieves approval status and ratings for equipment.

**Parameters:**
- `equipment-type` (string-ascii 30): Equipment type

**Returns:** Optional equipment data

### get-system-statistics
Retrieves comprehensive system-wide statistics.

**Returns:** Object containing:
- Total registered fishers
- Next certification ID
- Next activity log ID
- Total rewards distributed
- Regulatory authority address

## Data Structures

### Fisher Registry
Stores comprehensive fisher profile information including:
- Full name and vessel name
- Fishing license ID
- Profile creation and last modified blocks
- Active status
- Cumulative catch weight
- Current sustainability rating

### Certification Records
Tracks issued certifications with:
- Certified fisher principal
- Issue and expiration blocks
- Certification category
- Awarded sustainability score
- Certifying authority
- Active status

### Fishing Activity Log
Records individual fishing activities including:
- Fisher principal
- Activity block height
- Species name
- Catch weight
- Geographic coordinates
- Equipment type
- Activity sustainability rating

### Species Regulation Quotas
Manages species-specific regulations:
- Annual quota allocation
- Current quota utilization
- Seasonal opening and closing blocks
- Minimum legal size requirements

### Approved Fishing Equipment
Maintains approved equipment registry:
- Sustainability rating
- Approval status
- Environmental impact score

## Usage Examples

### Registering a New Fisher
```clarity
(contract-call? .fisheries-management register-new-fisher
    "John Smith"
    "Ocean Explorer"
    "FL-2024-12345")
```

### Recording a Fishing Activity
```clarity
(contract-call? .fisheries-management record-fishing-activity
    "Atlantic Cod"
    u500
    42
    -70
    "Sustainable Trawl Net")
```

### Checking Certification Status
```clarity
(contract-call? .fisheries-management verify-fisher-certification-status
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Authorization Model

The contract implements a centralized regulatory authority model where:
- The contract deployer becomes the permanent regulatory authority
- Only the authority can issue or revoke certifications
- Only the authority can establish quotas and approve equipment
- Individual fishers can register themselves and log their activities
- All read operations are publicly accessible

## Security Considerations

- All input parameters undergo strict validation
- Geographic coordinates are bounded to valid Earth coordinates
- Quota enforcement prevents overfishing
- Certification expiration is automatically enforced
- Equipment approval ensures sustainable practices
- Historical records are immutable once created