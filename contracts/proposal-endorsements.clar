(define-constant err-not-found (err u500))
(define-constant err-already-endorsed (err u501))
(define-constant err-voting-ended (err u502))
(define-constant err-no-endorsement (err u503))
(define-constant err-already-claimed (err u504))
(define-constant err-proposal-failed (err u505))

(define-map proposal-endorsements {proposal-id: uint, endorser: principal} uint)
(define-map proposal-endorsement-count uint uint)
(define-map endorsement-bonus-claimed {proposal-id: uint, endorser: principal} bool)

(define-public (endorse-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (contract-call? .StoryWorld-DAO get-proposal proposal-id) err-not-found))
            (endorsement-key {proposal-id: proposal-id, endorser: tx-sender})
            (current-count (default-to u0 (map-get? proposal-endorsement-count proposal-id)))
        )
        (asserts! (<= stacks-block-height (get end-block proposal)) err-voting-ended)
        (asserts! (is-none (map-get? proposal-endorsements endorsement-key)) err-already-endorsed)
        
        (map-set proposal-endorsements endorsement-key stacks-block-height)
        (map-set proposal-endorsement-count proposal-id (+ current-count u1))
        (ok true)
    )
)

(define-public (claim-endorsement-bonus (proposal-id uint))
    (let
        (
            (endorsement-key {proposal-id: proposal-id, endorser: tx-sender})
            (bonus-key {proposal-id: proposal-id, endorser: tx-sender})
            (is-passed (contract-call? .StoryWorld-DAO is-proposal-passed proposal-id))
        )
        (asserts! (is-some (map-get? proposal-endorsements endorsement-key)) err-no-endorsement)
        (asserts! is-passed err-proposal-failed)
        (asserts! (is-none (map-get? endorsement-bonus-claimed bonus-key)) err-already-claimed)
        
        (map-set endorsement-bonus-claimed bonus-key true)
        (unwrap! (contract-call? .reputation-tracker award-proposal-submission tx-sender) err-proposal-failed)
        (ok true)
    )
)

(define-read-only (get-endorsement-count (proposal-id uint))
    (ok (default-to u0 (map-get? proposal-endorsement-count proposal-id)))
)

(define-read-only (has-endorsed (proposal-id uint) (member principal))
    (ok (is-some (map-get? proposal-endorsements {proposal-id: proposal-id, endorser: member})))
)

(define-read-only (get-endorsement-block (proposal-id uint) (member principal))
    (ok (map-get? proposal-endorsements {proposal-id: proposal-id, endorser: member}))
)

(define-read-only (can-claim-bonus (proposal-id uint) (member principal))
    (let
        (
            (endorsement-key {proposal-id: proposal-id, endorser: member})
            (bonus-key {proposal-id: proposal-id, endorser: member})
            (is-passed (contract-call? .StoryWorld-DAO is-proposal-passed proposal-id))
        )
        (ok (and 
            (is-some (map-get? proposal-endorsements endorsement-key))
            is-passed
            (is-none (map-get? endorsement-bonus-claimed bonus-key))))
    )
)
