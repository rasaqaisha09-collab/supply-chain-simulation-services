;; Supply Chain Simulation Modeling Platform
;; Manages scenario testing, bottleneck identification, capacity planning, and optimization recommendations

(define-constant contract-owner tx-sender)
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-scenario (err u103))

(define-data-var simulation-id-nonce uint u0)

(define-map simulations
  { simulation-id: uint }
  {
    client: principal,
    simulation-name: (string-ascii 100),
    scenario-type: (string-ascii 50),
    parameters: (string-utf8 500),
    status: (string-ascii 20),
    created-at: uint,
    completed-at: (optional uint)
  }
)

(define-map bottleneck-analysis
  { simulation-id: uint, bottleneck-id: uint }
  {
    location: (string-utf8 200),
    severity-level: uint,
    impact-description: (string-utf8 300),
    identified-at: uint
  }
)

(define-map capacity-plans
  { simulation-id: uint }
  {
    current-capacity: uint,
    recommended-capacity: uint,
    utilization-rate: uint,
    expansion-timeline: (string-utf8 200)
  }
)

(define-map optimization-recommendations
  { simulation-id: uint, recommendation-id: uint }
  {
    category: (string-ascii 50),
    description: (string-utf8 400),
    expected-improvement: uint,
    priority: (string-ascii 20),
    implementation-cost: uint
  }
)

(define-public (create-simulation (client principal) (name (string-ascii 100)) (scenario (string-ascii 50)) (params (string-utf8 500)))
  (let
    (
      (new-sim-id (+ (var-get simulation-id-nonce) u1))
    )
    (map-set simulations
      { simulation-id: new-sim-id }
      {
        client: client,
        simulation-name: name,
        scenario-type: scenario,
        parameters: params,
        status: "initialized",
        created-at: burn-block-height,
        completed-at: none
      }
    )
    (var-set simulation-id-nonce new-sim-id)
    (ok new-sim-id)
  )
)

(define-public (identify-bottleneck (simulation-id uint) (bottleneck-id uint) (location (string-utf8 200)) (severity uint) (impact (string-utf8 300)))
  (let
    (
      (simulation (unwrap! (map-get? simulations { simulation-id: simulation-id }) err-not-found))
    )
    (asserts! (is-eq (get client simulation) tx-sender) err-unauthorized)
    (map-set bottleneck-analysis
      { simulation-id: simulation-id, bottleneck-id: bottleneck-id }
      {
        location: location,
        severity-level: severity,
        impact-description: impact,
        identified-at: burn-block-height
      }
    )
    (ok true)
  )
)

(define-public (set-capacity-plan (simulation-id uint) (current uint) (recommended uint) (utilization uint) (timeline (string-utf8 200)))
  (let
    (
      (simulation (unwrap! (map-get? simulations { simulation-id: simulation-id }) err-not-found))
    )
    (asserts! (is-eq (get client simulation) tx-sender) err-unauthorized)
    (map-set capacity-plans
      { simulation-id: simulation-id }
      {
        current-capacity: current,
        recommended-capacity: recommended,
        utilization-rate: utilization,
        expansion-timeline: timeline
      }
    )
    (ok true)
  )
)

(define-public (add-optimization-recommendation (simulation-id uint) (rec-id uint) (category (string-ascii 50)) (description (string-utf8 400)) (improvement uint) (priority (string-ascii 20)) (cost uint))
  (let
    (
      (simulation (unwrap! (map-get? simulations { simulation-id: simulation-id }) err-not-found))
    )
    (asserts! (is-eq (get client simulation) tx-sender) err-unauthorized)
    (map-set optimization-recommendations
      { simulation-id: simulation-id, recommendation-id: rec-id }
      {
        category: category,
        description: description,
        expected-improvement: improvement,
        priority: priority,
        implementation-cost: cost
      }
    )
    (ok true)
  )
)

(define-public (complete-simulation (simulation-id uint))
  (let
    (
      (simulation (unwrap! (map-get? simulations { simulation-id: simulation-id }) err-not-found))
    )
    (asserts! (is-eq (get client simulation) tx-sender) err-unauthorized)
    (map-set simulations
      { simulation-id: simulation-id }
      (merge simulation {
        status: "completed",
        completed-at: (some burn-block-height)
      })
    )
    (ok true)
  )
)

(define-read-only (get-simulation (simulation-id uint))
  (ok (map-get? simulations { simulation-id: simulation-id }))
)

(define-read-only (get-bottleneck (simulation-id uint) (bottleneck-id uint))
  (ok (map-get? bottleneck-analysis { simulation-id: simulation-id, bottleneck-id: bottleneck-id }))
)

(define-read-only (get-capacity-plan (simulation-id uint))
  (ok (map-get? capacity-plans { simulation-id: simulation-id }))
)

(define-read-only (get-recommendation (simulation-id uint) (recommendation-id uint))
  (ok (map-get? optimization-recommendations { simulation-id: simulation-id, recommendation-id: recommendation-id }))
)

