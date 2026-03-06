;; EquipAid - Relief Equipment Registry Smart Contract
;; Prevents fraud in humanitarian logistics by maintaining immutable equipment records

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-condition (err u105))
(define-constant err-not-org-member (err u106))
(define-constant err-org-not-verified (err u107))
(define-constant err-invalid-transfer (err u108))
(define-constant err-equipment-in-transit (err u109))
(define-constant err-invalid-quantity (err u110))

;; Equipment Status Constants
(define-constant status-registered u1)
(define-constant status-in-storage u2)
(define-constant status-in-transit u3)
(define-constant status-deployed u4)
(define-constant status-maintenance u5)
(define-constant status-damaged u6)
(define-constant status-lost u7)
(define-constant status-retired u8)

;; Equipment Condition Constants
(define-constant condition-new u1)
(define-constant condition-excellent u2)
(define-constant condition-good u3)
(define-constant condition-fair u4)
(define-constant condition-poor u5)
(define-constant condition-unusable u6)

;; Data Variables
(define-data-var equipment-nonce uint u0)
(define-data-var organization-nonce uint u0)
(define-data-var transfer-nonce uint u0)
(define-data-var total-equipment-value uint u0)

;; Data Maps

;; Equipment Registry - stores all equipment details
(define-map equipment-registry
  uint
  {
    equipment-type: (string-ascii 50),
    description: (string-ascii 200),
    quantity: uint,
    unit-value: uint,
    condition: uint,
    status: uint,
    current-owner: principal,
    current-location: (string-ascii 100),
    donor: principal,
    registered-at: uint,
    last-updated: uint,
    serial-number: (string-ascii 50),
    manufacturer: (string-ascii 50),
    category: (string-ascii 30)
  }
)

;; Organization Registry - stores verified humanitarian organizations
(define-map organization-registry
  uint
  {
    org-name: (string-ascii 100),
    org-address: principal,
    registration-number: (string-ascii 50),
    country: (string-ascii 50),
    verified: bool,
    registered-at: uint,
    total-equipment-handled: uint,
    reputation-score: uint
  }
)

;; Principal to Organization ID mapping
(define-map principal-to-org
  principal
  uint
)

;; Transfer History - maintains complete chain of custody
(define-map transfer-history
  uint
  {
    equipment-id: uint,
    from-org: uint,
    to-org: uint,
    transfer-date: uint,
    from-location: (string-ascii 100),
    to-location: (string-ascii 100),
    condition-at-transfer: uint,
    notes: (string-ascii 200),
    initiated-by: principal,
    completed: bool
  }
)

;; Equipment Transfer Index - maps equipment to its transfers
(define-map equipment-transfers
  uint
  (list 50 uint)
)

;; Status Update Log - tracks all status changes
(define-map status-updates
  { equipment-id: uint, update-index: uint }
  {
    old-status: uint,
    new-status: uint,
    updated-at: uint,
    updated-by: principal,
    notes: (string-ascii 200)
  }
)

;; Equipment status update counter
(define-map equipment-update-count
  uint
  uint
)

;; Organization verification requests
(define-map verification-requests
  uint
  {
    requesting-org: uint,
    requested-at: uint,
    approved: bool,
    approved-by: (optional principal)
  }
)

;; Read-only functions

;; Get equipment details by ID
(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment-registry equipment-id)
)

;; Get organization details by ID
(define-read-only (get-organization (org-id uint))
  (map-get? organization-registry org-id)
)

;; Get organization ID for a principal
(define-read-only (get-organization-by-principal (org-address principal))
  (map-get? principal-to-org org-address)
)

;; Get transfer details
(define-read-only (get-transfer (transfer-id uint))
  (map-get? transfer-history transfer-id)
)

;; Get all transfers for equipment
(define-read-only (get-equipment-transfers (equipment-id uint))
  (default-to (list) (map-get? equipment-transfers equipment-id))
)

;; Get status update for equipment
(define-read-only (get-status-update (equipment-id uint) (update-index uint))
  (map-get? status-updates { equipment-id: equipment-id, update-index: update-index })
)

;; Get total number of status updates for equipment
(define-read-only (get-update-count (equipment-id uint))
  (default-to u0 (map-get? equipment-update-count equipment-id))
)

;; Get current equipment nonce
(define-read-only (get-equipment-nonce)
  (var-get equipment-nonce)
)

;; Get current organization nonce
(define-read-only (get-organization-nonce)
  (var-get organization-nonce)
)

;; Get total equipment value in system
(define-read-only (get-total-equipment-value)
  (var-get total-equipment-value)
)

;; Check if principal is contract owner
(define-read-only (is-contract-owner (address principal))
  (is-eq address contract-owner)
)

;; Check if organization is verified
(define-read-only (is-organization-verified (org-id uint))
  (match (map-get? organization-registry org-id)
    org-data (get verified org-data)
    false
  )
)

;; Public functions

;; Register a new organization
(define-public (register-organization 
    (org-name (string-ascii 100))
    (registration-number (string-ascii 50))
    (country (string-ascii 50)))
  (let
    (
      (org-id (+ (var-get organization-nonce) u1))
      (existing-org (map-get? principal-to-org tx-sender))
    )
    (asserts! (is-none existing-org) err-already-exists)
    (map-set organization-registry org-id
      {
        org-name: org-name,
        org-address: tx-sender,
        registration-number: registration-number,
        country: country,
        verified: false,
        registered-at: stacks-block-height,
        total-equipment-handled: u0,
        reputation-score: u100
      }
    )
    (map-set principal-to-org tx-sender org-id)
    (var-set organization-nonce org-id)
    (ok org-id)
  )
)

;; Verify an organization (owner only)
(define-public (verify-organization (org-id uint))
  (let
    (
      (org-data (unwrap! (map-get? organization-registry org-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set organization-registry org-id
      (merge org-data { verified: true })
    )
    (ok true)
  )
)

;; Register new equipment
(define-public (register-equipment
    (equipment-type (string-ascii 50))
    (description (string-ascii 200))
    (quantity uint)
    (unit-value uint)
    (condition uint)
    (location (string-ascii 100))
    (serial-number (string-ascii 50))
    (manufacturer (string-ascii 50))
    (category (string-ascii 30)))
  (let
    (
      (equipment-id (+ (var-get equipment-nonce) u1))
      (org-id (unwrap! (map-get? principal-to-org tx-sender) err-not-org-member))
      (org-data (unwrap! (map-get? organization-registry org-id) err-not-found))
      (total-value (* quantity unit-value))
    )
    (asserts! (get verified org-data) err-org-not-verified)
    (asserts! (> quantity u0) err-invalid-quantity)
    (asserts! (and (>= condition condition-new) (<= condition condition-unusable)) err-invalid-condition)
    
    (map-set equipment-registry equipment-id
      {
        equipment-type: equipment-type,
        description: description,
        quantity: quantity,
        unit-value: unit-value,
        condition: condition,
        status: status-registered,
        current-owner: tx-sender,
        current-location: location,
        donor: tx-sender,
        registered-at: stacks-block-height,
        last-updated: stacks-block-height,
        serial-number: serial-number,
        manufacturer: manufacturer,
        category: category
      }
    )
    
    (map-set equipment-update-count equipment-id u0)
    (map-set equipment-transfers equipment-id (list))
    (var-set equipment-nonce equipment-id)
    (var-set total-equipment-value (+ (var-get total-equipment-value) total-value))
    
    (ok equipment-id)
  )
)

;; Update equipment status
(define-public (update-equipment-status
    (equipment-id uint)
    (new-status uint)
    (notes (string-ascii 200)))
  (let
    (
      (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
      (org-id (unwrap! (map-get? principal-to-org tx-sender) err-not-org-member))
      (update-count (default-to u0 (map-get? equipment-update-count equipment-id)))
      (new-count (+ update-count u1))
    )
    (asserts! (is-eq (get current-owner equipment) tx-sender) err-unauthorized)
    (asserts! (and (>= new-status status-registered) (<= new-status status-retired)) err-invalid-status)
    
    (map-set status-updates
      { equipment-id: equipment-id, update-index: new-count }
      {
        old-status: (get status equipment),
        new-status: new-status,
        updated-at: stacks-block-height,
        updated-by: tx-sender,
        notes: notes
      }
    )
    
    (map-set equipment-registry equipment-id
      (merge equipment 
        { 
          status: new-status,
          last-updated: stacks-block-height
        }
      )
    )
    
    (map-set equipment-update-count equipment-id new-count)
    (ok true)
  )
)

;; Update equipment condition
(define-public (update-equipment-condition
    (equipment-id uint)
    (new-condition uint))
  (let
    (
      (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
      (org-id (unwrap! (map-get? principal-to-org tx-sender) err-not-org-member))
    )
    (asserts! (is-eq (get current-owner equipment) tx-sender) err-unauthorized)
    (asserts! (and (>= new-condition condition-new) (<= new-condition condition-unusable)) err-invalid-condition)
    
    (map-set equipment-registry equipment-id
      (merge equipment 
        { 
          condition: new-condition,
          last-updated: stacks-block-height
        }
      )
    )
    (ok true)
  )
)

;; Initiate equipment transfer
(define-public (initiate-transfer
    (equipment-id uint)
    (to-org-id uint)
    (to-location (string-ascii 100))
    (notes (string-ascii 200)))
  (let
    (
      (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
      (from-org-id (unwrap! (map-get? principal-to-org tx-sender) err-not-org-member))
      (to-org (unwrap! (map-get? organization-registry to-org-id) err-not-found))
      (transfer-id (+ (var-get transfer-nonce) u1))
      (current-transfers (default-to (list) (map-get? equipment-transfers equipment-id)))
    )
    (asserts! (is-eq (get current-owner equipment) tx-sender) err-unauthorized)
    (asserts! (get verified to-org) err-org-not-verified)
    (asserts! (not (is-eq (get status equipment) status-in-transit)) err-equipment-in-transit)
    
    (map-set transfer-history transfer-id
      {
        equipment-id: equipment-id,
        from-org: from-org-id,
        to-org: to-org-id,
        transfer-date: stacks-block-height,
        from-location: (get current-location equipment),
        to-location: to-location,
        condition-at-transfer: (get condition equipment),
        notes: notes,
        initiated-by: tx-sender,
        completed: false
      }
    )
    
    (map-set equipment-registry equipment-id
      (merge equipment 
        { 
          status: status-in-transit,
          last-updated: stacks-block-height
        }
      )
    )
    
    (match (as-max-len? (append current-transfers transfer-id) u50)
      new-list (map-set equipment-transfers equipment-id new-list)
      false
    )
    
    (var-set transfer-nonce transfer-id)
    (ok transfer-id)
  )
)

;; Complete equipment transfer
(define-public (complete-transfer (transfer-id uint))
  (let
    (
      (transfer (unwrap! (map-get? transfer-history transfer-id) err-not-found))
      (to-org (unwrap! (map-get? organization-registry (get to-org transfer)) err-not-found))
      (equipment-id (get equipment-id transfer))
      (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get org-address to-org)) err-unauthorized)
    (asserts! (not (get completed transfer)) err-invalid-transfer)
    
    (map-set transfer-history transfer-id
      (merge transfer { completed: true })
    )
    
    (map-set equipment-registry equipment-id
      (merge equipment
        {
          current-owner: tx-sender,
          current-location: (get to-location transfer),
          status: status-in-storage,
          last-updated: stacks-block-height
        }
      )
    )
    
    (map-set organization-registry (get to-org transfer)
      (merge to-org
        {
          total-equipment-handled: (+ (get total-equipment-handled to-org) u1)
        }
      )
    )
    
    (ok true)
  )
)

;; Update equipment location
(define-public (update-location
    (equipment-id uint)
    (new-location (string-ascii 100)))
  (let
    (
      (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner equipment) tx-sender) err-unauthorized)
    
    (map-set equipment-registry equipment-id
      (merge equipment
        {
          current-location: new-location,
          last-updated: stacks-block-height
        }
      )
    )
    (ok true)
  )
)

;; Report equipment as lost
(define-public (report-lost (equipment-id uint) (notes (string-ascii 200)))
  (let
    (
      (equipment (unwrap! (map-get? equipment-registry equipment-id) err-not-found))
      (org-id (unwrap! (map-get? principal-to-org tx-sender) err-not-org-member))
      (org-data (unwrap! (map-get? organization-registry org-id) err-not-found))
    )
    (asserts! (is-eq (get current-owner equipment) tx-sender) err-unauthorized)
    
    (try! (update-equipment-status equipment-id status-lost notes))
    
    (map-set organization-registry org-id
      (merge org-data
        {
          reputation-score: (if (> (get reputation-score org-data) u10)
            (- (get reputation-score org-data) u10)
            u0
          )
        }
      )
    )
    (ok true)
  )
)

;; Update organization reputation (owner only)
(define-public (adjust-reputation (org-id uint) (new-score uint))
  (let
    (
      (org-data (unwrap! (map-get? organization-registry org-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-score u1000) err-invalid-status)
    
    (map-set organization-registry org-id
      (merge org-data { reputation-score: new-score })
    )
    (ok true)
  )
)

;; title: relief-equipment-registry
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

