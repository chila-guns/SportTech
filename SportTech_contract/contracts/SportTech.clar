;; title: SportTech
;; version: 1.0.0
;; summary: Protocol for minting ownership claims on athletic training techniques and sports innovations
;; description: This contract allows users to register and claim ownership of athletic training techniques,
;; sports innovations, and methodologies. Each claim is represented as a unique NFT-like asset.

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-CLAIMED (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-INVALID-OWNER (err u103))
(define-constant ERR-TRANSFER-FAILED (err u104))

;; data vars
(define-data-var claim-id-nonce uint u0)
(define-data-var contract-paused bool false)

;; data maps
;; Store claim details
(define-map claims
    uint
    {
        owner: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        category: (string-ascii 50),
        timestamp: uint,
        verified: bool
    }
)

;; Store claim ownership
(define-map claim-owners
    { claim-id: uint }
    { owner: principal }
)

;; Store user's total claims
(define-map user-claim-count
    principal
    uint
)

;; Store claim hash to prevent duplicates
(define-map claim-hashes
    (buff 32)
    uint
)

;; public functions

;; Mint a new claim for athletic training technique or sports innovation
(define-public (mint-claim (title (string-ascii 100))
                          (description (string-utf8 500))
                          (category (string-ascii 50))
                          (claim-hash (buff 32)))
    (let
        (
            (new-claim-id (+ (var-get claim-id-nonce) u1))
            (caller tx-sender)
        )
        ;; Check if contract is paused
        (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)

        ;; Check if claim hash already exists
        (asserts! (is-none (map-get? claim-hashes claim-hash)) ERR-ALREADY-CLAIMED)

        ;; Store claim details
        (map-set claims new-claim-id {
            owner: caller,
            title: title,
            description: description,
            category: category,
            timestamp: stacks-block-height,
            verified: false
        })

        ;; Store claim ownership
        (map-set claim-owners { claim-id: new-claim-id } { owner: caller })

        ;; Store claim hash
        (map-set claim-hashes claim-hash new-claim-id)

        ;; Update user claim count
        (map-set user-claim-count
            caller
            (+ (default-to u0 (map-get? user-claim-count caller)) u1)
        )

        ;; Increment nonce
        (var-set claim-id-nonce new-claim-id)

        (ok new-claim-id)
    )
)

;; Transfer claim ownership to another principal
(define-public (transfer-claim (claim-id uint) (new-owner principal))
    (let
        (
            (claim-data (unwrap! (map-get? claims claim-id) ERR-NOT-FOUND))
            (current-owner (get owner claim-data))
        )
        ;; Verify caller is the current owner
        (asserts! (is-eq tx-sender current-owner) ERR-NOT-AUTHORIZED)

        ;; Update claim owner in claims map
        (map-set claims claim-id (merge claim-data { owner: new-owner }))

        ;; Update claim-owners map
        (map-set claim-owners { claim-id: claim-id } { owner: new-owner })

        ;; Update claim counts
        (map-set user-claim-count
            current-owner
            (- (default-to u0 (map-get? user-claim-count current-owner)) u1)
        )
        (map-set user-claim-count
            new-owner
            (+ (default-to u0 (map-get? user-claim-count new-owner)) u1)
        )

        (ok true)
    )
)

;; Verify a claim (only contract owner can do this)
(define-public (verify-claim (claim-id uint))
    (let
        (
            (claim-data (unwrap! (map-get? claims claim-id) ERR-NOT-FOUND))
        )
        ;; Only contract owner can verify
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

        ;; Update verification status
        (map-set claims claim-id (merge claim-data { verified: true }))

        (ok true)
    )
)

;; Pause/unpause the contract (only contract owner)
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set contract-paused paused)
        (ok true)
    )
)

;; read only functions

;; Get claim details by ID
(define-read-only (get-claim (claim-id uint))
    (ok (map-get? claims claim-id))
)

;; Get claim owner
(define-read-only (get-claim-owner (claim-id uint))
    (ok (map-get? claim-owners { claim-id: claim-id }))
)

;; Get user's total claim count
(define-read-only (get-user-claim-count (user principal))
    (ok (default-to u0 (map-get? user-claim-count user)))
)

;; Get current claim ID nonce
(define-read-only (get-claim-id-nonce)
    (ok (var-get claim-id-nonce))
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

;; Check if a claim exists
(define-read-only (claim-exists (claim-id uint))
    (ok (is-some (map-get? claims claim-id)))
)

;; Verify if a user owns a specific claim
(define-read-only (is-claim-owner (claim-id uint) (user principal))
    (match (map-get? claims claim-id)
        claim (ok (is-eq (get owner claim) user))
        (ok false)
    )
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok CONTRACT-OWNER)
)
