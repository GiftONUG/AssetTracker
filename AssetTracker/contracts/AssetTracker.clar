;; AssetTracker - Blockchain-Based Asset Management System
;; A decentralized asset tracking platform secured by Bitcoin through Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-asset-not-found (err u101))
(define-constant err-unauthorized-access (err u102))
(define-constant err-asset-exists (err u103))
(define-constant err-invalid-state (err u104))

;; Data Variables
(define-data-var asset-counter uint u0)

;; Asset State Options
(define-constant STATE-REGISTERED u0)
(define-constant STATE-AVAILABLE u1)
(define-constant STATE-ASSIGNED u2)
(define-constant STATE-DISPATCHED u3)

;; Data Maps
(define-map tracked-assets
    { asset-id: uint }
    {
        identifier-code: (string-ascii 100),
        original-owner: principal,
        active-owner: principal,
        state: uint,
        registered-at: uint,
        modified-at: uint,
        storage-site: (string-ascii 100),
        asset-type: (string-ascii 100)
    }
)

(define-map activity-log
    { asset-id: uint, activity-id: uint }
    {
        operator: principal,
        state: uint,
        site: (string-ascii 100),
        timestamp: uint,
        notes: (string-ascii 256)
    }
)

(define-map activity-counter
    { asset-id: uint }
    { total-activities: uint }
)

(define-map authorized-operators
    { operator: principal, original-owner: principal }
    { authorized: bool }
)

;; Read-only functions
(define-read-only (get-tracked-asset (asset-id uint))
    (map-get? tracked-assets { asset-id: asset-id })
)

(define-read-only (get-activity (asset-id uint) (activity-id uint))
    (map-get? activity-log { asset-id: asset-id, activity-id: activity-id })
)

(define-read-only (get-activity-count (asset-id uint))
    (default-to { total-activities: u0 } (map-get? activity-counter { asset-id: asset-id }))
)

(define-read-only (is-operator-authorized (operator principal) (original-owner principal))
    (default-to false (get authorized (map-get? authorized-operators { operator: operator, original-owner: original-owner })))
)

;; Private functions
(define-private (log-activity (asset-id uint))
    (let
        (
            (current-count (get total-activities (get-activity-count asset-id)))
            (new-count (+ current-count u1))
        )
        (map-set activity-counter
            { asset-id: asset-id }
            { total-activities: new-count }
        )
        new-count
    )
)

;; Public functions
(define-public (register-asset (identifier-code (string-ascii 100)) (storage-site (string-ascii 100)) (asset-type (string-ascii 100)))
    (let
        (
            (asset-id (var-get asset-counter))
        )
        ;; Create tracked asset entry
        (map-set tracked-assets
            { asset-id: asset-id }
            {
                identifier-code: identifier-code,
                original-owner: tx-sender,
                active-owner: tx-sender,
                state: STATE-REGISTERED,
                registered-at: burn-block-height,
                modified-at: burn-block-height,
                storage-site: storage-site,
                asset-type: asset-type
            }
        )
        ;; Initialize activity counter
        (map-set activity-counter
            { asset-id: asset-id }
            { total-activities: u0 }
        )
        ;; Log initial activity
        (map-set activity-log
            { asset-id: asset-id, activity-id: u0 }
            {
                operator: tx-sender,
                state: STATE-REGISTERED,
                site: storage-site,
                timestamp: burn-block-height,
                notes: "Asset registered and added to tracking system"
            }
        )
        ;; Increment activity counter
        (log-activity asset-id)
        ;; Increment asset counter
        (var-set asset-counter (+ asset-id u1))
        (ok asset-id)
    )
)

(define-public (update-asset-state (asset-id uint) (new-state uint) (site (string-ascii 100)) (notes (string-ascii 256)))
    (let
        (
            (asset-data (unwrap! (get-tracked-asset asset-id) err-asset-not-found))
            (next-activity (get total-activities (get-activity-count asset-id)))
        )
        ;; Check if caller is active owner or authorized operator
        (asserts! (or 
            (is-eq tx-sender (get active-owner asset-data))
            (is-operator-authorized tx-sender (get original-owner asset-data))
        ) err-unauthorized-access)
        
        ;; Validate state
        (asserts! (<= new-state STATE-DISPATCHED) err-invalid-state)
        
        ;; Update tracked asset
        (map-set tracked-assets
            { asset-id: asset-id }
            (merge asset-data {
                state: new-state,
                modified-at: burn-block-height
            })
        )
        
        ;; Add activity log entry
        (map-set activity-log
            { asset-id: asset-id, activity-id: next-activity }
            {
                operator: tx-sender,
                state: new-state,
                site: site,
                timestamp: burn-block-height,
                notes: notes
            }
        )
        
        ;; Log activity
        (log-activity asset-id)
        (ok true)
    )
)

(define-public (transfer-ownership (asset-id uint) (new-owner principal) (site (string-ascii 100)) (notes (string-ascii 256)))
    (let
        (
            (asset-data (unwrap! (get-tracked-asset asset-id) err-asset-not-found))
            (next-activity (get total-activities (get-activity-count asset-id)))
        )
        ;; Check if caller is active owner or authorized operator
        (asserts! (or 
            (is-eq tx-sender (get active-owner asset-data))
            (is-operator-authorized tx-sender (get original-owner asset-data))
        ) err-unauthorized-access)
        
        ;; Update asset owner
        (map-set tracked-assets
            { asset-id: asset-id }
            (merge asset-data {
                active-owner: new-owner,
                modified-at: burn-block-height,
                state: STATE-ASSIGNED
            })
        )
        
        ;; Add activity log entry
        (map-set activity-log
            { asset-id: asset-id, activity-id: next-activity }
            {
                operator: new-owner,
                state: STATE-ASSIGNED,
                site: site,
                timestamp: burn-block-height,
                notes: notes
            }
        )
        
        ;; Log activity
        (log-activity asset-id)
        (ok true)
    )
)

(define-public (authorize-operator (operator principal))
    (begin
        (map-set authorized-operators
            { operator: operator, original-owner: tx-sender }
            { authorized: true }
        )
        (ok true)
    )
)

(define-public (revoke-operator (operator principal))
    (begin
        (map-set authorized-operators
            { operator: operator, original-owner: tx-sender }
            { authorized: false }
        )
        (ok true)
    )
)