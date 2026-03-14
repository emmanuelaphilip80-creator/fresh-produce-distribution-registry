;; title: fresh_produce_distribution_registry
;; version: 1.0.0
;; summary: Smart contract for Fresh Produce Distribution Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-QUANTITY u422)
(define-constant ERR-ALREADY-EXISTS u409)

(define-data-var distributor-count uint u0)
(define-data-var produce-count uint u0)

(define-map distributors
  { distributor-id: uint }
  { name: (string-ascii 100), address: principal, created-at: uint }
)

(define-map produce-batches
  { batch-id: uint }
  { produce-type: (string-ascii 50), quantity: uint, distributor-id: uint, status: (string-ascii 20), created-at: uint }
)

(define-map batch-tracking
  { batch-id: uint }
  { origin: (string-ascii 100), destination: (string-ascii 100), current-location: (string-ascii 100), delivery-date: uint }
)

(define-read-only (get-distributor (distributor-id uint))
  (map-get? distributors { distributor-id: distributor-id })
)

(define-read-only (get-produce-batch (batch-id uint))
  (map-get? produce-batches { batch-id: batch-id })
)

(define-read-only (get-batch-tracking (batch-id uint))
  (map-get? batch-tracking { batch-id: batch-id })
)

(define-public (register-distributor (name (string-ascii 100)))
  (let ((new-id (+ (var-get distributor-count) u1)))
    (map-set distributors
      { distributor-id: new-id }
      { name: name, address: tx-sender, created-at: burn-block-height }
    )
    (var-set distributor-count new-id)
    (ok new-id)
  )
)

(define-public (create-produce-batch (produce-type (string-ascii 50)) (quantity uint) (distributor-id uint))
  (if (is-eq quantity u0)
    (err ERR-INVALID-QUANTITY)
    (if (is-none (map-get? distributors { distributor-id: distributor-id }))
      (err ERR-NOT-FOUND)
      (let ((new-batch-id (+ (var-get produce-count) u1)))
        (map-set produce-batches
          { batch-id: new-batch-id }
          { produce-type: produce-type, quantity: quantity, distributor-id: distributor-id, status: "created", created-at: burn-block-height }
        )
        (var-set produce-count new-batch-id)
        (ok new-batch-id)
      )
    )
  )
)

(define-public (update-batch-status (batch-id uint) (new-status (string-ascii 20)))
  (match (map-get? produce-batches { batch-id: batch-id })
    batch (begin
      (map-set produce-batches
        { batch-id: batch-id }
        (merge batch { status: new-status })
      )
      (ok true)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-public (track-shipment (batch-id uint) (origin (string-ascii 100)) (destination (string-ascii 100)) (delivery-date uint))
  (match (map-get? produce-batches { batch-id: batch-id })
    batch (begin
      (map-set batch-tracking
        { batch-id: batch-id }
        { origin: origin, destination: destination, current-location: origin, delivery-date: delivery-date }
      )
      (ok true)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-public (update-location (batch-id uint) (current-location (string-ascii 100)))
  (match (map-get? batch-tracking { batch-id: batch-id })
    tracking (begin
      (map-set batch-tracking
        { batch-id: batch-id }
        (merge tracking { current-location: current-location })
      )
      (ok true)
    )
    (err ERR-NOT-FOUND)
  )
)
