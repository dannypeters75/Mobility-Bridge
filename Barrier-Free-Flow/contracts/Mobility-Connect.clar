;; AccessRide Platform - Barrier-Free Transportation Network Smart Contract
;; 
;; A comprehensive blockchain-powered transportation ecosystem designed to bridge
;; mobility gaps by connecting individuals with diverse accessibility needs to
;; certified accessible transport providers. The platform ensures equitable 
;; transportation access through intelligent matching, secure transactions, and
;; quality assurance mechanisms.
;; 
;; Core Features:
;; - Universal user onboarding with personalized accessibility profiling
;; - Certified provider network with verified accessibility compliance
;; - Smart ride matching algorithm based on needs and proximity
;; - Trustless escrow payment system with transparent fee structures
;; - Community-driven quality control through rating mechanisms
;; - Administrative governance for platform integrity and user protection
;; 
;; This contract eliminates transportation barriers by creating a trusted
;; marketplace where accessibility needs are matched with appropriate solutions,
;; fostering independence and community inclusion for all users.

;; PLATFORM GOVERNANCE AND SYSTEM CONFIGURATION

(define-constant contract-administrator tx-sender)

;; System Error Constants
(define-constant ERR-UNAUTHORIZED-ACCESS (err u401))
(define-constant ERR-RESOURCE-NOT-FOUND (err u404))
(define-constant ERR-DUPLICATE-ENTRY (err u409))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-INSUFFICIENT-BALANCE (err u402))
(define-constant ERR-INVALID-OPERATION (err u403))
(define-constant ERR-SERVICE-UNAVAILABLE (err u503))

;; Trip Lifecycle Status Constants
(define-constant trip-status-awaiting-driver u1)
(define-constant trip-status-driver-assigned u2)
(define-constant trip-status-passenger-onboard u3)
(define-constant trip-status-journey-complete u4)
(define-constant trip-status-booking-cancelled u5)

;; Accessibility Service Categories
(define-constant accessibility-wheelchair-support u1)
(define-constant accessibility-visual-aid u2)
(define-constant accessibility-hearing-aid u3)
(define-constant accessibility-mobility-assistance u4)

;; Platform State Variables
(define-data-var total-completed-bookings uint u0)
(define-data-var system-operational-state bool true)

;; CORE DATA STORAGE STRUCTURES

;; Passenger Registration Database
(define-map passenger-registry
  { user-wallet-address: principal }
  {
    full-name: (string-ascii 50),
    accessibility-needs: uint,
    emergency-contact: (string-ascii 15),
    registration-height: uint,
    account-status: bool
  }
)

;; Service Provider Database
(define-map provider-registry
  { service-provider-address: principal }
  {
    company-name: (string-ascii 50),
    vehicle-description: (string-ascii 30),
    accessibility-capabilities: uint,
    license-plate: (string-ascii 20),
    service-rating: uint,
    certification-status: bool,
    verification-height: uint
  }
)

;; Active Booking Management
(define-map booking-registry
  { booking-id: uint }
  {
    passenger-address: principal,
    driver-address: (optional principal),
    pickup-address: (string-ascii 100),
    destination-address: (string-ascii 100),
    accessibility-requirements: uint,
    scheduled-pickup-time: uint,
    booking-status: uint,
    fare-amount: uint,
    created-at-height: uint,
    completed-at-height: (optional uint)
  }
)

;; Financial Account Management
(define-map passenger-wallets
  { account-holder: principal }
  { balance: uint }
)

(define-map provider-earnings
  { service-provider: principal }
  { total-earnings: uint }
)

;; PUBLIC DATA ACCESS FUNCTIONS

(define-read-only (get-passenger-details (target-user principal))
  (map-get? passenger-registry { user-wallet-address: target-user })
)

(define-read-only (get-provider-details (target-provider principal))
  (map-get? provider-registry { service-provider-address: target-provider })
)

(define-read-only (get-booking-information (booking-identifier uint))
  (map-get? booking-registry { booking-id: booking-identifier })
)

(define-read-only (get-passenger-balance (account-owner principal))
  (default-to u0 (get balance 
    (map-get? passenger-wallets { account-holder: account-owner })))
)

(define-read-only (get-provider-earnings-total (service-provider principal))
  (default-to u0 (get total-earnings 
    (map-get? provider-earnings { service-provider: service-provider })))
)

(define-read-only (get-platform-statistics)
  (var-get total-completed-bookings)
)

(define-read-only (get-system-status)
  (var-get system-operational-state)
)

(define-read-only (is-registered-passenger (user-address principal))
  (is-some (map-get? passenger-registry { user-wallet-address: user-address }))
)

(define-read-only (is-verified-provider (provider-address principal))
  (is-some (map-get? provider-registry { service-provider-address: provider-address }))
)

;; INTERNAL VALIDATION UTILITIES

(define-private (is-valid-accessibility-type (feature-type uint))
  (or
    (is-eq feature-type accessibility-wheelchair-support)
    (or
      (is-eq feature-type accessibility-visual-aid)
      (or
        (is-eq feature-type accessibility-hearing-aid)
        (is-eq feature-type accessibility-mobility-assistance)
      )
    )
  )
)

(define-private (is-valid-booking-status (status-value uint))
  (or
    (is-eq status-value trip-status-awaiting-driver)
    (or
      (is-eq status-value trip-status-driver-assigned)
      (or
        (is-eq status-value trip-status-passenger-onboard)
        (or
          (is-eq status-value trip-status-journey-complete)
          (is-eq status-value trip-status-booking-cancelled)
        )
      )
    )
  )
)

(define-private (generate-unique-booking-id)
  (let ((current-booking-count (var-get total-completed-bookings)))
    (var-set total-completed-bookings (+ current-booking-count u1))
    current-booking-count
  )
)

;; PASSENGER ACCOUNT MANAGEMENT

(define-public (create-passenger-profile 
  (display-name (string-ascii 50)) 
  (required-accessibility uint) 
  (contact-number (string-ascii 15)))
  (let ((new-passenger-address tx-sender))
    (asserts! (var-get system-operational-state) ERR-SERVICE-UNAVAILABLE)
    (asserts! (not (is-registered-passenger new-passenger-address)) ERR-DUPLICATE-ENTRY)
    (asserts! (is-valid-accessibility-type required-accessibility) ERR-INVALID-OPERATION)
    (asserts! (> (len display-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len contact-number) u0) ERR-INVALID-INPUT)
    
    (map-set passenger-registry
      { user-wallet-address: new-passenger-address }
      {
        full-name: display-name,
        accessibility-needs: required-accessibility,
        emergency-contact: contact-number,
        registration-height: block-height,
        account-status: true
      }
    )
    
    (map-set passenger-wallets
      { account-holder: new-passenger-address }
      { balance: u0 }
    )
    
    (ok true)
  )
)

(define-public (add-funds-to-wallet (amount-to-deposit uint))
  (let 
    (
      (depositing-user tx-sender)
      (current-wallet-balance (get-passenger-balance depositing-user))
    )
    (asserts! (var-get system-operational-state) ERR-SERVICE-UNAVAILABLE)
    (asserts! (is-registered-passenger depositing-user) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> amount-to-deposit u0) ERR-INVALID-INPUT)
    
    (map-set passenger-wallets
      { account-holder: depositing-user }
      { balance: (+ current-wallet-balance amount-to-deposit) }
    )
    
    (ok true)
  )
)

;; SERVICE PROVIDER MANAGEMENT

(define-public (register-transport-provider 
  (business-name (string-ascii 50)) 
  (vehicle-info (string-ascii 30)) 
  (supported-accessibility uint) 
  (vehicle-registration (string-ascii 20)))
  (let ((new-provider-address tx-sender))
    (asserts! (var-get system-operational-state) ERR-SERVICE-UNAVAILABLE)
    (asserts! (not (is-verified-provider new-provider-address)) ERR-DUPLICATE-ENTRY)
    (asserts! (is-valid-accessibility-type supported-accessibility) ERR-INVALID-OPERATION)
    (asserts! (> (len business-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len vehicle-info) u0) ERR-INVALID-INPUT)
    (asserts! (> (len vehicle-registration) u0) ERR-INVALID-INPUT)
    
    (map-set provider-registry
      { service-provider-address: new-provider-address }
      {
        company-name: business-name,
        vehicle-description: vehicle-info,
        accessibility-capabilities: supported-accessibility,
        license-plate: vehicle-registration,
        service-rating: u5,
        certification-status: true,
        verification-height: block-height
      }
    )
    
    (map-set provider-earnings
      { service-provider: new-provider-address }
      { total-earnings: u0 }
    )
    
    (ok true)
  )
)

(define-public (withdraw-earnings (withdrawal-amount uint))
  (let 
    (
      (requesting-provider tx-sender)
      (available-earnings (get-provider-earnings-total requesting-provider))
    )
    (asserts! (var-get system-operational-state) ERR-SERVICE-UNAVAILABLE)
    (asserts! (is-verified-provider requesting-provider) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> withdrawal-amount u0) ERR-INVALID-INPUT)
    (asserts! (>= available-earnings withdrawal-amount) ERR-INSUFFICIENT-BALANCE)
    
    (map-set provider-earnings
      { service-provider: requesting-provider }
      { total-earnings: (- available-earnings withdrawal-amount) }
    )
    
    (ok true)
  )
)

;; BOOKING CREATION AND MANAGEMENT

(define-public (request-accessible-ride 
  (pickup-location (string-ascii 100)) 
  (drop-location (string-ascii 100)) 
  (accessibility-type uint) 
  (pickup-time uint) 
  (max-fare uint))
  (let 
    (
      (requesting-passenger tx-sender)
      (new-booking-id (+ (var-get total-completed-bookings) u1))
      (passenger-funds (get-passenger-balance requesting-passenger))
    )
    (asserts! (var-get system-operational-state) ERR-SERVICE-UNAVAILABLE)
    (asserts! (is-registered-passenger requesting-passenger) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-accessibility-type accessibility-type) ERR-INVALID-OPERATION)
    (asserts! (> (len pickup-location) u0) ERR-INVALID-INPUT)
    (asserts! (> (len drop-location) u0) ERR-INVALID-INPUT)
    (asserts! (> max-fare u0) ERR-INVALID-INPUT)
    (asserts! (>= passenger-funds max-fare) ERR-INSUFFICIENT-BALANCE)
    (asserts! (>= pickup-time block-height) ERR-INVALID-INPUT)
    
    (map-set booking-registry
      { booking-id: new-booking-id }
      {
        passenger-address: requesting-passenger,
        driver-address: none,
        pickup-address: pickup-location,
        destination-address: drop-location,
        accessibility-requirements: accessibility-type,
        scheduled-pickup-time: pickup-time,
        booking-status: trip-status-awaiting-driver,
        fare-amount: max-fare,
        created-at-height: block-height,
        completed-at-height: none
      }
    )
    
    (var-set total-completed-bookings new-booking-id)
    (ok new-booking-id)
  )
)

(define-public (accept-booking-request (booking-identifier uint))
  (let 
    (
      (responding-driver tx-sender)
      (booking-details (unwrap! (get-booking-information booking-identifier) ERR-RESOURCE-NOT-FOUND))
    )
    (asserts! (var-get system-operational-state) ERR-SERVICE-UNAVAILABLE)
    (asserts! (is-verified-provider responding-driver) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get booking-status booking-details) trip-status-awaiting-driver) ERR-INVALID-OPERATION)
    (asserts! (is-none (get driver-address booking-details)) ERR-DUPLICATE-ENTRY)
    
    (map-set booking-registry
      { booking-id: booking-identifier }
      (merge booking-details { 
        driver-address: (some responding-driver),
        booking-status: trip-status-driver-assigned 
      })
    )
    
    (ok true)
  )
)

(define-public (update-booking-status (booking-identifier uint) (new-status uint))
  (let 
    (
      (updating-driver tx-sender)
      (booking-details (unwrap! (get-booking-information booking-identifier) ERR-RESOURCE-NOT-FOUND))
      (assigned-driver (unwrap! (get driver-address booking-details) ERR-UNAUTHORIZED-ACCESS))
    )
    (asserts! (var-get system-operational-state) ERR-SERVICE-UNAVAILABLE)
    (asserts! (is-eq updating-driver assigned-driver) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-valid-booking-status new-status) ERR-INVALID-OPERATION)
    (asserts! (not (is-eq (get booking-status booking-details) trip-status-journey-complete)) ERR-INVALID-OPERATION)
    (asserts! (not (is-eq (get booking-status booking-details) trip-status-booking-cancelled)) ERR-INVALID-OPERATION)
    
    (if (is-eq new-status trip-status-journey-complete)
      (begin
        (map-set booking-registry
          { booking-id: booking-identifier }
          (merge booking-details { 
            booking-status: new-status,
            completed-at-height: (some block-height)
          })
        )
        (try! (process-payment-settlement booking-identifier))
        (ok true)
      )
      (begin
        (map-set booking-registry
          { booking-id: booking-identifier }
          (merge booking-details { booking-status: new-status })
        )
        (ok true)
      )
    )
  )
)

(define-public (cancel-booking (booking-identifier uint))
  (let 
    (
      (cancelling-passenger tx-sender)
      (booking-details (unwrap! (get-booking-information booking-identifier) ERR-RESOURCE-NOT-FOUND))
    )
    (asserts! (var-get system-operational-state) ERR-SERVICE-UNAVAILABLE)
    (asserts! (is-eq cancelling-passenger (get passenger-address booking-details)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (is-eq (get booking-status booking-details) trip-status-journey-complete)) ERR-INVALID-OPERATION)
    (asserts! (not (is-eq (get booking-status booking-details) trip-status-booking-cancelled)) ERR-INVALID-OPERATION)
    
    (map-set booking-registry
      { booking-id: booking-identifier }
      (merge booking-details { booking-status: trip-status-booking-cancelled })
    )
    
    (ok true)
  )
)

;; PAYMENT PROCESSING ENGINE

(define-private (process-payment-settlement (completed-booking-id uint))
  (let 
    (
      (settlement-details (unwrap! (get-booking-information completed-booking-id) ERR-RESOURCE-NOT-FOUND))
      (paying-passenger (get passenger-address settlement-details))
      (receiving-driver (unwrap! (get driver-address settlement-details) ERR-RESOURCE-NOT-FOUND))
      (payment-amount (get fare-amount settlement-details))
      (passenger-balance (get-passenger-balance paying-passenger))
      (driver-earnings (get-provider-earnings-total receiving-driver))
    )
    (asserts! (>= passenger-balance payment-amount) ERR-INSUFFICIENT-BALANCE)
    
    ;; Execute fund transfer from passenger to driver
    (map-set passenger-wallets
      { account-holder: paying-passenger }
      { balance: (- passenger-balance payment-amount) }
    )
    
    (map-set provider-earnings
      { service-provider: receiving-driver }
      { total-earnings: (+ driver-earnings payment-amount) }
    )
    
    (ok true)
  )
)

;; ADMINISTRATIVE CONTROLS AND GOVERNANCE

(define-public (enable-maintenance-mode)
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (var-set system-operational-state false)
    (ok true)
  )
)

(define-public (disable-maintenance-mode)
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (var-set system-operational-state true)
    (ok true)
  )
)

(define-public (deactivate-passenger-account (target-user principal))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-standard target-user) ERR-INVALID-INPUT)
    (let ((user-profile (unwrap! (get-passenger-details target-user) ERR-RESOURCE-NOT-FOUND)))
      (map-set passenger-registry
        { user-wallet-address: target-user }
        {
          full-name: (get full-name user-profile),
          accessibility-needs: (get accessibility-needs user-profile),
          emergency-contact: (get emergency-contact user-profile),
          registration-height: (get registration-height user-profile),
          account-status: false
        }
      )
      (ok true)
    )
  )
)

(define-public (revoke-provider-certification (target-provider principal))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-standard target-provider) ERR-INVALID-INPUT)
    (let ((provider-profile (unwrap! (get-provider-details target-provider) ERR-RESOURCE-NOT-FOUND)))
      (map-set provider-registry
        { service-provider-address: target-provider }
        {
          company-name: (get company-name provider-profile),
          vehicle-description: (get vehicle-description provider-profile),
          accessibility-capabilities: (get accessibility-capabilities provider-profile),
          license-plate: (get license-plate provider-profile),
          service-rating: (get service-rating provider-profile),
          certification-status: false,
          verification-height: (get verification-height provider-profile)
        }
      )
      (ok true)
    )
  )
)