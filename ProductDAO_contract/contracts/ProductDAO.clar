;; title: ProductDAO
;; version: 1.0.0
;; summary: Feature prioritization protocol driven by user token holders
;; description: A DAO that allows token holders to propose and vote on product features

;; traits
;;

;; token definitions
(define-fungible-token governance-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-enough-tokens (err u101))
(define-constant err-feature-not-found (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-feature-already-exists (err u104))
(define-constant err-invalid-feature (err u105))
(define-constant err-voting-closed (err u106))
(define-constant err-unauthorized (err u107))

(define-constant min-tokens-to-propose u100)
(define-constant initial-token-supply u1000000)

;; data vars
(define-data-var feature-id-nonce uint u0)
(define-data-var total-features uint u0)

;; data maps
(define-map features
    { feature-id: uint }
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        proposer: principal,
        votes: uint,
        status: (string-ascii 20),
        created-at: uint
    }
)

(define-map feature-votes
    { feature-id: uint, voter: principal }
    { vote-weight: uint }
)

(define-map user-vote-power
    { user: principal }
    { total-votes-cast: uint }
)

;; private functions
(define-private (get-next-feature-id)
    (let ((current-id (var-get feature-id-nonce)))
        (var-set feature-id-nonce (+ current-id u1))
        current-id
    )
)

;; read only functions
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance governance-token account))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply governance-token))
)

(define-read-only (get-feature (feature-id uint))
    (ok (map-get? features { feature-id: feature-id }))
)

(define-read-only (get-total-features)
    (ok (var-get total-features))
)

(define-read-only (get-user-vote (feature-id uint) (voter principal))
    (ok (map-get? feature-votes { feature-id: feature-id, voter: voter }))
)

(define-read-only (has-voted (feature-id uint) (voter principal))
    (ok (is-some (map-get? feature-votes { feature-id: feature-id, voter: voter })))
)

(define-read-only (get-voting-power (user principal))
    (ok (ft-get-balance governance-token user))
)

;; public functions

;; Initialize the contract and mint initial tokens to contract owner
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? governance-token initial-token-supply contract-owner))
        (ok true)
    )
)

;; Transfer governance tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-unauthorized)
        (try! (ft-transfer? governance-token amount sender recipient))
        (print { type: "transfer", amount: amount, sender: sender, recipient: recipient, memo: memo })
        (ok true)
    )
)

;; Mint additional tokens (owner only)
(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? governance-token amount recipient))
        (ok true)
    )
)

;; Propose a new feature
(define-public (propose-feature (title (string-ascii 100)) (description (string-ascii 500)))
    (let
        (
            (proposer-balance (ft-get-balance governance-token tx-sender))
            (new-feature-id (get-next-feature-id))
        )
        (asserts! (>= proposer-balance min-tokens-to-propose) err-not-enough-tokens)
        (asserts! (> (len title) u0) err-invalid-feature)

        (map-set features
            { feature-id: new-feature-id }
            {
                title: title,
                description: description,
                proposer: tx-sender,
                votes: u0,
                status: "active",
                created-at: stacks-block-height
            }
        )
        (var-set total-features (+ (var-get total-features) u1))
        (print { type: "feature-proposed", feature-id: new-feature-id, title: title, proposer: tx-sender })
        (ok new-feature-id)
    )
)

;; Vote on a feature
(define-public (vote-on-feature (feature-id uint))
    (let
        (
            (voter-balance (ft-get-balance governance-token tx-sender))
            (feature-data (unwrap! (map-get? features { feature-id: feature-id }) err-feature-not-found))
            (current-votes (get votes feature-data))
        )
        (asserts! (> voter-balance u0) err-not-enough-tokens)
        (asserts! (is-eq (get status feature-data) "active") err-voting-closed)
        (asserts! (is-none (map-get? feature-votes { feature-id: feature-id, voter: tx-sender })) err-already-voted)

        ;; Record the vote
        (map-set feature-votes
            { feature-id: feature-id, voter: tx-sender }
            { vote-weight: voter-balance }
        )

        ;; Update feature vote count
        (map-set features
            { feature-id: feature-id }
            (merge feature-data { votes: (+ current-votes voter-balance) })
        )

        (print { type: "vote-cast", feature-id: feature-id, voter: tx-sender, vote-weight: voter-balance })
        (ok true)
    )
)

;; Update feature status (owner only)
(define-public (update-feature-status (feature-id uint) (new-status (string-ascii 20)))
    (let
        (
            (feature-data (unwrap! (map-get? features { feature-id: feature-id }) err-feature-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set features
            { feature-id: feature-id }
            (merge feature-data { status: new-status })
        )

        (print { type: "status-updated", feature-id: feature-id, new-status: new-status })
        (ok true)
    )
)

;; Close voting on a feature (owner only)
(define-public (close-voting (feature-id uint))
    (update-feature-status feature-id "closed")
)

;; Mark feature as implemented (owner only)
(define-public (mark-implemented (feature-id uint))
    (update-feature-status feature-id "implemented")
)
