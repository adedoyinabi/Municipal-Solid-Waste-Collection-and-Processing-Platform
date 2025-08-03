;; Waste Reduction Incentive Contract
;; Rewards households and businesses for reducing waste generation

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PARTICIPANT-NOT-FOUND (err u200))
(define-constant ERR-INVALID-INPUT (err u201))
(define-constant ERR-INSUFFICIENT-POINTS (err u202))
(define-constant ERR-REWARD-NOT-FOUND (err u203))
(define-constant ERR-ALREADY-ENROLLED (err u204))

;; Data Variables
(define-data-var next-participant-id uint u1)
(define-data-var next-reward-id uint u1)
(define-data-var points-per-kg-reduced uint u10) ;; 10 points per kg reduced

;; Data Maps
(define-map participants
  { participant-id: uint }
  {
    address: principal,
    name: (string-ascii 50),
    participant-type: (string-ascii 20), ;; "household" or "business"
    enrollment-date: uint,
    baseline-waste: uint,
    total-points: uint,
    current-level: uint,
    status: (string-ascii 20)
  }
)

(define-map monthly-reports
  { participant-id: uint, month: uint, year: uint }
  {
    waste-generated: uint,
    waste-reduced: uint,
    recycling-rate: uint,
    composting-amount: uint,
    points-earned: uint,
    bonus-points: uint,
    report-date: uint
  }
)

(define-map reward-catalog
  { reward-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    points-required: uint,
    category: (string-ascii 30),
    availability: uint,
    provider: (string-ascii 50),
    expiry-date: uint
  }
)

(define-map reward-redemptions
  { participant-id: uint, reward-id: uint, redemption-date: uint }
  {
    points-used: uint,
    status: (string-ascii 20),
    delivery-address: (string-ascii 100),
    redeemed-by: principal
  }
)

(define-map leaderboard
  { period: uint, rank: uint }
  {
    participant-id: uint,
    points-earned: uint,
    waste-reduced: uint,
    achievement-type: (string-ascii 30)
  }
)

(define-map authorized-reporters
  { reporter: principal }
  { authorized: bool }
)

;; Authorization Functions
(define-private (is-authorized (user principal))
  (or
    (is-eq user CONTRACT-OWNER)
    (default-to false (get authorized (map-get? authorized-reporters { reporter: user })))
  )
)

;; Utility Functions
(define-private (calculate-points (waste-reduced uint) (recycling-rate uint) (composting-amount uint))
  (let
    (
      (base-points (* waste-reduced (var-get points-per-kg-reduced)))
      (recycling-bonus (/ (* recycling-rate u5) u100)) ;; 5% of recycling rate as bonus
      (composting-bonus (* composting-amount u5)) ;; 5 points per kg composted
    )
    (+ base-points recycling-bonus composting-bonus)
  )
)

(define-private (determine-level (total-points uint))
  (if (>= total-points u10000) u5
    (if (>= total-points u5000) u4
      (if (>= total-points u2000) u3
        (if (>= total-points u500) u2 u1)
      )
    )
  )
)

;; Public Functions

;; Add authorized reporter
(define-public (add-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-reporters { reporter: reporter } { authorized: true }))
  )
)

;; Enroll participant
(define-public (enroll-participant
  (address principal)
  (name (string-ascii 50))
  (participant-type (string-ascii 20))
  (baseline-waste uint)
)
  (let
    (
      (participant-id (var-get next-participant-id))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> baseline-waste u0) ERR-INVALID-INPUT)

    (map-set participants
      { participant-id: participant-id }
      {
        address: address,
        name: name,
        participant-type: participant-type,
        enrollment-date: block-height,
        baseline-waste: baseline-waste,
        total-points: u0,
        current-level: u1,
        status: "active"
      }
    )

    (var-set next-participant-id (+ participant-id u1))
    (ok participant-id)
  )
)

;; Submit monthly waste report
(define-public (submit-report
  (participant-id uint)
  (month uint)
  (year uint)
  (waste-generated uint)
  (recycling-rate uint)
  (composting-amount uint)
)
  (let
    (
      (participant-info (map-get? participants { participant-id: participant-id }))
      (baseline-waste (get baseline-waste (unwrap-panic participant-info)))
      (waste-reduced (if (> baseline-waste waste-generated) (- baseline-waste waste-generated) u0))
      (points-earned (calculate-points waste-reduced recycling-rate composting-amount))
      (bonus-points (if (> waste-reduced (/ (* baseline-waste u20) u100)) u100 u0)) ;; 20% reduction bonus
      (total-new-points (+ points-earned bonus-points))
      (current-total (get total-points (unwrap-panic participant-info)))
      (new-total (+ current-total total-new-points))
      (new-level (determine-level new-total))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-some participant-info) ERR-PARTICIPANT-NOT-FOUND)
    (asserts! (and (>= month u1) (<= month u12)) ERR-INVALID-INPUT)
    (asserts! (<= recycling-rate u100) ERR-INVALID-INPUT)

    ;; Record monthly report
    (map-set monthly-reports
      { participant-id: participant-id, month: month, year: year }
      {
        waste-generated: waste-generated,
        waste-reduced: waste-reduced,
        recycling-rate: recycling-rate,
        composting-amount: composting-amount,
        points-earned: points-earned,
        bonus-points: bonus-points,
        report-date: block-height
      }
    )

    ;; Update participant points and level
    (map-set participants
      { participant-id: participant-id }
      (merge (unwrap-panic participant-info)
        {
          total-points: new-total,
          current-level: new-level
        }
      )
    )

    (ok total-new-points)
  )
)

;; Add reward to catalog
(define-public (add-reward
  (name (string-ascii 50))
  (description (string-ascii 200))
  (points-required uint)
  (category (string-ascii 30))
  (availability uint)
  (provider (string-ascii 50))
  (expiry-date uint)
)
  (let
    (
      (reward-id (var-get next-reward-id))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> points-required u0) ERR-INVALID-INPUT)
    (asserts! (> availability u0) ERR-INVALID-INPUT)

    (map-set reward-catalog
      { reward-id: reward-id }
      {
        name: name,
        description: description,
        points-required: points-required,
        category: category,
        availability: availability,
        provider: provider,
        expiry-date: expiry-date
      }
    )

    (var-set next-reward-id (+ reward-id u1))
    (ok reward-id)
  )
)

;; Redeem reward
(define-public (redeem-reward
  (participant-id uint)
  (reward-id uint)
  (delivery-address (string-ascii 100))
)
  (let
    (
      (participant-info (map-get? participants { participant-id: participant-id }))
      (reward-info (map-get? reward-catalog { reward-id: reward-id }))
      (current-points (get total-points (unwrap-panic participant-info)))
      (points-required (get points-required (unwrap-panic reward-info)))
      (availability (get availability (unwrap-panic reward-info)))
      (new-points (- current-points points-required))
    )
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-some participant-info) ERR-PARTICIPANT-NOT-FOUND)
    (asserts! (is-some reward-info) ERR-REWARD-NOT-FOUND)
    (asserts! (>= current-points points-required) ERR-INSUFFICIENT-POINTS)
    (asserts! (> availability u0) ERR-INVALID-INPUT)
    (asserts! (> (get expiry-date (unwrap-panic reward-info)) block-height) ERR-INVALID-INPUT)

    ;; Record redemption
    (map-set reward-redemptions
      { participant-id: participant-id, reward-id: reward-id, redemption-date: block-height }
      {
        points-used: points-required,
        status: "pending",
        delivery-address: delivery-address,
        redeemed-by: tx-sender
      }
    )

    ;; Update participant points
    (map-set participants
      { participant-id: participant-id }
      (merge (unwrap-panic participant-info) { total-points: new-points })
    )

    ;; Update reward availability
    (map-set reward-catalog
      { reward-id: reward-id }
      (merge (unwrap-panic reward-info) { availability: (- availability u1) })
    )

    (ok points-required)
  )
)

;; Update leaderboard
(define-public (update-leaderboard
  (period uint)
  (rank uint)
  (participant-id uint)
  (points-earned uint)
  (waste-reduced uint)
  (achievement-type (string-ascii 30))
)
  (begin
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (<= rank u100) ERR-INVALID-INPUT)

    (ok (map-set leaderboard
      { period: period, rank: rank }
      {
        participant-id: participant-id,
        points-earned: points-earned,
        waste-reduced: waste-reduced,
        achievement-type: achievement-type
      }
    ))
  )
)

;; Read-only Functions

;; Get participant information
(define-read-only (get-participant (participant-id uint))
  (map-get? participants { participant-id: participant-id })
)

;; Get monthly report
(define-read-only (get-monthly-report (participant-id uint) (month uint) (year uint))
  (map-get? monthly-reports { participant-id: participant-id, month: month, year: year })
)

;; Get reward information
(define-read-only (get-reward (reward-id uint))
  (map-get? reward-catalog { reward-id: reward-id })
)

;; Get redemption record
(define-read-only (get-redemption (participant-id uint) (reward-id uint) (redemption-date uint))
  (map-get? reward-redemptions { participant-id: participant-id, reward-id: reward-id, redemption-date: redemption-date })
)

;; Get leaderboard entry
(define-read-only (get-leaderboard-entry (period uint) (rank uint))
  (map-get? leaderboard { period: period, rank: rank })
)

;; Check if participant can redeem reward
(define-read-only (can-redeem-reward (participant-id uint) (reward-id uint))
  (let
    (
      (participant-info (map-get? participants { participant-id: participant-id }))
      (reward-info (map-get? reward-catalog { reward-id: reward-id }))
    )
    (if (and (is-some participant-info) (is-some reward-info))
      (let
        (
          (current-points (get total-points (unwrap-panic participant-info)))
          (points-required (get points-required (unwrap-panic reward-info)))
          (availability (get availability (unwrap-panic reward-info)))
          (expiry-date (get expiry-date (unwrap-panic reward-info)))
        )
        (and
          (>= current-points points-required)
          (> availability u0)
          (> expiry-date block-height)
        )
      )
      false
    )
  )
)

;; Get next IDs
(define-read-only (get-next-participant-id)
  (var-get next-participant-id)
)

(define-read-only (get-next-reward-id)
  (var-get next-reward-id)
)
