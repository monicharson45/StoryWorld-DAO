(define-constant err-unauthorized (err u200))
(define-constant err-not-found (err u201))
(define-constant contract-owner tx-sender)

(define-data-var total-reputation uint u0)

(define-map member-reputation principal uint)
(define-map member-stats principal {
    proposals-submitted: uint,
    votes-cast: uint,
    proposals-passed: uint,
    last-activity-block: uint
})

(define-public (award-proposal-submission (member principal))
    (let
        (
            (current-rep (default-to u0 (map-get? member-reputation member)))
            (current-stats (default-to {proposals-submitted: u0, votes-cast: u0, proposals-passed: u0, last-activity-block: u0} 
                                        (map-get? member-stats member)))
        )
        (map-set member-reputation member (+ current-rep u10))
        (map-set member-stats member 
            (merge current-stats {
                proposals-submitted: (+ (get proposals-submitted current-stats) u1),
                last-activity-block: stacks-block-height
            }))
        (var-set total-reputation (+ (var-get total-reputation) u10))
        (ok true)
    )
)

(define-public (award-vote-cast (member principal))
    (let
        (
            (current-rep (default-to u0 (map-get? member-reputation member)))
            (current-stats (default-to {proposals-submitted: u0, votes-cast: u0, proposals-passed: u0, last-activity-block: u0} 
                                        (map-get? member-stats member)))
        )
        (map-set member-reputation member (+ current-rep u3))
        (map-set member-stats member 
            (merge current-stats {
                votes-cast: (+ (get votes-cast current-stats) u1),
                last-activity-block: stacks-block-height
            }))
        (var-set total-reputation (+ (var-get total-reputation) u3))
        (ok true)
    )
)

(define-public (award-proposal-passed (member principal))
    (let
        (
            (current-rep (default-to u0 (map-get? member-reputation member)))
            (current-stats (default-to {proposals-submitted: u0, votes-cast: u0, proposals-passed: u0, last-activity-block: u0} 
                                        (map-get? member-stats member)))
        )
        (map-set member-reputation member (+ current-rep u25))
        (map-set member-stats member 
            (merge current-stats {
                proposals-passed: (+ (get proposals-passed current-stats) u1),
                last-activity-block: stacks-block-height
            }))
        (var-set total-reputation (+ (var-get total-reputation) u25))
        (ok true)
    )
)

(define-read-only (get-member-reputation (member principal))
    (ok (default-to u0 (map-get? member-reputation member)))
)

(define-read-only (get-member-stats (member principal))
    (ok (map-get? member-stats member))
)

(define-read-only (get-total-reputation)
    (ok (var-get total-reputation))
)

(define-read-only (get-member-rank (member principal))
    (ok (default-to u0 (map-get? member-reputation member)))
)
