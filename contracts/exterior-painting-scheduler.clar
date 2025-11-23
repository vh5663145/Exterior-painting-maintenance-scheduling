;; Exterior Painting Scheduler Contract
;; Manages building paint condition assessment, contractor bidding, and maintenance scheduling

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-bid (err u105))
(define-constant err-color-not-approved (err u106))

;; Data Variables
(define-data-var building-counter uint u0)
(define-data-var project-counter uint u0)
(define-data-var bid-counter uint u0)
(define-data-var color-proposal-counter uint u0)

;; Building Condition Records
(define-map buildings
    { building-id: uint }
    {
        owner: principal,
        address: (string-ascii 200),
        condition-score: uint,
        last-assessment-date: uint,
        last-painted-date: uint,
        assessment-notes: (string-utf8 500)
    }
)

;; Contractor Bids
(define-map contractor-bids
    { bid-id: uint }
    {
        project-id: uint,
        contractor: principal,
        bid-amount: uint,
        estimated-days: uint,
        credentials: (string-utf8 300),
        status: (string-ascii 20),
        submission-date: uint
    }
)

;; Painting Projects
(define-map painting-projects
    { project-id: uint }
    {
        building-id: uint,
        contractor: (optional principal),
        status: (string-ascii 20),
        start-date: uint,
        completion-date: (optional uint),
        approved-bid-id: (optional uint)
    }
)

;; Color Proposals
(define-map color-proposals
    { proposal-id: uint }
    {
        project-id: uint,
        proposer: principal,
        color-scheme: (string-utf8 300),
        status: (string-ascii 20),
        approval-votes: uint,
        rejection-votes: uint
    }
)

;; Maintenance History
(define-map maintenance-history
    { building-id: uint, record-id: uint }
    {
        project-id: uint,
        completion-date: uint,
        contractor: principal,
        total-cost: uint,
        notes: (string-utf8 500)
    }
)

;; Read-only Functions

(define-read-only (get-building (building-id uint))
    (map-get? buildings { building-id: building-id })
)

(define-read-only (get-project (project-id uint))
    (map-get? painting-projects { project-id: project-id })
)

(define-read-only (get-bid (bid-id uint))
    (map-get? contractor-bids { bid-id: bid-id })
)

(define-read-only (get-color-proposal (proposal-id uint))
    (map-get? color-proposals { proposal-id: proposal-id })
)

(define-read-only (get-building-counter)
    (ok (var-get building-counter))
)

(define-read-only (get-project-counter)
    (ok (var-get project-counter))
)

;; Public Functions

(define-public (register-building (address (string-ascii 200)))
    (let
        (
            (new-building-id (+ (var-get building-counter) u1))
        )
        (map-set buildings
            { building-id: new-building-id }
            {
                owner: tx-sender,
                address: address,
                condition-score: u100,
                last-assessment-date: block-height,
                last-painted-date: u0,
                assessment-notes: u""
            }
        )
        (var-set building-counter new-building-id)
        (ok new-building-id)
    )
)

(define-public (assess-paint-condition 
    (building-id uint)
    (condition-score uint)
    (notes (string-utf8 500))
)
    (let
        (
            (building (unwrap! (map-get? buildings { building-id: building-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner building)) err-unauthorized)
        (map-set buildings
            { building-id: building-id }
            (merge building {
                condition-score: condition-score,
                last-assessment-date: block-height,
                assessment-notes: notes
            })
        )
        (ok true)
    )
)

(define-public (create-painting-project (building-id uint))
    (let
        (
            (building (unwrap! (map-get? buildings { building-id: building-id }) err-not-found))
            (new-project-id (+ (var-get project-counter) u1))
        )
        (asserts! (is-eq tx-sender (get owner building)) err-unauthorized)
        (map-set painting-projects
            { project-id: new-project-id }
            {
                building-id: building-id,
                contractor: none,
                status: "open",
                start-date: u0,
                completion-date: none,
                approved-bid-id: none
            }
        )
        (var-set project-counter new-project-id)
        (ok new-project-id)
    )
)

(define-public (submit-contractor-bid
    (project-id uint)
    (bid-amount uint)
    (estimated-days uint)
    (credentials (string-utf8 300))
)
    (let
        (
            (project (unwrap! (map-get? painting-projects { project-id: project-id }) err-not-found))
            (new-bid-id (+ (var-get bid-counter) u1))
        )
        (asserts! (is-eq (get status project) "open") err-invalid-status)
        (asserts! (> bid-amount u0) err-invalid-bid)
        (map-set contractor-bids
            { bid-id: new-bid-id }
            {
                project-id: project-id,
                contractor: tx-sender,
                bid-amount: bid-amount,
                estimated-days: estimated-days,
                credentials: credentials,
                status: "pending",
                submission-date: block-height
            }
        )
        (var-set bid-counter new-bid-id)
        (ok new-bid-id)
    )
)

(define-public (approve-contractor-bid (bid-id uint))
    (let
        (
            (bid (unwrap! (map-get? contractor-bids { bid-id: bid-id }) err-not-found))
            (project (unwrap! (map-get? painting-projects { project-id: (get project-id bid) }) err-not-found))
            (building (unwrap! (map-get? buildings { building-id: (get building-id project) }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner building)) err-unauthorized)
        (asserts! (is-eq (get status bid) "pending") err-invalid-status)
        (map-set contractor-bids
            { bid-id: bid-id }
            (merge bid { status: "approved" })
        )
        (map-set painting-projects
            { project-id: (get project-id bid) }
            (merge project {
                contractor: (some (get contractor bid)),
                status: "contractor-approved",
                approved-bid-id: (some bid-id)
            })
        )
        (ok true)
    )
)

(define-public (submit-color-proposal
    (project-id uint)
    (color-scheme (string-utf8 300))
)
    (let
        (
            (project (unwrap! (map-get? painting-projects { project-id: project-id }) err-not-found))
            (new-proposal-id (+ (var-get color-proposal-counter) u1))
        )
        (map-set color-proposals
            { proposal-id: new-proposal-id }
            {
                project-id: project-id,
                proposer: tx-sender,
                color-scheme: color-scheme,
                status: "pending",
                approval-votes: u0,
                rejection-votes: u0
            }
        )
        (var-set color-proposal-counter new-proposal-id)
        (ok new-proposal-id)
    )
)

(define-public (approve-color-scheme (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? color-proposals { proposal-id: proposal-id }) err-not-found))
            (project (unwrap! (map-get? painting-projects { project-id: (get project-id proposal) }) err-not-found))
            (building (unwrap! (map-get? buildings { building-id: (get building-id project) }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner building)) err-unauthorized)
        (map-set color-proposals
            { proposal-id: proposal-id }
            (merge proposal { status: "approved" })
        )
        (ok true)
    )
)

(define-public (schedule-painting-project
    (project-id uint)
    (start-date uint)
)
    (let
        (
            (project (unwrap! (map-get? painting-projects { project-id: project-id }) err-not-found))
            (building (unwrap! (map-get? buildings { building-id: (get building-id project) }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner building)) err-unauthorized)
        (asserts! (is-eq (get status project) "contractor-approved") err-invalid-status)
        (map-set painting-projects
            { project-id: project-id }
            (merge project {
                status: "scheduled",
                start-date: start-date
            })
        )
        (ok true)
    )
)

(define-public (record-project-completion
    (project-id uint)
    (total-cost uint)
    (notes (string-utf8 500))
)
    (let
        (
            (project (unwrap! (map-get? painting-projects { project-id: project-id }) err-not-found))
            (building (unwrap! (map-get? buildings { building-id: (get building-id project) }) err-not-found))
            (contractor (unwrap! (get contractor project) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner building)) err-unauthorized)
        (map-set painting-projects
            { project-id: project-id }
            (merge project {
                status: "completed",
                completion-date: (some block-height)
            })
        )
        (map-set buildings
            { building-id: (get building-id project) }
            (merge building {
                last-painted-date: block-height,
                condition-score: u100
            })
        )
        (map-set maintenance-history
            { building-id: (get building-id project), record-id: project-id }
            {
                project-id: project-id,
                completion-date: block-height,
                contractor: contractor,
                total-cost: total-cost,
                notes: notes
            }
        )
        (ok true)
    )
)

(define-public (reject-contractor-bid (bid-id uint))
    (let
        (
            (bid (unwrap! (map-get? contractor-bids { bid-id: bid-id }) err-not-found))
            (project (unwrap! (map-get? painting-projects { project-id: (get project-id bid) }) err-not-found))
            (building (unwrap! (map-get? buildings { building-id: (get building-id project) }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner building)) err-unauthorized)
        (map-set contractor-bids
            { bid-id: bid-id }
            (merge bid { status: "rejected" })
        )
        (ok true)
    )
)


;; title: exterior-painting-scheduler
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

