;; Yarn Dye Batch Coordinator
;; Document dye formulas, track color batches, manage inventory,
;; coordinate custom orders, and ensure color consistency

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-quantity (err u103))
(define-constant err-insufficient-inventory (err u104))
(define-constant err-order-completed (err u105))
(define-constant err-invalid-status (err u106))

;; Data Variables
(define-data-var formula-counter uint u0)
(define-data-var batch-counter uint u0)
(define-data-var inventory-counter uint u0)
(define-data-var order-counter uint u0)

;; Data Maps
(define-map dye-formulas
  { formula-id: uint }
  {
    creator: principal,
    color-name: (string-ascii 50),
    color-code: (string-ascii 20),
    colorants: (string-ascii 300),
    process-temp: uint,
    process-time: uint,
    ph-level: uint,
    fiber-type: (string-ascii 50),
    creation-date: uint,
    active: bool
  }
)

(define-map production-batches
  { batch-id: uint }
  {
    formula-id: uint,
    batch-number: (string-ascii 30),
    fiber-type: (string-ascii 50),
    fiber-weight: uint,
    actual-color: (string-ascii 100),
    variation-notes: (string-ascii 300),
    production-date: uint,
    dyer: principal,
    quality-rating: uint
  }
)

(define-map yarn-inventory
  { inventory-id: uint }
  {
    batch-id: uint,
    color-name: (string-ascii 50),
    fiber-composition: (string-ascii 100),
    weight-available: uint,
    location: (string-ascii 50),
    price-per-unit: uint,
    added-date: uint,
    last-updated: uint
  }
)

(define-map custom-orders
  { order-id: uint }
  {
    customer: principal,
    color-specification: (string-ascii 200),
    fiber-type: (string-ascii 50),
    quantity-requested: uint,
    formula-id: uint,
    batch-id: uint,
    order-date: uint,
    completion-date: uint,
    status: (string-ascii 20),
    special-instructions: (string-ascii 300)
  }
)

(define-map formula-adjustments
  { adjustment-id: uint }
  {
    original-formula-id: uint,
    new-formula-id: uint,
    adjustment-reason: (string-ascii 200),
    adjusted-by: principal,
    adjustment-date: uint
  }
)

(define-map authorized-dyers
  { dyer: principal }
  { authorized: bool }
)

(define-data-var adjustment-counter uint u0)

;; Private Functions
(define-private (is-authorized-dyer (user principal))
  (or
    (is-eq user contract-owner)
    (default-to false (get authorized (map-get? authorized-dyers { dyer: user })))
  )
)

;; Public Functions

;; Create a new dye formula
(define-public (create-dye-formula
    (color-name (string-ascii 50))
    (color-code (string-ascii 20))
    (colorants (string-ascii 300))
    (process-temp uint)
    (process-time uint)
    (ph-level uint)
    (fiber-type (string-ascii 50)))
  (let
    (
      (formula-id (+ (var-get formula-counter) u1))
    )
    (asserts! (is-authorized-dyer tx-sender) err-unauthorized)
    (map-set dye-formulas
      { formula-id: formula-id }
      {
        creator: tx-sender,
        color-name: color-name,
        color-code: color-code,
        colorants: colorants,
        process-temp: process-temp,
        process-time: process-time,
        ph-level: ph-level,
        fiber-type: fiber-type,
        creation-date: block-height,
        active: true
      }
    )
    (var-set formula-counter formula-id)
    (ok formula-id)
  )
)

;; Record a production batch
(define-public (record-batch
    (formula-id uint)
    (batch-number (string-ascii 30))
    (fiber-type (string-ascii 50))
    (fiber-weight uint)
    (actual-color (string-ascii 100))
    (variation-notes (string-ascii 300))
    (quality-rating uint))
  (let
    (
      (batch-id (+ (var-get batch-counter) u1))
    )
    (asserts! (is-authorized-dyer tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? dye-formulas { formula-id: formula-id })) err-not-found)
    (asserts! (> fiber-weight u0) err-invalid-quantity)
    (asserts! (<= quality-rating u10) err-invalid-status)
    (map-set production-batches
      { batch-id: batch-id }
      {
        formula-id: formula-id,
        batch-number: batch-number,
        fiber-type: fiber-type,
        fiber-weight: fiber-weight,
        actual-color: actual-color,
        variation-notes: variation-notes,
        production-date: block-height,
        dyer: tx-sender,
        quality-rating: quality-rating
      }
    )
    (var-set batch-counter batch-id)
    (ok batch-id)
  )
)

;; Add yarn to inventory
(define-public (add-to-inventory
    (batch-id uint)
    (color-name (string-ascii 50))
    (fiber-composition (string-ascii 100))
    (weight-available uint)
    (location (string-ascii 50))
    (price-per-unit uint))
  (let
    (
      (inventory-id (+ (var-get inventory-counter) u1))
    )
    (asserts! (is-authorized-dyer tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? production-batches { batch-id: batch-id })) err-not-found)
    (asserts! (> weight-available u0) err-invalid-quantity)
    (map-set yarn-inventory
      { inventory-id: inventory-id }
      {
        batch-id: batch-id,
        color-name: color-name,
        fiber-composition: fiber-composition,
        weight-available: weight-available,
        location: location,
        price-per-unit: price-per-unit,
        added-date: block-height,
        last-updated: block-height
      }
    )
    (var-set inventory-counter inventory-id)
    (ok inventory-id)
  )
)

;; Update inventory quantity
(define-public (update-inventory (inventory-id uint) (new-weight uint))
  (let
    (
      (inventory (unwrap! (map-get? yarn-inventory { inventory-id: inventory-id }) err-not-found))
    )
    (asserts! (is-authorized-dyer tx-sender) err-unauthorized)
    (map-set yarn-inventory
      { inventory-id: inventory-id }
      (merge inventory { weight-available: new-weight, last-updated: block-height })
    )
    (ok true)
  )
)

;; Create custom order
(define-public (create-custom-order
    (color-specification (string-ascii 200))
    (fiber-type (string-ascii 50))
    (quantity-requested uint)
    (special-instructions (string-ascii 300)))
  (let
    (
      (order-id (+ (var-get order-counter) u1))
    )
    (asserts! (> quantity-requested u0) err-invalid-quantity)
    (map-set custom-orders
      { order-id: order-id }
      {
        customer: tx-sender,
        color-specification: color-specification,
        fiber-type: fiber-type,
        quantity-requested: quantity-requested,
        formula-id: u0,
        batch-id: u0,
        order-date: block-height,
        completion-date: u0,
        status: "pending",
        special-instructions: special-instructions
      }
    )
    (var-set order-counter order-id)
    (ok order-id)
  )
)

;; Complete custom order
(define-public (complete-order (order-id uint) (formula-id uint) (batch-id uint))
  (let
    (
      (order (unwrap! (map-get? custom-orders { order-id: order-id }) err-not-found))
    )
    (asserts! (is-authorized-dyer tx-sender) err-unauthorized)
    (asserts! (is-eq (get status order) "pending") err-order-completed)
    (asserts! (is-some (map-get? dye-formulas { formula-id: formula-id })) err-not-found)
    (asserts! (is-some (map-get? production-batches { batch-id: batch-id })) err-not-found)
    (map-set custom-orders
      { order-id: order-id }
      (merge order {
        formula-id: formula-id,
        batch-id: batch-id,
        completion-date: block-height,
        status: "completed"
      })
    )
    (ok true)
  )
)

;; Record formula adjustment
(define-public (adjust-formula
    (original-formula-id uint)
    (new-formula-id uint)
    (adjustment-reason (string-ascii 200)))
  (let
    (
      (adjustment-id (+ (var-get adjustment-counter) u1))
    )
    (asserts! (is-authorized-dyer tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? dye-formulas { formula-id: original-formula-id })) err-not-found)
    (asserts! (is-some (map-get? dye-formulas { formula-id: new-formula-id })) err-not-found)
    (map-set formula-adjustments
      { adjustment-id: adjustment-id }
      {
        original-formula-id: original-formula-id,
        new-formula-id: new-formula-id,
        adjustment-reason: adjustment-reason,
        adjusted-by: tx-sender,
        adjustment-date: block-height
      }
    )
    (var-set adjustment-counter adjustment-id)
    (ok adjustment-id)
  )
)

;; Authorize dyer
(define-public (authorize-dyer (dyer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-dyers { dyer: dyer } { authorized: true })
    (ok true)
  )
)

;; Revoke dyer authorization
(define-public (revoke-dyer (dyer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-dyers { dyer: dyer } { authorized: false })
    (ok true)
  )
)

;; Deactivate formula
(define-public (deactivate-formula (formula-id uint))
  (let
    (
      (formula (unwrap! (map-get? dye-formulas { formula-id: formula-id }) err-not-found))
    )
    (asserts! (is-authorized-dyer tx-sender) err-unauthorized)
    (map-set dye-formulas
      { formula-id: formula-id }
      (merge formula { active: false })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get formula details
(define-read-only (get-formula (formula-id uint))
  (ok (unwrap! (map-get? dye-formulas { formula-id: formula-id }) err-not-found))
)

;; Get batch information
(define-read-only (get-batch-info (batch-id uint))
  (ok (unwrap! (map-get? production-batches { batch-id: batch-id }) err-not-found))
)

;; Get inventory status
(define-read-only (get-inventory-status (inventory-id uint))
  (ok (unwrap! (map-get? yarn-inventory { inventory-id: inventory-id }) err-not-found))
)

;; Get order details
(define-read-only (get-order-details (order-id uint))
  (ok (unwrap! (map-get? custom-orders { order-id: order-id }) err-not-found))
)

;; Get formula adjustment
(define-read-only (get-formula-adjustment (adjustment-id uint))
  (ok (unwrap! (map-get? formula-adjustments { adjustment-id: adjustment-id }) err-not-found))
)

;; Get counters
(define-read-only (get-formula-count)
  (ok (var-get formula-counter))
)

(define-read-only (get-batch-count)
  (ok (var-get batch-counter))
)

(define-read-only (get-inventory-count)
  (ok (var-get inventory-counter))
)

(define-read-only (get-order-count)
  (ok (var-get order-counter))
)

;; Check dyer authorization
(define-read-only (check-dyer-authorization (dyer principal))
  (ok (is-authorized-dyer dyer))
)

