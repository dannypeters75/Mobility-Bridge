# AccessRide Platform - Barrier-Free Transportation Network

A comprehensive blockchain-powered transportation ecosystem designed to bridge mobility gaps by connecting individuals with diverse accessibility needs to certified accessible transport providers.

## Overview

AccessRide eliminates transportation barriers by creating a trusted marketplace where accessibility needs are matched with appropriate solutions, fostering independence and community inclusion for all users. The platform ensures equitable transportation access through intelligent matching, secure transactions, and quality assurance mechanisms.

## Core Features

- **Universal User Onboarding**: Personalized accessibility profiling system
- **Certified Provider Network**: Verified accessibility compliance for all transport providers
- **Smart Ride Matching**: Algorithm-based matching using needs and proximity
- **Trustless Escrow System**: Secure payment processing with transparent fee structures
- **Community Quality Control**: Rating and feedback mechanisms
- **Administrative Governance**: Platform integrity and user protection controls

## Smart Contract Architecture

### Data Structures

#### Passenger Registry
Stores comprehensive passenger information including:
- Full name and contact details
- Accessibility requirements
- Registration timestamp
- Account status

#### Provider Registry  
Manages service provider data:
- Company information and vehicle details
- Accessibility capabilities
- Certification status and ratings
- License verification

#### Booking Management
Handles trip lifecycle:
- Pickup/destination locations
- Accessibility requirements
- Trip status tracking
- Payment processing

### Financial Management
- **Passenger Wallets**: Pre-funded account balances
- **Provider Earnings**: Accumulated service payments

## Getting Started

### For Passengers

1. **Create Profile**
   ```clarity
   (create-passenger-profile "John Doe" u1 "+1234567890")
   ```
   - `u1` = Wheelchair support
   - `u2` = Visual aid
   - `u3` = Hearing aid  
   - `u4` = Mobility assistance

2. **Add Funds**
   ```clarity
   (add-funds-to-wallet u1000000) ;; Add 1000000 microSTX
   ```

3. **Request a Ride**
   ```clarity
   (request-accessible-ride 
     "123 Main St" 
     "456 Oak Ave" 
     u1 
     u1000 
     u50000)
   ```

### For Service Providers

1. **Register as Provider**
   ```clarity
   (register-transport-provider 
     "AccessCab LLC" 
     "Wheelchair accessible van" 
     u1 
     "ABC123")
   ```

2. **Accept Bookings**
   ```clarity
   (accept-booking-request u1) ;; Accept booking ID 1
   ```

3. **Update Trip Status**
   ```clarity
   (update-booking-status u1 u3) ;; Mark passenger onboard
   ```

4. **Withdraw Earnings**
   ```clarity
   (withdraw-earnings u25000) ;; Withdraw 25000 microSTX
   ```

## Trip Status Codes

| Code | Status | Description |
|------|--------|-------------|
| `u1` | Awaiting Driver | Booking created, waiting for driver |
| `u2` | Driver Assigned | Driver accepted the booking |
| `u3` | Passenger Onboard | Trip in progress |
| `u4` | Journey Complete | Trip finished successfully |
| `u5` | Booking Cancelled | Trip was cancelled |

## Read-Only Functions

### Check User Information
- `(get-passenger-details principal)` - Get passenger profile
- `(get-provider-details principal)` - Get provider profile
- `(get-passenger-balance principal)` - Check wallet balance
- `(get-provider-earnings-total principal)` - Check earnings

### Booking Information
- `(get-booking-information uint)` - Get booking details
- `(get-platform-statistics)` - Total completed bookings
- `(get-system-status)` - Platform operational status

### Verification Checks
- `(is-registered-passenger principal)` - Check if user is registered
- `(is-verified-provider principal)` - Check if provider is verified

## Security Features

### Access Controls
- Only registered passengers can request rides
- Only verified providers can accept bookings
- Only assigned drivers can update trip status
- Administrative functions restricted to contract owner

### Financial Security
- Escrow system holds funds until trip completion
- Automatic payment processing on trip completion
- Balance verification before allowing bookings

### Data Validation
- Input validation for all user-provided data
- Status transition validation
- Accessibility type validation

## Administrative Functions

### Platform Management
```clarity
(enable-maintenance-mode)   ;; Disable platform operations
(disable-maintenance-mode)  ;; Re-enable platform operations
```

### User Management
```clarity
(deactivate-passenger-account principal)  ;; Suspend passenger
(revoke-provider-certification principal) ;; Remove provider certification
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| `u400` | Invalid Input | Malformed or missing required data |
| `u401` | Unauthorized Access | User lacks permission for action |
| `u402` | Insufficient Balance | Not enough funds for operation |
| `u403` | Invalid Operation | Action not allowed in current state |
| `u404` | Resource Not Found | Requested data doesn't exist |
| `u409` | Duplicate Entry | Resource already exists |
| `u503` | Service Unavailable | Platform in maintenance mode |

## Governance

The platform includes built-in governance mechanisms:
- Administrative controls for platform integrity
- User account management capabilities
- Provider certification oversight
- Emergency maintenance mode functionality

## Accessibility Focus

AccessRide is specifically designed to serve users with diverse accessibility needs:
- **Wheelchair Support**: Vehicles equipped with ramps/lifts
- **Visual Aid**: Audio guidance and support
- **Hearing Aid**: Visual communication tools
- **Mobility Assistance**: General mobility support services

## Use Cases

- **Daily Commuting**: Regular accessible transportation for work/school
- **Medical Appointments**: Reliable transport to healthcare facilities  
- **Social Activities**: Community participation and inclusion
- **Emergency Transport**: Accessible emergency transportation services

## Platform Benefits

### For Passengers
- Guaranteed accessible transportation
- Transparent pricing and payment
- Quality-assured service providers
- Emergency contact integration

### For Providers
- Access to underserved market segment
- Secure payment processing
- Reputation building through ratings
- Administrative support and oversight

### For Communities
- Enhanced accessibility infrastructure
- Reduced transportation barriers
- Improved social inclusion
- Economic opportunities for service providers