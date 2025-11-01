;; title: email-event-horizon-detector
;; version: 1.0.0
;; summary: Detects event horizons in email inboxes where unread counts bend spacetime
;; description: Identifies the point where unread counts become so massive that they bend time itself,
;;              making it impossible for messages to escape back to "read" status.

;; Constants defining the physics of email event horizons
(define-constant CONTRACT_OWNER tx-sender)
(define-constant EVENT_HORIZON_THRESHOLD u100)
(define-constant TIME_DILATION_FACTOR u42)
(define-constant GRAVITATIONAL_CONSTANT u667)
(define-constant SPEED_OF_LIGHT u299792458)
(define-constant SCHWARZSCHILD_RADIUS u50)

;; Error codes
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_UNREAD_COUNT (err u101))
(define-constant ERR_INBOX_NOT_FOUND (err u102))
(define-constant ERR_ALREADY_DETECTED (err u103))
(define-constant ERR_BELOW_THRESHOLD (err u104))
(define-constant ERR_INVALID_MASS (err u105))
(define-constant ERR_CALCULATION_OVERFLOW (err u106))

;; Data variables tracking global metrics
(define-data-var total-inboxes-analyzed uint u0)
(define-data-var total-event-horizons-detected uint u0)
(define-data-var average-time-dilation uint u0)
(define-data-var highest-gravitational-pull uint u0)

;; Data map storing inbox states and their event horizon metrics
(define-map inbox-states
  { owner: principal }
  {
    unread-count: uint,
    time-dilation: uint,
    gravitational-pull: uint,
    event-horizon-detected: bool,
    detection-timestamp: uint,
    schwarzschild-radius: uint,
    escape-velocity: uint,
    last-updated: uint
  }
)

;; Data map tracking historical event horizon crossings
(define-map event-horizon-history
  { owner: principal, detection-id: uint }
  {
    unread-count-at-detection: uint,
    time-dilation-value: uint,
    gravitational-strength: uint,
    block-height: uint,
    recovery-possible: bool
  }
)

;; Counter for detection events
(define-map detection-counters
  { owner: principal }
  { count: uint }
)

;; Public function: Initialize or update inbox state with unread count
(define-public (register-inbox-state (unread-count uint))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (> unread-count u0) ERR_INVALID_UNREAD_COUNT)
    (ok (map-set inbox-states
      { owner: caller }
      {
        unread-count: unread-count,
        time-dilation: u0,
        gravitational-pull: u0,
        event-horizon-detected: false,
        detection-timestamp: u0,
        schwarzschild-radius: u0,
        escape-velocity: u0,
        last-updated: current-block
      }
    ))
  )
)

;; Public function: Detect if inbox has crossed event horizon
(define-public (detect-event-horizon)
  (let
    (
      (caller tx-sender)
      (inbox-data (unwrap! (map-get? inbox-states { owner: caller }) ERR_INBOX_NOT_FOUND))
      (unread-count (get unread-count inbox-data))
      (time-dilation-value (calculate-time-dilation-internal unread-count))
      (gravitational-value (calculate-gravitational-pull-internal unread-count))
      (schwarzschild-value (calculate-schwarzschild-radius unread-count))
      (escape-vel (calculate-escape-velocity-internal unread-count))
      (horizon-crossed (>= unread-count EVENT_HORIZON_THRESHOLD))
      (current-counter (default-to { count: u0 } (map-get? detection-counters { owner: caller })))
    )
    (asserts! horizon-crossed ERR_BELOW_THRESHOLD)
    (map-set inbox-states
      { owner: caller }
      {
        unread-count: unread-count,
        time-dilation: time-dilation-value,
        gravitational-pull: gravitational-value,
        event-horizon-detected: true,
        detection-timestamp: stacks-block-height,
        schwarzschild-radius: schwarzschild-value,
        escape-velocity: escape-vel,
        last-updated: stacks-block-height
      }
    )
    (map-set event-horizon-history
      { owner: caller, detection-id: (get count current-counter) }
      {
        unread-count-at-detection: unread-count,
        time-dilation-value: time-dilation-value,
        gravitational-strength: gravitational-value,
        block-height: stacks-block-height,
        recovery-possible: (< unread-count (* EVENT_HORIZON_THRESHOLD u2))
      }
    )
    (map-set detection-counters { owner: caller } { count: (+ (get count current-counter) u1) })
    (var-set total-event-horizons-detected (+ (var-get total-event-horizons-detected) u1))
    (var-set total-inboxes-analyzed (+ (var-get total-inboxes-analyzed) u1))
    (if (> gravitational-value (var-get highest-gravitational-pull))
      (var-set highest-gravitational-pull gravitational-value)
      true
    )
    (ok {
      event-horizon-detected: true,
      time-dilation: time-dilation-value,
      gravitational-pull: gravitational-value,
      schwarzschild-radius: schwarzschild-value,
      unread-count: unread-count
    })
  )
)

;; Read-only: Calculate time dilation based on unread count
(define-read-only (calculate-time-dilation (unread-count uint))
  (ok (calculate-time-dilation-internal unread-count))
)

;; Read-only: Calculate gravitational pull of inbox
(define-read-only (calculate-gravitational-pull (unread-count uint))
  (ok (calculate-gravitational-pull-internal unread-count))
)

;; Read-only: Get inbox metrics
(define-read-only (get-inbox-metrics (owner principal))
  (ok (map-get? inbox-states { owner: owner }))
)

;; Read-only: Get event horizon history
(define-read-only (get-event-horizon-history (owner principal) (detection-id uint))
  (ok (map-get? event-horizon-history { owner: owner, detection-id: detection-id }))
)

;; Read-only: Get global statistics
(define-read-only (get-global-statistics)
  (ok {
    total-inboxes: (var-get total-inboxes-analyzed),
    total-event-horizons: (var-get total-event-horizons-detected),
    average-dilation: (var-get average-time-dilation),
    highest-gravity: (var-get highest-gravitational-pull)
  })
)

;; Read-only: Check if recovery is possible
(define-read-only (is-recovery-possible (owner principal))
  (let
    (
      (inbox-data (unwrap! (map-get? inbox-states { owner: owner }) ERR_INBOX_NOT_FOUND))
      (unread-count (get unread-count inbox-data))
    )
    (ok (< unread-count (* EVENT_HORIZON_THRESHOLD u3)))
  )
)

;; Private function: Internal time dilation calculation
(define-private (calculate-time-dilation-internal (unread-count uint))
  (/ (* unread-count TIME_DILATION_FACTOR) u10)
)

;; Private function: Internal gravitational pull calculation
(define-private (calculate-gravitational-pull-internal (unread-count uint))
  (let
    (
      (mass-squared (* unread-count unread-count))
      (divisor (+ GRAVITATIONAL_CONSTANT u1))
    )
    (/ mass-squared divisor)
  )
)

;; Private function: Calculate Schwarzschild radius
(define-private (calculate-schwarzschild-radius (unread-count uint))
  (/ (* u2 GRAVITATIONAL_CONSTANT unread-count) SPEED_OF_LIGHT)
)

;; Private function: Calculate escape velocity
(define-private (calculate-escape-velocity-internal (unread-count uint))
  (let
    (
      (mass-factor (* unread-count GRAVITATIONAL_CONSTANT))
      (velocity-squared (* u2 mass-factor))
    )
    velocity-squared
  )
)

