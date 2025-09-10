(define-constant err-achievement-exists (err u300))
(define-constant err-insufficient-reputation (err u301))
(define-constant err-invalid-achievement (err u302))

(define-constant achievement-novice u1)
(define-constant achievement-storyteller u2)
(define-constant achievement-chronicler u3)
(define-constant achievement-sage u4)
(define-constant achievement-legend u5)

(define-map achievement-titles uint (string-ascii 20))
(define-map achievement-thresholds uint uint)
(define-map member-achievements principal (list 10 uint))
(define-map achievement-unlocked-at {member: principal, achievement: uint} uint)

(map-set achievement-titles achievement-novice "Novice")
(map-set achievement-titles achievement-storyteller "Storyteller")
(map-set achievement-titles achievement-chronicler "Chronicler")
(map-set achievement-titles achievement-sage "Sage")
(map-set achievement-titles achievement-legend "Legend")

(map-set achievement-thresholds achievement-novice u10)
(map-set achievement-thresholds achievement-storyteller u50)
(map-set achievement-thresholds achievement-chronicler u150)
(map-set achievement-thresholds achievement-sage u400)
(map-set achievement-thresholds achievement-legend u1000)

(define-public (unlock-achievement (member principal) (achievement-id uint))
    (let
        (
            (required-rep (unwrap! (map-get? achievement-thresholds achievement-id) err-invalid-achievement))
            (current-achievements (default-to (list) (map-get? member-achievements member)))
            (member-rep (unwrap-panic 
                (contract-call? .reputation-tracker get-member-reputation member)))
        )
        (asserts! (>= member-rep required-rep) err-insufficient-reputation)
        (asserts! (is-none (index-of current-achievements achievement-id)) err-achievement-exists)
        
        (map-set member-achievements member 
            (unwrap-panic (as-max-len? (append current-achievements achievement-id) u10)))
        (map-set achievement-unlocked-at {member: member, achievement: achievement-id} stacks-block-height)
        (ok achievement-id)
    )
)

(define-public (auto-unlock-achievements (member principal))
    (let
        (
            (member-rep (unwrap-panic 
                (contract-call? .reputation-tracker get-member-reputation member)))
            (current-achievements (default-to (list) (map-get? member-achievements member)))
        )
        (if (and (>= member-rep u10) (is-none (index-of current-achievements achievement-novice)))
            (unwrap-panic (unlock-achievement member achievement-novice))
            u0)
        (if (and (>= member-rep u50) (is-none (index-of current-achievements achievement-storyteller)))
            (unwrap-panic (unlock-achievement member achievement-storyteller))
            u0)
        (if (and (>= member-rep u150) (is-none (index-of current-achievements achievement-chronicler)))
            (unwrap-panic (unlock-achievement member achievement-chronicler))
            u0)
        (if (and (>= member-rep u400) (is-none (index-of current-achievements achievement-sage)))
            (unwrap-panic (unlock-achievement member achievement-sage))
            u0)
        (if (and (>= member-rep u1000) (is-none (index-of current-achievements achievement-legend)))
            (unwrap-panic (unlock-achievement member achievement-legend))
            u0)
        (ok true)
    )
)

(define-read-only (get-member-achievements (member principal))
    (ok (default-to (list) (map-get? member-achievements member)))
)

(define-read-only (get-achievement-title (achievement-id uint))
    (ok (map-get? achievement-titles achievement-id))
)

(define-read-only (get-member-highest-title (member principal))
    (let
        (
            (achievements (default-to (list) (map-get? member-achievements member)))
        )
        (ok (fold get-highest-achievement achievements u0))
    )
)

(define-read-only (has-achievement (member principal) (achievement-id uint))
    (let
        (
            (achievements (default-to (list) (map-get? member-achievements member)))
        )
        (ok (is-some (index-of achievements achievement-id)))
    )
)

(define-read-only (get-unlock-block (member principal) (achievement-id uint))
    (ok (map-get? achievement-unlocked-at {member: member, achievement: achievement-id}))
)

(define-private (get-highest-achievement (achievement-id uint) (current-highest uint))
    (if (> achievement-id current-highest)
        achievement-id
        current-highest
    )
)
