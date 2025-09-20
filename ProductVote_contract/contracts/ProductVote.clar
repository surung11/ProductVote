
;; title: ProductVote
;; version: 1.0.0
;; summary: A customer-driven platform for software feature prioritization and development roadmaps
;; description: Smart contract that allows users to propose features, vote on them, and track development progress

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-feature-closed (err u105))

;; Feature status constants
(define-constant status-proposed u0)
(define-constant status-in-review u1)
(define-constant status-approved u2)
(define-constant status-in-development u3)
(define-constant status-completed u4)
(define-constant status-rejected u5)

;; data vars
(define-data-var next-feature-id uint u1)
(define-data-var next-project-id uint u1)

;; data maps
;; Projects map - for organizing features into development roadmaps
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    owner: principal,
    created-at: uint,
    is-active: bool
  }
)

;; Features map - core feature proposals
(define-map features
  { feature-id: uint }
  {
    title: (string-ascii 200),
    description: (string-ascii 1000),
    proposer: principal,
    project-id: uint,
    status: uint,
    vote-count: uint,
    created-at: uint,
    updated-at: uint
  }
)

;; Votes map - track user votes on features
(define-map votes
  { feature-id: uint, voter: principal }
  { voted-at: uint }
)

;; Vote counts per user per feature (prevent double voting)
(define-map user-feature-votes
  { feature-id: uint, voter: principal }
  { has-voted: bool }
)

;; Project members map - control who can manage projects
(define-map project-members
  { project-id: uint, member: principal }
  { role: (string-ascii 20), added-at: uint }
)

;; public functions

;; Create a new project
(define-public (create-project (name (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (project-id (var-get next-project-id))
    )
    (map-set projects
      { project-id: project-id }
      {
        name: name,
        description: description,
        owner: tx-sender,
        created-at: block-height,
        is-active: true
      }
    )
    ;; Add creator as admin
    (map-set project-members
      { project-id: project-id, member: tx-sender }
      { role: "admin", added-at: block-height }
    )
    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

;; Add member to project (only project owner/admin)
(define-public (add-project-member (project-id uint) (member principal) (role (string-ascii 20)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (caller-membership (map-get? project-members { project-id: project-id, member: tx-sender }))
    )
    (asserts! (or
      (is-eq tx-sender (get owner project))
      (and (is-some caller-membership)
           (is-eq (get role (unwrap-panic caller-membership)) "admin"))
    ) err-unauthorized)
    (ok (map-set project-members
      { project-id: project-id, member: member }
      { role: role, added-at: block-height }
    ))
  )
)

;; Propose a new feature
(define-public (propose-feature (title (string-ascii 200)) (description (string-ascii 1000)) (project-id uint))
  (let
    (
      (feature-id (var-get next-feature-id))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (get is-active project) err-invalid-status)
    (map-set features
      { feature-id: feature-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        project-id: project-id,
        status: status-proposed,
        vote-count: u0,
        created-at: block-height,
        updated-at: block-height
      }
    )
    (var-set next-feature-id (+ feature-id u1))
    (ok feature-id)
  )
)

;; Vote for a feature
(define-public (vote-for-feature (feature-id uint))
  (let
    (
      (feature (unwrap! (map-get? features { feature-id: feature-id }) err-not-found))
      (existing-vote (map-get? user-feature-votes { feature-id: feature-id, voter: tx-sender }))
    )
    ;; Check if user already voted
    (asserts! (is-none existing-vote) err-already-voted)
    ;; Check if feature is still open for voting
    (asserts! (< (get status feature) status-in-development) err-feature-closed)

    ;; Record the vote
    (map-set votes
      { feature-id: feature-id, voter: tx-sender }
      { voted-at: block-height }
    )
    (map-set user-feature-votes
      { feature-id: feature-id, voter: tx-sender }
      { has-voted: true }
    )

    ;; Update vote count
    (map-set features
      { feature-id: feature-id }
      (merge feature {
        vote-count: (+ (get vote-count feature) u1),
        updated-at: block-height
      })
    )
    (ok true)
  )
)

;; Update feature status (only project members)
(define-public (update-feature-status (feature-id uint) (new-status uint))
  (let
    (
      (feature (unwrap! (map-get? features { feature-id: feature-id }) err-not-found))
      (project-id (get project-id feature))
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (membership (map-get? project-members { project-id: project-id, member: tx-sender }))
    )
    ;; Check authorization
    (asserts! (or
      (is-eq tx-sender (get owner project))
      (is-some membership)
    ) err-unauthorized)
    ;; Validate status
    (asserts! (<= new-status status-rejected) err-invalid-status)

    (map-set features
      { feature-id: feature-id }
      (merge feature {
        status: new-status,
        updated-at: block-height
      })
    )
    (ok true)
  )
)

;; Deactivate project (only owner)
(define-public (deactivate-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-owner-only)
    (ok (map-set projects
      { project-id: project-id }
      (merge project { is-active: false })
    ))
  )
)

;; read only functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get feature details
(define-read-only (get-feature (feature-id uint))
  (map-get? features { feature-id: feature-id })
)

;; Check if user voted for feature
(define-read-only (has-user-voted (feature-id uint) (voter principal))
  (is-some (map-get? user-feature-votes { feature-id: feature-id, voter: voter }))
)

;; Get project member role
(define-read-only (get-member-role (project-id uint) (member principal))
  (map-get? project-members { project-id: project-id, member: member })
)

;; Get vote details
(define-read-only (get-vote (feature-id uint) (voter principal))
  (map-get? votes { feature-id: feature-id, voter: voter })
)

;; Get current feature ID counter
(define-read-only (get-next-feature-id)
  (var-get next-feature-id)
)

;; Get current project ID counter
(define-read-only (get-next-project-id)
  (var-get next-project-id)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  contract-owner
)

;; private functions
;;
