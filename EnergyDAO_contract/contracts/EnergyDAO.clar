;; title: EnergyDAO
;; version: 1.0.0
;; summary: Decentralized energy transition governance contract
;; description: Community voting on green energy adoption and emission reduction targets with escrow-locked implementation funding

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-proposal-ended (err u103))
(define-constant err-proposal-not-ended (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-not-approved (err u106))
(define-constant err-already-executed (err u107))
(define-constant err-unauthorized (err u108))

;; Voting parameters
(define-constant voting-period u1440) ;; ~10 days in blocks (assuming 10 min blocks)
(define-constant quorum-percentage u20) ;; 20% of total voting power needed

;; data vars
(define-data-var proposal-nonce uint u0)
(define-data-var total-voting-power uint u0)
(define-data-var global-emission-target uint u0) ;; Target in tons of CO2 reduction

;; data maps

;; Proposal structure
(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    emission-reduction-target: uint, ;; in tons of CO2
    funding-amount: uint, ;; in micro-STX
    start-block: uint,
    end-block: uint,
    yes-votes: uint,
    no-votes: uint,
    executed: bool,
    approved: bool,
    funds-released: bool
  }
)

;; Track votes per proposal per voter
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, voting-power: uint }
)

;; Voting power per address (can be weighted based on stake/participation)
(define-map voting-power
  principal
  uint
)

;; Escrow for proposal funding
(define-map proposal-escrow
  uint
  uint
)

;; Track emission reduction achievements
(define-map emission-reductions
  uint ;; proposal-id
  { target: uint, achieved: uint, verified: bool }
)

;; public functions

;; Register or update voting power for an address
(define-public (register-voter (voter principal) (power uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (let
      (
        (current-power (default-to u0 (map-get? voting-power voter)))
      )
      ;; Update total voting power
      (var-set total-voting-power (+ (- (var-get total-voting-power) current-power) power))
      (ok (map-set voting-power voter power))
    )
  )
)

;; Create a new proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 500))
    (emission-target uint)
    (funding-amount uint))
  (let
    (
      (proposal-id (var-get proposal-nonce))
      (voter-power (default-to u0 (map-get? voting-power tx-sender)))
    )
    ;; Require voter to have voting power to create proposals
    (asserts! (> voter-power u0) err-unauthorized)

    ;; Create the proposal
    (map-set proposals proposal-id {
      proposer: tx-sender,
      title: title,
      description: description,
      emission-reduction-target: emission-target,
      funding-amount: funding-amount,
      start-block: stacks-block-height,
      end-block: (+ stacks-block-height voting-period),
      yes-votes: u0,
      no-votes: u0,
      executed: false,
      approved: false,
      funds-released: false
    })

    ;; Initialize emission tracking
    (map-set emission-reductions proposal-id {
      target: emission-target,
      achieved: u0,
      verified: false
    })

    ;; Increment nonce
    (var-set proposal-nonce (+ proposal-id u1))

    (ok proposal-id)
  )
)

;; Fund a proposal (deposit into escrow)
(define-public (fund-proposal (proposal-id uint) (amount uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (current-escrow (default-to u0 (map-get? proposal-escrow proposal-id)))
    )
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    ;; Update escrow
    (map-set proposal-escrow proposal-id (+ current-escrow amount))

    (ok true)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (vote-yes bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (voter-power (unwrap! (map-get? voting-power tx-sender) err-unauthorized))
    )
    ;; Check if already voted
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) err-already-voted)

    ;; Check if voting period is active
    (asserts! (< stacks-block-height (get end-block proposal)) err-proposal-ended)

    ;; Record vote
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-yes, voting-power: voter-power }
    )

    ;; Update vote counts
    (map-set proposals proposal-id
      (merge proposal {
        yes-votes: (if vote-yes (+ (get yes-votes proposal) voter-power) (get yes-votes proposal)),
        no-votes: (if vote-yes (get no-votes proposal) (+ (get no-votes proposal) voter-power))
      })
    )

    (ok true)
  )
)

;; Execute proposal (finalize voting and determine approval)
(define-public (execute-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
      (quorum-required (/ (* (var-get total-voting-power) quorum-percentage) u100))
    )
    ;; Check if voting period ended
    (asserts! (>= stacks-block-height (get end-block proposal)) err-proposal-not-ended)

    ;; Check if not already executed
    (asserts! (not (get executed proposal)) err-already-executed)

    ;; Determine if approved (quorum met and majority yes)
    (let
      (
        (quorum-met (>= total-votes quorum-required))
        (majority-yes (> (get yes-votes proposal) (get no-votes proposal)))
        (is-approved (and quorum-met majority-yes))
      )
      ;; Update proposal status
      (map-set proposals proposal-id
        (merge proposal {
          executed: true,
          approved: is-approved
        })
      )

      ;; Update global emission target if approved
      (if is-approved
        (var-set global-emission-target
          (+ (var-get global-emission-target) (get emission-reduction-target proposal)))
        true
      )

      (ok is-approved)
    )
  )
)

;; Release escrow funds for approved proposal
(define-public (release-funds (proposal-id uint) (recipient principal))
  (let
    (
      (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
      (escrow-amount (unwrap! (map-get? proposal-escrow proposal-id) err-insufficient-funds))
    )
    ;; Only proposer can release funds
    (asserts! (is-eq tx-sender (get proposer proposal)) err-unauthorized)

    ;; Check if proposal is approved
    (asserts! (get approved proposal) err-not-approved)

    ;; Check if already released
    (asserts! (not (get funds-released proposal)) err-already-executed)

    ;; Transfer funds from contract to recipient
    (try! (as-contract (stx-transfer? escrow-amount tx-sender recipient)))

    ;; Mark funds as released
    (map-set proposals proposal-id
      (merge proposal { funds-released: true })
    )

    ;; Clear escrow
    (map-delete proposal-escrow proposal-id)

    (ok true)
  )
)

;; Verify emission reduction achievement
(define-public (verify-emission-reduction (proposal-id uint) (achieved-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (let
      (
        (emission-data (unwrap! (map-get? emission-reductions proposal-id) err-not-found))
      )
      (map-set emission-reductions proposal-id
        (merge emission-data {
          achieved: achieved-amount,
          verified: true
        })
      )
      (ok true)
    )
  )
)

;; Set global emission reduction target
(define-public (set-global-emission-target (target uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set global-emission-target target))
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get vote details
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get voting power
(define-read-only (get-voting-power (voter principal))
  (map-get? voting-power voter)
)

;; Get escrow amount
(define-read-only (get-escrow (proposal-id uint))
  (map-get? proposal-escrow proposal-id)
)

;; Get emission reduction data
(define-read-only (get-emission-data (proposal-id uint))
  (map-get? emission-reductions proposal-id)
)

;; Get global emission target
(define-read-only (get-global-emission-target)
  (ok (var-get global-emission-target))
)

;; Get total voting power
(define-read-only (get-total-voting-power)
  (ok (var-get total-voting-power))
)

;; Get current proposal nonce
(define-read-only (get-proposal-count)
  (ok (var-get proposal-nonce))
)

;; Check if proposal is active
(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal (ok (and
      (< stacks-block-height (get end-block proposal))
      (not (get executed proposal))
    ))
    (err err-not-found)
  )
)

;; Calculate proposal results
(define-read-only (get-proposal-results (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal (ok {
      total-votes: (+ (get yes-votes proposal) (get no-votes proposal)),
      yes-votes: (get yes-votes proposal),
      no-votes: (get no-votes proposal),
      approved: (get approved proposal),
      executed: (get executed proposal)
    })
    (err err-not-found)
  )
)
