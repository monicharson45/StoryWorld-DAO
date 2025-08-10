(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-insufficient-tokens (err u104))
(define-constant err-voting-ended (err u105))
(define-constant err-voting-active (err u106))

(define-fungible-token governance-token)

(define-data-var token-name (string-ascii 32) "StoryWorld")
(define-data-var token-symbol (string-ascii 10) "STORY")
(define-data-var next-proposal-id uint u1)

(define-map proposals uint {
    title: (string-utf8 100),
    description: (string-utf8 500),
    proposer: principal,
    votes-for: uint,
    votes-against: uint,
    end-block: uint,
    executed: bool
})

(define-map votes {proposal-id: uint, voter: principal} bool)
(define-map member-tokens principal uint)

(define-public (initialize)
    (begin
        (try! (ft-mint? governance-token u1000000 contract-owner))
        (map-set member-tokens contract-owner u1000000)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok (var-get token-name))
)

(define-read-only (get-symbol)
    (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
    (ok u6)
)

(define-read-only (get-balance (who principal))
    (ok (ft-get-balance governance-token who))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply governance-token))
)

(define-public (transfer (amount uint) (from principal) (to principal) (memo (optional (buff 34))))
    (begin
        (asserts! (or (is-eq from tx-sender) (is-eq from contract-caller)) err-unauthorized)
        (ft-transfer? governance-token amount from to)
    )
)

(define-public (mint-tokens (recipient principal) (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? governance-token amount recipient))
        (map-set member-tokens recipient 
            (+ (default-to u0 (map-get? member-tokens recipient)) amount))
        (ok true)
    )
)

(define-public (submit-proposal (title (string-utf8 100)) (description (string-utf8 500)) (voting-period uint))
    (let
        (
            (proposal-id (var-get next-proposal-id))
            (end-block (+ stacks-block-height voting-period))
        )
        (asserts! (> (ft-get-balance governance-token tx-sender) u0) err-insufficient-tokens)
        (map-set proposals proposal-id {
            title: title,
            description: description,
            proposer: tx-sender,
            votes-for: u0,
            votes-against: u0,
            end-block: end-block,
            executed: false
        })
        (var-set next-proposal-id (+ proposal-id u1))
        (ok proposal-id)
    )
)

(define-public (vote (proposal-id uint) (support bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (voter-balance (ft-get-balance governance-token tx-sender))
            (vote-key {proposal-id: proposal-id, voter: tx-sender})
        )
        (asserts! (> voter-balance u0) err-insufficient-tokens)
        (asserts! (is-none (map-get? votes vote-key)) err-already-voted)
        (asserts! (<= stacks-block-height (get end-block proposal)) err-voting-ended)
        
        (map-set votes vote-key true)
        (map-set proposals proposal-id 
            (merge proposal {
                votes-for: (if support 
                    (+ (get votes-for proposal) voter-balance) 
                    (get votes-for proposal)),
                votes-against: (if support 
                    (get votes-against proposal) 
                    (+ (get votes-against proposal) voter-balance))
            })
        )
        (ok true)
    )
)

(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
        )
        (asserts! (> stacks-block-height (get end-block proposal)) err-voting-active)
        (asserts! (not (get executed proposal)) err-unauthorized)
        (asserts! (> (get votes-for proposal) (get votes-against proposal)) err-unauthorized)
        
        (map-set proposals proposal-id (merge proposal {executed: true}))
        (ok true)
    )
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-proposal-count)
    (- (var-get next-proposal-id) u1)
)

(define-read-only (has-voted (proposal-id uint) (voter principal))
    (is-some (map-get? votes {proposal-id: proposal-id, voter: voter}))
)

(define-read-only (get-voting-power (member principal))
    (ft-get-balance governance-token member)
)

(define-read-only (is-proposal-passed (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (and 
            (> stacks-block-height (get end-block proposal))
            (> (get votes-for proposal) (get votes-against proposal)))
        false
    )
)

(define-public (delegate-tokens (to principal) (amount uint))
    (begin
        (asserts! (>= (ft-get-balance governance-token tx-sender) amount) err-insufficient-tokens)
        (try! (ft-transfer? governance-token amount tx-sender to))
        (ok true)
    )
)

(define-read-only (get-current-block)
    stacks-block-height
)

(define-read-only (get-contract-info)
    (ok {
        name: (var-get token-name),
        symbol: (var-get token-symbol),
        total-supply: (ft-get-supply governance-token),
        proposal-count: (- (var-get next-proposal-id) u1),
        contract-owner: contract-owner
    })
)
