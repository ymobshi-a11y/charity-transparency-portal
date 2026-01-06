;; Charity Fund Transparency Portal
;; A comprehensive system for tracking charitable donations with full transparency and auditability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-donor-not-found (err u104))
(define-constant err-allocation-not-found (err u105))
(define-constant err-withdrawal-not-found (err u106))
(define-constant err-admin-exists (err u107))
(define-constant err-admin-not-found (err u108))
(define-constant err-cannot-remove-owner (err u109))
(define-constant err-transfer-failed (err u110))
(define-constant err-donation-not-found (err u111))

;; Data Variables
(define-data-var total-donations-received uint u0)
(define-data-var total-funds-allocated uint u0)
(define-data-var total-funds-withdrawn uint u0)
(define-data-var donation-counter uint u0)
(define-data-var allocation-counter uint u0)
(define-data-var withdrawal-counter uint u0)
(define-data-var contract-balance uint u0)

;; Data Maps

;; Track administrator privileges
(define-map administrators principal bool)

;; Store donor information
(define-map donors
  principal
  {
    total-donated: uint,
    donation-count: uint,
    last-donation-block: uint
  }
)

;; Store individual donation records
(define-map donations
  uint
  {
    donor: principal,
    amount: uint,
    block-height: uint,
    timestamp: uint
  }
)

;; Store fund allocation records
(define-map allocations
  uint
  {
    purpose: (string-ascii 256),
    amount: uint,
    allocated-by: principal,
    block-height: uint,
    timestamp: uint
  }
)

;; Store withdrawal records
(define-map withdrawals
  uint
  {
    recipient: principal,
    amount: uint,
    purpose: (string-ascii 256),
    withdrawn-by: principal,
    block-height: uint,
    timestamp: uint
  }
)

;; Store donation references by donor
(define-map donor-donations
  { donor: principal, donation-index: uint }
  uint
)

;; Initialize contract owner as first administrator
(map-set administrators contract-owner true)

;; Private Functions

(define-private (is-contract-owner (caller principal))
  (is-eq caller contract-owner)
)

(define-private (is-admin (caller principal))
  (default-to false (map-get? administrators caller))
)

(define-private (update-contract-balance (amount uint) (is-addition bool))
  (if is-addition
    (var-set contract-balance (+ (var-get contract-balance) amount))
    (var-set contract-balance (- (var-get contract-balance) amount))
  )
)

;; Public Functions

;; Donate funds to the charity
(define-public (donate (amount uint))
  (let
    (
      (donor tx-sender)
      (current-donation-id (+ (var-get donation-counter) u1))
      (current-donor-info (default-to 
        { total-donated: u0, donation-count: u0, last-donation-block: u0 }
        (map-get? donors donor)
      ))
    )
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Transfer STX from donor to contract
    (match (stx-transfer? amount donor (as-contract tx-sender))
      success
        (begin
          ;; Update donation counter
          (var-set donation-counter current-donation-id)
          
          ;; Record the donation
          (map-set donations current-donation-id
            {
              donor: donor,
              amount: amount,
              block-height: stacks-block-height,
              timestamp: stacks-block-height
            }
          )
          
          ;; Update donor information
          (map-set donors donor
            {
              total-donated: (+ (get total-donated current-donor-info) amount),
              donation-count: (+ (get donation-count current-donor-info) u1),
              last-donation-block: stacks-block-height
            }
          )
          
          ;; Store donation reference
          (map-set donor-donations
            { donor: donor, donation-index: (get donation-count current-donor-info) }
            current-donation-id
          )
          
          ;; Update totals
          (var-set total-donations-received (+ (var-get total-donations-received) amount))
          (update-contract-balance amount true)
          
          (ok current-donation-id)
        )
      error err-transfer-failed
    )
  )
)

;; Allocate funds to a specific campaign or purpose
(define-public (allocate-funds (purpose (string-ascii 256)) (amount uint))
  (let
    (
      (caller tx-sender)
      (current-allocation-id (+ (var-get allocation-counter) u1))
      (current-balance (var-get contract-balance))
      (total-allocated (var-get total-funds-allocated))
    )
    (asserts! (is-admin caller) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= (+ total-allocated amount) current-balance) err-insufficient-balance)
    
    ;; Record the allocation
    (map-set allocations current-allocation-id
      {
        purpose: purpose,
        amount: amount,
        allocated-by: caller,
        block-height: stacks-block-height,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update counters
    (var-set allocation-counter current-allocation-id)
    (var-set total-funds-allocated (+ total-allocated amount))
    
    (ok current-allocation-id)
  )
)

;; Withdraw funds from the contract
(define-public (withdraw-funds (recipient principal) (amount uint) (purpose (string-ascii 256)))
  (let
    (
      (caller tx-sender)
      (current-withdrawal-id (+ (var-get withdrawal-counter) u1))
      (current-balance (var-get contract-balance))
    )
    (asserts! (is-admin caller) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount current-balance) err-insufficient-balance)
    
    ;; Transfer funds to recipient
    (match (as-contract (stx-transfer? amount tx-sender recipient))
      success
        (begin
          ;; Record the withdrawal
          (map-set withdrawals current-withdrawal-id
            {
              recipient: recipient,
              amount: amount,
              purpose: purpose,
              withdrawn-by: caller,
              block-height: stacks-block-height,
              timestamp: stacks-block-height
            }
          )
          
          ;; Update counters
          (var-set withdrawal-counter current-withdrawal-id)
          (var-set total-funds-withdrawn (+ (var-get total-funds-withdrawn) amount))
          (update-contract-balance amount false)
          
          (ok current-withdrawal-id)
        )
      error err-transfer-failed
    )
  )
)

;; Add a new administrator
(define-public (add-administrator (new-admin principal))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-contract-owner caller) err-owner-only)
    (asserts! (not (is-admin new-admin)) err-admin-exists)
    
    (map-set administrators new-admin true)
    (ok true)
  )
)

;; Remove an administrator
(define-public (remove-administrator (admin principal))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-contract-owner caller) err-owner-only)
    (asserts! (not (is-eq admin contract-owner)) err-cannot-remove-owner)
    (asserts! (is-admin admin) err-admin-not-found)
    
    (map-set administrators admin false)
    (ok true)
  )
)

;; Read-Only Functions

;; Get current contract balance
(define-read-only (get-balance)
  (ok (var-get contract-balance))
)

;; Get total donations received
(define-read-only (get-total-donations)
  (ok (var-get total-donations-received))
)

;; Get total funds allocated
(define-read-only (get-total-allocated)
  (ok (var-get total-funds-allocated))
)

;; Get total funds withdrawn
(define-read-only (get-total-withdrawn)
  (ok (var-get total-funds-withdrawn))
)

;; Get available funds (balance minus allocated)
(define-read-only (get-available-funds)
  (ok (- (var-get contract-balance) (var-get total-funds-allocated)))
)

;; Get donor information
(define-read-only (get-donor-info (donor principal))
  (ok (map-get? donors donor))
)

;; Get donation details
(define-read-only (get-donation-details (donation-id uint))
  (ok (map-get? donations donation-id))
)

;; Get allocation details
(define-read-only (get-allocation-details (allocation-id uint))
  (ok (map-get? allocations allocation-id))
)

;; Get withdrawal details
(define-read-only (get-withdrawal-details (withdrawal-id uint))
  (ok (map-get? withdrawals withdrawal-id))
)

;; Get donation count
(define-read-only (get-donation-count)
  (ok (var-get donation-counter))
)

;; Get allocation count
(define-read-only (get-allocation-count)
  (ok (var-get allocation-counter))
)

;; Get withdrawal count
(define-read-only (get-withdrawal-count)
  (ok (var-get withdrawal-counter))
)

;; Check if address is administrator
(define-read-only (is-administrator (address principal))
  (ok (is-admin address))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Get donation by donor and index
(define-read-only (get-donor-donation-id (donor principal) (donation-index uint))
  (ok (map-get? donor-donations { donor: donor, donation-index: donation-index }))
)

;; Calculate allocation percentage
(define-read-only (get-allocation-percentage)
  (let
    (
      (total-donated (var-get total-donations-received))
      (total-allocated (var-get total-funds-allocated))
    )
    (if (is-eq total-donated u0)
      (ok u0)
      (ok (/ (* total-allocated u100) total-donated))
    )
  )
)

;; Calculate withdrawal percentage
(define-read-only (get-withdrawal-percentage)
  (let
    (
      (total-donated (var-get total-donations-received))
      (total-withdrawn (var-get total-funds-withdrawn))
    )
    (if (is-eq total-donated u0)
      (ok u0)
      (ok (/ (* total-withdrawn u100) total-donated))
    )
  )
)

;; Get unallocated balance percentage
(define-read-only (get-unallocated-percentage)
  (let
    (
      (current-balance (var-get contract-balance))
      (total-allocated (var-get total-funds-allocated))
    )
    (if (is-eq current-balance u0)
      (ok u0)
      (ok (/ (* (- current-balance total-allocated) u100) current-balance))
    )
  )
)

;; Get allocation efficiency (allocated vs withdrawn)
(define-read-only (get-allocation-efficiency)
  (let
    (
      (total-allocated (var-get total-funds-allocated))
      (total-withdrawn (var-get total-funds-withdrawn))
    )
    (if (is-eq total-allocated u0)
      (ok u0)
      (ok (/ (* total-withdrawn u100) total-allocated))
    )
  )
)

;; Get complete financial summary
(define-read-only (get-financial-summary)
  (ok {
    total-donations: (var-get total-donations-received),
    total-allocated: (var-get total-funds-allocated),
    total-withdrawn: (var-get total-funds-withdrawn),
    current-balance: (var-get contract-balance),
    available-funds: (- (var-get contract-balance) (var-get total-funds-allocated)),
    donation-count: (var-get donation-counter),
    allocation-count: (var-get allocation-counter),
    withdrawal-count: (var-get withdrawal-counter)
  })
)

;; title: charity-transparency-portal
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

