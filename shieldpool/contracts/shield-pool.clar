;; Shield Pool - Decentralized Insurance Contract
;; Peer-to-peer insurance with automated claims and risk pooling

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-policy-expired (err u104))
(define-constant err-policy-inactive (err u105))
(define-constant err-claim-exists (err u106))
(define-constant err-insufficient-pool (err u107))
(define-constant err-already-voted (err u108))
(define-constant err-voting-closed (err u109))

;; Data Variables
(define-data-var policy-counter uint u0)
(define-data-var claim-counter uint u0)
(define-data-var pool-balance uint u0)
(define-data-var min-premium uint u1000000) ;; 1 STX minimum

;; Data Maps
(define-map policies
    uint
    {
        holder: principal,
        coverage-amount: uint,
        premium-paid: uint,
        coverage-type: (string-ascii 64),
        start-block: uint,
        end-block: uint,
        is-active: bool,
        claim-count: uint
    }
)

(define-map policy-details
    uint
    {
        description: (string-utf8 256),
        risk-category: (string-ascii 32),
        deductible: uint,
        terms: (string-ascii 256)
    }
)

(define-map claims
    uint
    {
        policy-id: uint,
        claimant: principal,
        amount-requested: uint,
        submitted-at: uint,
        status: (string-ascii 16),
        votes-for: uint,
        votes-against: uint,
        voting-deadline: uint,
        amount-paid: uint
    }
)

(define-map claim-evidence
    uint
    {
        evidence-hash: (buff 32),
        evidence-uri: (optional (string-ascii 256)),
        description: (string-utf8 512)
    }
)

(define-map claim-votes
    {claim-id: uint, voter: principal}
    bool
)

(define-map pool-contributors
    principal
    {
        total-contributed: uint,
        active-policies: uint,
        claims-paid: uint,
        contribution-date: uint
    }
)

(define-map holder-policies
    principal
    (list 20 uint)
)

;; Read-Only Functions
(define-read-only (get-policy (policy-id uint))
    (map-get? policies policy-id)
)

(define-read-only (get-policy-details (policy-id uint))
    (map-get? policy-details policy-id)
)

(define-read-only (get-claim (claim-id uint))
    (map-get? claims claim-id)
)

(define-read-only (get-claim-evidence (claim-id uint))
    (map-get? claim-evidence claim-id)
)

(define-read-only (has-voted (claim-id uint) (voter principal))
    (default-to false (map-get? claim-votes {claim-id: claim-id, voter: voter}))
)

(define-read-only (get-pool-contributor (contributor principal))
    (map-get? pool-contributors contributor)
)

(define-read-only (get-holder-policies (holder principal))
    (default-to (list) (map-get? holder-policies holder))
)

(define-read-only (get-pool-balance)
    (var-get pool-balance)
)

(define-read-only (get-total-policies)
    (var-get policy-counter)
)

(define-read-only (is-policy-valid (policy-id uint))
    (match (get-policy policy-id)
        policy (ok (and 
            (get is-active policy)
            (<= stacks-block-height (get end-block policy))
        ))
        (err err-not-found)
    )
)

;; Private Functions
(define-private (add-to-holder-policies (holder principal) (policy-id uint))
    (let ((current-list (default-to (list) (map-get? holder-policies holder))))
        (map-set holder-policies holder 
            (unwrap-panic (as-max-len? (append current-list policy-id) u20))
        )
    )
)

(define-private (calculate-premium (coverage-amount uint) (duration uint))
    (let ((base-rate (/ coverage-amount u100)))
        (+ base-rate (* duration u100))
    )
)

;; Public Functions
(define-public (create-policy
    (coverage-amount uint)
    (coverage-type (string-ascii 64))
    (duration uint)
    (description (string-utf8 256))
    (risk-category (string-ascii 32))
    (deductible uint)
    (terms (string-ascii 256))
)
    (let (
        (policy-id (+ (var-get policy-counter) u1))
        (premium (calculate-premium coverage-amount duration))
    )
        (asserts! (> coverage-amount u0) err-invalid-amount)
        (asserts! (> duration u0) err-invalid-amount)
        (asserts! (>= premium (var-get min-premium)) err-invalid-amount)
        
        (map-set policies policy-id {
            holder: tx-sender,
            coverage-amount: coverage-amount,
            premium-paid: premium,
            coverage-type: coverage-type,
            start-block: stacks-block-height,
            end-block: (+ stacks-block-height duration),
            is-active: true,
            claim-count: u0
        })
        
        (map-set policy-details policy-id {
            description: description,
            risk-category: risk-category,
            deductible: deductible,
            terms: terms
        })
        
        (match (get-pool-contributor tx-sender)
            contributor (map-set pool-contributors tx-sender
                (merge contributor {
                    total-contributed: (+ (get total-contributed contributor) premium),
                    active-policies: (+ (get active-policies contributor) u1)
                })
            )
            (map-set pool-contributors tx-sender {
                total-contributed: premium,
                active-policies: u1,
                claims-paid: u0,
                contribution-date: stacks-block-height
            })
        )
        
        (var-set pool-balance (+ (var-get pool-balance) premium))
        (add-to-holder-policies tx-sender policy-id)
        (var-set policy-counter policy-id)
        
        (ok policy-id)
    )
)

(define-public (submit-claim
    (policy-id uint)
    (amount-requested uint)
    (evidence-hash (buff 32))
    (evidence-uri (optional (string-ascii 256)))
    (evidence-description (string-utf8 512))
)
    (let (
        (policy (unwrap! (get-policy policy-id) err-not-found))
        (claim-id (+ (var-get claim-counter) u1))
    )
        (asserts! (is-eq tx-sender (get holder policy)) err-unauthorized)
        (asserts! (get is-active policy) err-policy-inactive)
        (asserts! (<= stacks-block-height (get end-block policy)) err-policy-expired)
        (asserts! (<= amount-requested (get coverage-amount policy)) err-invalid-amount)
        (asserts! (> amount-requested u0) err-invalid-amount)
        
        (map-set claims claim-id {
            policy-id: policy-id,
            claimant: tx-sender,
            amount-requested: amount-requested,
            submitted-at: stacks-block-height,
            status: "pending",
            votes-for: u0,
            votes-against: u0,
            voting-deadline: (+ stacks-block-height u144), ;; ~24 hours
            amount-paid: u0
        })
        
        (map-set claim-evidence claim-id {
            evidence-hash: evidence-hash,
            evidence-uri: evidence-uri,
            description: evidence-description
        })
        
        (map-set policies policy-id
            (merge policy {
                claim-count: (+ (get claim-count policy) u1)
            })
        )
        
        (var-set claim-counter claim-id)
        
        (ok claim-id)
    )
)

(define-public (vote-on-claim (claim-id uint) (vote-approve bool))
    (let (
        (claim (unwrap! (get-claim claim-id) err-not-found))
        (voter-contribution (unwrap! (get-pool-contributor tx-sender) err-unauthorized))
    )
        (asserts! (is-eq (get status claim) "pending") err-voting-closed)
        (asserts! (<= stacks-block-height (get voting-deadline claim)) err-voting-closed)
        (asserts! (not (has-voted claim-id tx-sender)) err-already-voted)
        (asserts! (> (get total-contributed voter-contribution) u0) err-unauthorized)
        
        (map-set claim-votes {claim-id: claim-id, voter: tx-sender} true)
        
        (map-set claims claim-id
            (merge claim {
                votes-for: (if vote-approve 
                    (+ (get votes-for claim) u1) 
                    (get votes-for claim)
                ),
                votes-against: (if vote-approve 
                    (get votes-against claim) 
                    (+ (get votes-against claim) u1)
                )
            })
        )
        
        (ok true)
    )
)

(define-public (process-claim (claim-id uint))
    (let (
        (claim (unwrap! (get-claim claim-id) err-not-found))
        (policy (unwrap! (get-policy (get policy-id claim)) err-not-found))
        (details (unwrap! (get-policy-details (get policy-id claim)) err-not-found))
        (payout-amount (if (>= (get amount-requested claim) (get deductible details))
            (- (get amount-requested claim) (get deductible details))
            u0
        ))
    )
        (asserts! (is-eq (get status claim) "pending") err-voting-closed)
        (asserts! (> stacks-block-height (get voting-deadline claim)) err-voting-closed)
        (asserts! (> (get votes-for claim) (get votes-against claim)) err-unauthorized)
        (asserts! (>= (var-get pool-balance) payout-amount) err-insufficient-pool)
        
        (map-set claims claim-id
            (merge claim {
                status: "approved",
                amount-paid: payout-amount
            })
        )
        
        (var-set pool-balance (- (var-get pool-balance) payout-amount))
        
        (match (get-pool-contributor (get claimant claim))
            contributor (map-set pool-contributors (get claimant claim)
                (merge contributor {
                    claims-paid: (+ (get claims-paid contributor) u1)
                })
            )
            true
        )
        
        (ok payout-amount)
    )
)

(define-public (reject-claim (claim-id uint))
    (let ((claim (unwrap! (get-claim claim-id) err-not-found)))
        (asserts! (is-eq (get status claim) "pending") err-voting-closed)
        (asserts! (> stacks-block-height (get voting-deadline claim)) err-voting-closed)
        (asserts! (> (get votes-against claim) (get votes-for claim)) err-unauthorized)
        
        (map-set claims claim-id
            (merge claim {status: "rejected"})
        )
        
        (ok true)
    )
)

(define-public (cancel-policy (policy-id uint))
    (let ((policy (unwrap! (get-policy policy-id) err-not-found)))
        (asserts! (is-eq tx-sender (get holder policy)) err-unauthorized)
        (asserts! (get is-active policy) err-policy-inactive)
        (asserts! (is-eq (get claim-count policy) u0) err-unauthorized)
        
        (map-set policies policy-id
            (merge policy {is-active: false})
        )
        
        (ok true)
    )
)

(define-public (update-min-premium (new-minimum uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-minimum u0) err-invalid-amount)
        (var-set min-premium new-minimum)
        (ok true)
    )
)
