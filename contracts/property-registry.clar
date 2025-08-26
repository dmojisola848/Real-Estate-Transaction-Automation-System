;; Property Registry Contract
;; Manages property ownership records and transfers

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-PROPERTY-NOT-FOUND (err u201))
(define-constant ERR-PROPERTY-EXISTS (err u202))
(define-constant ERR-INVALID-TRANSFER (err u203))
(define-constant ERR-PENDING-TRANSFER (err u204))

;; Data Variables
(define-data-var next-property-id uint u1)
(define-data-var registry-fee uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map properties
  { property-id: uint }
  {
    owner: principal,
    address: (string-ascii 200),
    legal-description: (string-ascii 500),
    assessed-value: uint,
    property-type: (string-ascii 50),
    square-footage: uint,
    created-at: uint,
    last-transfer: uint
  }
)

(define-map property-addresses
  { address: (string-ascii 200) }
  { property-id: uint }
)

(define-map pending-transfers
  { property-id: uint }
  {
    from-owner: principal,
    to-owner: principal,
    transaction-id: uint,
    initiated-at: uint,
    approved-by-seller: bool,
    approved-by-buyer: bool
  }
)

(define-map property-history
  { property-id: uint, transfer-index: uint }
  {
    previous-owner: principal,
    new-owner: principal,
    transfer-date: uint,
    transaction-id: uint,
    sale-price: uint
  }
)

(define-map property-transfer-counts
  { property-id: uint }
  { count: uint }
)

;; Public Functions

;; Register new property
(define-public (register-property
  (address (string-ascii 200))
  (legal-description (string-ascii 500))
  (assessed-value uint)
  (property-type (string-ascii 50))
  (square-footage uint))
  (let
    (
      (property-id (var-get next-property-id))
    )
    ;; Check if property address already exists
    (asserts! (is-none (map-get? property-addresses { address: address })) ERR-PROPERTY-EXISTS)

    ;; Pay registration fee
    (try! (stx-transfer? (var-get registry-fee) tx-sender CONTRACT-OWNER))

    ;; Register property
    (map-set properties
      { property-id: property-id }
      {
        owner: tx-sender,
        address: address,
        legal-description: legal-description,
        assessed-value: assessed-value,
        property-type: property-type,
        square-footage: square-footage,
        created-at: block-height,
        last-transfer: block-height
      }
    )

    ;; Map address to property ID
    (map-set property-addresses
      { address: address }
      { property-id: property-id }
    )

    ;; Initialize transfer count
    (map-set property-transfer-counts
      { property-id: property-id }
      { count: u0 }
    )

    ;; Update next property ID
    (var-set next-property-id (+ property-id u1))

    (ok property-id)
  )
)

;; Initiate property transfer
(define-public (initiate-transfer (property-id uint) (new-owner principal) (transaction-id uint))
  (let
    (
      (property-data (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner property-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? pending-transfers { property-id: property-id })) ERR-PENDING-TRANSFER)

    ;; Create pending transfer
    (map-set pending-transfers
      { property-id: property-id }
      {
        from-owner: tx-sender,
        to-owner: new-owner,
        transaction-id: transaction-id,
        initiated-at: block-height,
        approved-by-seller: true,
        approved-by-buyer: false
      }
    )

    (ok true)
  )
)

;; Approve transfer (buyer)
(define-public (approve-transfer (property-id uint))
  (let
    (
      (transfer-data (unwrap! (map-get? pending-transfers { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get to-owner transfer-data)) ERR-NOT-AUTHORIZED)

    ;; Update approval
    (map-set pending-transfers
      { property-id: property-id }
      (merge transfer-data { approved-by-buyer: true })
    )

    (ok true)
  )
)

;; Complete property transfer
(define-public (complete-transfer (property-id uint) (sale-price uint))
  (let
    (
      (property-data (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
      (transfer-data (unwrap! (map-get? pending-transfers { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
      (transfer-count-data (unwrap! (map-get? property-transfer-counts { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender (get from-owner transfer-data))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (asserts! (and (get approved-by-seller transfer-data)
                   (get approved-by-buyer transfer-data)) ERR-INVALID-TRANSFER)

    ;; Record transfer history
    (map-set property-history
      { property-id: property-id, transfer-index: (get count transfer-count-data) }
      {
        previous-owner: (get from-owner transfer-data),
        new-owner: (get to-owner transfer-data),
        transfer-date: block-height,
        transaction-id: (get transaction-id transfer-data),
        sale-price: sale-price
      }
    )

    ;; Update property ownership
    (map-set properties
      { property-id: property-id }
      (merge property-data {
        owner: (get to-owner transfer-data),
        last-transfer: block-height
      })
    )

    ;; Update transfer count
    (map-set property-transfer-counts
      { property-id: property-id }
      { count: (+ (get count transfer-count-data) u1) }
    )

    ;; Remove pending transfer
    (map-delete pending-transfers { property-id: property-id })

    (ok true)
  )
)

;; Cancel transfer
(define-public (cancel-transfer (property-id uint))
  (let
    (
      (transfer-data (unwrap! (map-get? pending-transfers { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender (get from-owner transfer-data))
                  (is-eq tx-sender (get to-owner transfer-data))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)

    ;; Remove pending transfer
    (map-delete pending-transfers { property-id: property-id })

    (ok true)
  )
)

;; Update property value
(define-public (update-assessed-value (property-id uint) (new-value uint))
  (let
    (
      (property-data (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender (get owner property-data))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)

    (map-set properties
      { property-id: property-id }
      (merge property-data { assessed-value: new-value })
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get property details
(define-read-only (get-property (property-id uint))
  (map-get? properties { property-id: property-id })
)

;; Get property by address
(define-read-only (get-property-by-address (address (string-ascii 200)))
  (match (map-get? property-addresses { address: address })
    property-ref (map-get? properties { property-id: (get property-id property-ref) })
    none
  )
)

;; Get pending transfer
(define-read-only (get-pending-transfer (property-id uint))
  (map-get? pending-transfers { property-id: property-id })
)

;; Get property history
(define-read-only (get-property-history (property-id uint) (transfer-index uint))
  (map-get? property-history { property-id: property-id, transfer-index: transfer-index })
)

;; Get transfer count
(define-read-only (get-transfer-count (property-id uint))
  (default-to u0 (get count (map-get? property-transfer-counts { property-id: property-id })))
)

;; Check property ownership
(define-read-only (is-property-owner (property-id uint) (owner principal))
  (match (map-get? properties { property-id: property-id })
    property-data (is-eq owner (get owner property-data))
    false
  )
)
