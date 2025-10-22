;; title: MigrateRisk
;; version: 1.0.0
;; summary: Migration risk synthetic tracking system for displacement patterns, climate refugee flows, and adaptation infrastructure
;; description: A comprehensive smart contract for tracking and managing migration risk data,
;; including displacement events, refugee flows, infrastructure projects, and risk assessments

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-EXISTS (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-INVALID-DATA (err u103))
(define-constant ERR-INVALID-STATUS (err u104))

;; Risk levels
(define-constant RISK-LEVEL-LOW u1)
(define-constant RISK-LEVEL-MEDIUM u2)
(define-constant RISK-LEVEL-HIGH u3)
(define-constant RISK-LEVEL-CRITICAL u4)

;; Infrastructure status
(define-constant STATUS-PLANNED u1)
(define-constant STATUS-UNDER-CONSTRUCTION u2)
(define-constant STATUS-OPERATIONAL u3)
(define-constant STATUS-DECOMMISSIONED u4)

;; Data Variables
(define-data-var displacement-event-nonce uint u0)
(define-data-var refugee-flow-nonce uint u0)
(define-data-var infrastructure-nonce uint u0)
(define-data-var risk-assessment-nonce uint u0)

;; Data Maps

;; Displacement Events - Track specific displacement incidents
(define-map displacement-events
    uint
    {
        region: (string-ascii 100),
        cause: (string-ascii 200),
        affected-population: uint,
        timestamp: uint,
        risk-level: uint,
        verified: bool,
        verifier: (optional principal)
    }
)

;; Refugee Flow Tracking - Monitor movement patterns
(define-map refugee-flows
    uint
    {
        origin-region: (string-ascii 100),
        destination-region: (string-ascii 100),
        flow-count: uint,
        start-date: uint,
        end-date: uint,
        primary-cause: (string-ascii 200),
        active: bool
    }
)

;; Adaptation Infrastructure - Track projects and facilities
(define-map infrastructure-projects
    uint
    {
        name: (string-ascii 200),
        location: (string-ascii 100),
        project-type: (string-ascii 100),
        capacity: uint,
        status: uint,
        funding-amount: uint,
        completion-date: uint,
        manager: principal
    }
)

;; Risk Assessments - Regional risk evaluations
(define-map risk-assessments
    uint
    {
        region: (string-ascii 100),
        climate-risk: uint,
        political-risk: uint,
        economic-risk: uint,
        overall-risk: uint,
        population-at-risk: uint,
        assessment-date: uint,
        assessor: principal
    }
)

;; Region statistics aggregation
(define-map region-stats
    (string-ascii 100)
    {
        total-displaced: uint,
        total-received: uint,
        infrastructure-count: uint,
        last-updated: uint
    }
)

;; Authorized data providers
(define-map authorized-providers principal bool)

;; Public Functions

;; Initialize contract owner as authorized provider
(map-set authorized-providers CONTRACT-OWNER true)

;; Authorization management
(define-public (add-authorized-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-set authorized-providers provider true))
    )
)

(define-public (remove-authorized-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (ok (map-set authorized-providers provider false))
    )
)

;; Record a displacement event
(define-public (record-displacement-event
    (region (string-ascii 100))
    (cause (string-ascii 200))
    (affected-population uint)
    (risk-level uint))
    (let
        (
            (event-id (+ (var-get displacement-event-nonce) u1))
            (current-stats (default-to
                {total-displaced: u0, total-received: u0, infrastructure-count: u0, last-updated: u0}
                (map-get? region-stats region)))
        )
        (asserts! (is-authorized-provider tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (and (>= risk-level RISK-LEVEL-LOW) (<= risk-level RISK-LEVEL-CRITICAL)) ERR-INVALID-DATA)

        (map-set displacement-events event-id {
            region: region,
            cause: cause,
            affected-population: affected-population,
            timestamp: block-height,
            risk-level: risk-level,
            verified: false,
            verifier: none
        })

        (map-set region-stats region (merge current-stats {
            total-displaced: (+ (get total-displaced current-stats) affected-population),
            last-updated: block-height
        }))

        (var-set displacement-event-nonce event-id)
        (ok event-id)
    )
)

;; Verify a displacement event
(define-public (verify-displacement-event (event-id uint))
    (let
        (
            (event (unwrap! (map-get? displacement-events event-id) ERR-NOT-FOUND))
        )
        (asserts! (is-authorized-provider tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (not (get verified event)) ERR-ALREADY-EXISTS)

        (ok (map-set displacement-events event-id (merge event {
            verified: true,
            verifier: (some tx-sender)
        })))
    )
)

;; Record refugee flow
(define-public (record-refugee-flow
    (origin (string-ascii 100))
    (destination (string-ascii 100))
    (flow-count uint)
    (start-date uint)
    (end-date uint)
    (primary-cause (string-ascii 200)))
    (let
        (
            (flow-id (+ (var-get refugee-flow-nonce) u1))
            (origin-stats (default-to
                {total-displaced: u0, total-received: u0, infrastructure-count: u0, last-updated: u0}
                (map-get? region-stats origin)))
            (dest-stats (default-to
                {total-displaced: u0, total-received: u0, infrastructure-count: u0, last-updated: u0}
                (map-get? region-stats destination)))
        )
        (asserts! (is-authorized-provider tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (> end-date start-date) ERR-INVALID-DATA)

        (map-set refugee-flows flow-id {
            origin-region: origin,
            destination-region: destination,
            flow-count: flow-count,
            start-date: start-date,
            end-date: end-date,
            primary-cause: primary-cause,
            active: true
        })

        (map-set region-stats destination (merge dest-stats {
            total-received: (+ (get total-received dest-stats) flow-count),
            last-updated: block-height
        }))

        (var-set refugee-flow-nonce flow-id)
        (ok flow-id)
    )
)

;; Update refugee flow status
(define-public (update-flow-status (flow-id uint) (active bool))
    (let
        (
            (flow (unwrap! (map-get? refugee-flows flow-id) ERR-NOT-FOUND))
        )
        (asserts! (is-authorized-provider tx-sender) ERR-NOT-AUTHORIZED)

        (ok (map-set refugee-flows flow-id (merge flow {active: active})))
    )
)

;; Register infrastructure project
(define-public (register-infrastructure
    (name (string-ascii 200))
    (location (string-ascii 100))
    (project-type (string-ascii 100))
    (capacity uint)
    (funding-amount uint)
    (completion-date uint))
    (let
        (
            (infra-id (+ (var-get infrastructure-nonce) u1))
            (location-stats (default-to
                {total-displaced: u0, total-received: u0, infrastructure-count: u0, last-updated: u0}
                (map-get? region-stats location)))
        )
        (asserts! (is-authorized-provider tx-sender) ERR-NOT-AUTHORIZED)

        (map-set infrastructure-projects infra-id {
            name: name,
            location: location,
            project-type: project-type,
            capacity: capacity,
            status: STATUS-PLANNED,
            funding-amount: funding-amount,
            completion-date: completion-date,
            manager: tx-sender
        })

        (map-set region-stats location (merge location-stats {
            infrastructure-count: (+ (get infrastructure-count location-stats) u1),
            last-updated: block-height
        }))

        (var-set infrastructure-nonce infra-id)
        (ok infra-id)
    )
)

;; Update infrastructure status
(define-public (update-infrastructure-status (infra-id uint) (new-status uint))
    (let
        (
            (project (unwrap! (map-get? infrastructure-projects infra-id) ERR-NOT-FOUND))
        )
        (asserts! (or (is-eq tx-sender CONTRACT-OWNER)
                     (is-eq tx-sender (get manager project))) ERR-NOT-AUTHORIZED)
        (asserts! (and (>= new-status STATUS-PLANNED)
                      (<= new-status STATUS-DECOMMISSIONED)) ERR-INVALID-STATUS)

        (ok (map-set infrastructure-projects infra-id (merge project {status: new-status})))
    )
)

;; Submit risk assessment
(define-public (submit-risk-assessment
    (region (string-ascii 100))
    (climate-risk uint)
    (political-risk uint)
    (economic-risk uint)
    (population-at-risk uint))
    (let
        (
            (assessment-id (+ (var-get risk-assessment-nonce) u1))
            (overall-risk (/ (+ (+ climate-risk political-risk) economic-risk) u3))
        )
        (asserts! (is-authorized-provider tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (and (<= climate-risk RISK-LEVEL-CRITICAL)
                      (<= political-risk RISK-LEVEL-CRITICAL)
                      (<= economic-risk RISK-LEVEL-CRITICAL)) ERR-INVALID-DATA)

        (map-set risk-assessments assessment-id {
            region: region,
            climate-risk: climate-risk,
            political-risk: political-risk,
            economic-risk: economic-risk,
            overall-risk: overall-risk,
            population-at-risk: population-at-risk,
            assessment-date: block-height,
            assessor: tx-sender
        })

        (var-set risk-assessment-nonce assessment-id)
        (ok assessment-id)
    )
)

;; Read-Only Functions

(define-read-only (get-displacement-event (event-id uint))
    (ok (map-get? displacement-events event-id))
)

(define-read-only (get-refugee-flow (flow-id uint))
    (ok (map-get? refugee-flows flow-id))
)

(define-read-only (get-infrastructure-project (infra-id uint))
    (ok (map-get? infrastructure-projects infra-id))
)

(define-read-only (get-risk-assessment (assessment-id uint))
    (ok (map-get? risk-assessments assessment-id))
)

(define-read-only (get-region-stats (region (string-ascii 100)))
    (ok (map-get? region-stats region))
)

(define-read-only (get-displacement-count)
    (ok (var-get displacement-event-nonce))
)

(define-read-only (get-refugee-flow-count)
    (ok (var-get refugee-flow-nonce))
)

(define-read-only (get-infrastructure-count)
    (ok (var-get infrastructure-nonce))
)

(define-read-only (get-risk-assessment-count)
    (ok (var-get risk-assessment-nonce))
)

(define-read-only (is-authorized-provider (provider principal))
    (default-to false (map-get? authorized-providers provider))
)

;; Private Functions

;; Helper function to check authorization (used internally)
(define-private (check-authorization (caller principal))
    (or (is-eq caller CONTRACT-OWNER)
        (default-to false (map-get? authorized-providers caller)))
)
