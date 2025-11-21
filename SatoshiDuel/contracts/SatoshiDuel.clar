;; SatoshiDuel - A Bitcoin-native PvP fighting platform on Stacks
;; This contract manages fighter profiles, match mechanics, and tournament rewards

(define-constant TOURNAMENT-MASTER tx-sender)
(define-constant ERR-NOT-MASTER (err u401))
(define-constant ERR-LOW-BALANCE (err u402))
(define-constant ERR-INVALID-MATCH (err u403))
(define-constant ERR-ALREADY-REWARDED (err u404))
(define-constant ERR-MATCH-OFFLINE (err u405))

;; Data structures
(define-map fighters
  { fighter: principal }
  {
    tier: uint,
    skill-points: uint,
    earnings: uint,
    matches-won: uint,
    last-payout: uint
  }
)

(define-map matches
  { match-id: uint }
  {
    name: (string-ascii 50),
    prize-amount: uint,
    intensity-level: uint,
    is-open: bool
  }
)

(define-map fighter-match-history
  { fighter: principal, match-id: uint }
  {
    performance-rating: uint,
    winner: bool,
    settlement-time: uint
  }
)

(define-data-var match-counter uint u0)
(define-data-var total-payouts uint u0)

;; Initialize a new fighter
(define-public (initialize-fighter)
  (let ((fighter-exists (map-get? fighters { fighter: tx-sender })))
    (if (is-some fighter-exists)
      (err u406) ;; Fighter already registered
      (ok (map-set fighters
        { fighter: tx-sender }
        {
          tier: u1,
          skill-points: u0,
          earnings: u0,
          matches-won: u0,
          last-payout: u0
        }
      ))
    )
  )
)

;; Create a new match (master only)
(define-public (create-match (name (string-ascii 50)) (prize-amount uint) (intensity-level uint))
  (if (is-eq tx-sender TOURNAMENT-MASTER)
    (let ((new-match-id (var-get match-counter)))
      (map-set matches
        { match-id: new-match-id }
        {
          name: name,
          prize-amount: prize-amount,
          intensity-level: intensity-level,
          is-open: true
        }
      )
      (var-set match-counter (+ new-match-id u1))
      (ok new-match-id)
    )
    ERR-NOT-MASTER
  )
)

;; Join a match
(define-public (join-match (match-id uint))
  (let ((match (map-get? matches { match-id: match-id })))
    (if (is-none match)
      ERR-INVALID-MATCH
      (if (not (get is-open (unwrap! match ERR-INVALID-MATCH)))
        ERR-MATCH-OFFLINE
        (ok (map-set fighter-match-history
          { fighter: tx-sender, match-id: match-id }
          {
            performance-rating: u0,
            winner: false,
            settlement-time: u0
          }
        ))
      )
    )
  )
)

;; Claim victory and rewards
(define-public (claim-victory (match-id uint) (combat-score uint))
  (let (
    (match (map-get? matches { match-id: match-id }))
    (fighter (map-get? fighters { fighter: tx-sender }))
    (history (map-get? fighter-match-history { fighter: tx-sender, match-id: match-id }))
  )
    (if (is-none match)
      ERR-INVALID-MATCH
      (if (is-none fighter)
        (err u407) ;; Fighter not registered
        (if (is-none history)
          (err u408) ;; Not joined in match
          (if (get winner (unwrap! history ERR-MATCH-OFFLINE))
            ERR-ALREADY-REWARDED
            (let (
              (reward (get prize-amount (unwrap! match ERR-INVALID-MATCH)))
              (current-fighter (unwrap! fighter (err u407)))
              (new-skill (+ (get skill-points current-fighter) u20))
              (new-earnings (+ (get earnings current-fighter) reward))
              (new-tier (/ new-skill u100))
            )
              (map-set fighter-match-history
                { fighter: tx-sender, match-id: match-id }
                {
                  performance-rating: u100,
                  winner: true,
                  settlement-time: u1
                }
              )
              (map-set fighters
                { fighter: tx-sender }
                {
                  tier: (if (> new-tier (get tier current-fighter)) new-tier (get tier current-fighter)),
                  skill-points: new-skill,
                  earnings: new-earnings,
                  matches-won: (+ (get matches-won current-fighter) u1),
                  last-payout: u0
                }
              )
              (var-set total-payouts (+ (var-get total-payouts) reward))
              (ok { reward: reward, new-tier: new-tier })
            )
          )
        )
      )
    )
  )
)

;; Withdraw accumulated earnings
(define-public (withdraw-earnings)
  (let ((fighter (map-get? fighters { fighter: tx-sender })))
    (if (is-none fighter)
      (err u407)
      (let ((claimable (get earnings (unwrap! fighter (err u407)))))
        (if (> claimable u0)
          (ok {
            withdrawn-amount: claimable,
            remaining: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-fighter-profile (fighter principal))
  (map-get? fighters { fighter: fighter })
)

(define-read-only (get-match-info (match-id uint))
  (map-get? matches { match-id: match-id })
)

(define-read-only (get-fighter-match-history (fighter principal) (match-id uint))
  (map-get? fighter-match-history { fighter: fighter, match-id: match-id })
)

(define-read-only (get-total-payouts-distributed)
  (var-get total-payouts)
)