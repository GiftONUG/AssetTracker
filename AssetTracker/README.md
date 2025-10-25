# AssetTracker

A decentralized asset management system built on the Stacks blockchain, secured by Bitcoin's proof-of-work.

## Overview

AssetTracker provides a transparent, immutable ledger for tracking physical and digital assets throughout their lifecycle. By leveraging blockchain technology, organizations can maintain verifiable records of asset ownership, location, and state changes without relying on centralized databases.

## Features

- **Decentralized Asset Registry**: Register and track assets with unique identifiers
- **Ownership Management**: Transfer ownership with full audit trail
- **State Tracking**: Monitor asset states (Registered, Available, Assigned, Dispatched)
- **Activity Logging**: Immutable history of all asset movements and changes
- **Access Control**: Authorize operators to manage assets on your behalf
- **Location Tracking**: Record storage sites and movement history

## Asset States

- **REGISTERED** (0): Asset has been added to the system
- **AVAILABLE** (1): Asset is ready for use/allocation
- **ASSIGNED** (2): Asset has been allocated to a specific owner
- **DISPATCHED** (3): Asset is in transit or deployed

## Smart Contract Functions

### Public Functions

#### `register-asset`
Register a new asset in the tracking system.

```clarity
(register-asset 
    (identifier-code (string-ascii 100)) 
    (storage-site (string-ascii 100)) 
    (asset-type (string-ascii 100)))
```

**Parameters:**
- `identifier-code`: Unique identifier (SKU, serial number, etc.)
- `storage-site`: Current storage location
- `asset-type`: Category or classification

**Returns:** Asset ID (uint)

#### `update-asset-state`
Update the state of an existing asset.

```clarity
(update-asset-state 
    (asset-id uint) 
    (new-state uint) 
    (site (string-ascii 100)) 
    (notes (string-ascii 256)))
```

**Access:** Active owner or authorized operator

#### `transfer-ownership`
Transfer asset ownership to a new principal.

```clarity
(transfer-ownership 
    (asset-id uint) 
    (new-owner principal) 
    (site (string-ascii 100)) 
    (notes (string-ascii 256)))
```

**Access:** Active owner or authorized operator

#### `authorize-operator`
Grant management permissions to another principal.

```clarity
(authorize-operator (operator principal))
```

#### `revoke-operator`
Remove management permissions from a principal.

```clarity
(revoke-operator (operator principal))
```

### Read-Only Functions

#### `get-tracked-asset`
Retrieve complete asset information.

```clarity
(get-tracked-asset (asset-id uint))
```

#### `get-activity`
Get specific activity log entry.

```clarity
(get-activity (asset-id uint) (activity-id uint))
```

#### `get-activity-count`
Get total number of activities for an asset.

```clarity
(get-activity-count (asset-id uint))
```

#### `is-operator-authorized`
Check if an operator is authorized by an owner.

```clarity
(is-operator-authorized (operator principal) (original-owner principal))
```

## Use Cases

- **Supply Chain Management**: Track goods from manufacturer to end customer
- **Equipment Management**: Monitor tools and machinery across facilities
- **IT Asset Tracking**: Manage computer hardware and devices
- **Warehouse Operations**: Optimize storage and retrieval processes
- **Compliance & Auditing**: Maintain verifiable records for regulatory requirements

## Error Codes

- `u100`: Owner-only operation
- `u101`: Asset not found
- `u102`: Unauthorized access
- `u103`: Asset already exists
- `u104`: Invalid state value

## Security Considerations

- All asset modifications are permanently recorded on the blockchain
- Only active owners and authorized operators can modify assets
- Original ownership is preserved for authorization checks
- All transactions require STX for gas fees
