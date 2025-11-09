(define-constant err-not-found (err u400))
(define-constant err-already-claimed (err u401))
(define-constant err-voting-active (err u402))
(define-constant err-proposal-failed (err u403))
(define-constant err-no-stake (err u404))
(define-constant err-not-voter (err u405))
(define-constant err-insufficient-balance (err u406))

(define-data-var next-reward-id uint u1)

(define-map reward-pools uint {
    proposal-id: uint,
    creator: principal,
    total-stake: uint,
    claimed-amount: uint,
    total-votes-for: uint
})

(define-map voter-claims {reward-id: uint, voter: principal} bool)

(define-public (create-reward-pool (proposal-id uint) (stake-amount uint))
    (let
        (
            (reward-id (var-get next-reward-id))
            (creator-balance (unwrap-panic 
                (contract-call? .StoryWorld-DAO get-balance tx-sender)))
        )
        (asserts! (>= creator-balance stake-amount) err-insufficient-balance)
        (try! (contract-call? .StoryWorld-DAO transfer stake-amount tx-sender (as-contract tx-sender) none))
        (map-set reward-pools reward-id {
            proposal-id: proposal-id,
            creator: tx-sender,
            total-stake: stake-amount,
            claimed-amount: u0,
            total-votes-for: u0
        })
        (var-set next-reward-id (+ reward-id u1))
        (ok reward-id)
    )
)

(define-public (claim-voter-reward (reward-id uint))
    (let
        (
            (pool (unwrap! (map-get? reward-pools reward-id) err-not-found))
            (proposal-id (get proposal-id pool))
            (proposal (unwrap! (contract-call? .StoryWorld-DAO get-proposal proposal-id) err-not-found))
            (voter-power (unwrap! (contract-call? .StoryWorld-DAO get-balance tx-sender) err-not-found))
            (has-voted (contract-call? .StoryWorld-DAO has-voted proposal-id tx-sender))
            (is-passed (contract-call? .StoryWorld-DAO is-proposal-passed proposal-id))
        )
        (asserts! has-voted err-not-voter)
        (asserts! is-passed err-proposal-failed)
        (asserts! (> (get total-stake pool) u0) err-no-stake)
        (asserts! (is-none (map-get? voter-claims {reward-id: reward-id, voter: tx-sender})) err-already-claimed)
        (asserts! (> (var-get next-reward-id) reward-id) err-not-found)
        
        (let
            (
                (total-votes (get votes-for proposal))
                (reward-share (/ (* (get total-stake pool) voter-power) total-votes))
            )
            (map-set voter-claims {reward-id: reward-id, voter: tx-sender} true)
            (map-set reward-pools reward-id 
                (merge pool {claimed-amount: (+ (get claimed-amount pool) reward-share)}))
            (as-contract (contract-call? .StoryWorld-DAO transfer reward-share tx-sender tx-sender none))
        )
    )
)

(define-read-only (get-reward-pool (reward-id uint))
    (ok (map-get? reward-pools reward-id))
)

(define-read-only (has-claimed (reward-id uint) (voter principal))
    (ok (default-to false (map-get? voter-claims {reward-id: reward-id, voter: voter})))
)

(define-read-only (calculate-voter-reward (reward-id uint) (voter principal))
    (match (map-get? reward-pools reward-id)
        pool (match (contract-call? .StoryWorld-DAO get-proposal (get proposal-id pool))
            proposal (let
                (
                    (voter-power (unwrap-panic (contract-call? .StoryWorld-DAO get-balance voter)))
                    (total-votes (get votes-for proposal))
                )
                (ok (if (> total-votes u0)
                    (/ (* (get total-stake pool) voter-power) total-votes)
                    u0))
            )
            (err err-not-found)
        )
        (err err-not-found)
    )
)
