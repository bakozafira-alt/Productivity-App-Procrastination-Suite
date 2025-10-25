;; Todo Migration Assistant
;; A smart contract for managing productivity system migrations and task transfers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-migration (err u204))
(define-constant err-system-not-active (err u205))
(define-constant err-max-systems-reached (err u206))

;; Data Variables
(define-data-var system-counter uint u0)
(define-data-var migration-counter uint u0)
(define-data-var task-counter uint u0)
(define-data-var total-migrations uint u0)

;; Maximum systems per user to prevent abuse
(define-constant max-systems-per-user u20)

;; Data Maps

;; Productivity systems registry
(define-map systems
  { system-id: uint }
  {
    name: (string-ascii 50),
    description: (string-utf8 200),
    owner: principal,
    created-at: uint,
    active: bool,
    task-count: uint,
    migration-count: uint
  }
)

;; User's productivity systems
(define-map user-systems
  { user: principal, system-id: uint }
  { 
    active: bool,
    last-used: uint
  }
)

;; Tasks within systems
(define-map tasks
  { task-id: uint }
  {
    system-id: uint,
    title: (string-ascii 100),
    description: (string-utf8 500),
    status: (string-ascii 20),
    owner: principal,
    created-at: uint,
    completed-at: (optional uint),
    migrated-from: (optional uint)
  }
)

;; Migration history
(define-map migrations
  { migration-id: uint }
  {
    from-system: uint,
    to-system: uint,
    user: principal,
    task-count: uint,
    migrated-at: uint,
    reason: (string-utf8 200)
  }
)

;; System statistics per user
(define-map user-stats
  { user: principal }
  {
    total-systems: uint,
    total-migrations: uint,
    active-system: (optional uint)
  }
)

;; System preferences
(define-map system-preferences
  { user: principal, system-id: uint }
  {
    auto-migrate: bool,
    keep-completed: bool,
    notification-enabled: bool
  }
)

;; Private Functions

(define-private (is-system-owner (system-id uint) (user principal))
  (match (map-get? systems { system-id: system-id })
    system (is-eq (get owner system) user)
    false
  )
)

(define-private (is-task-owner (task-id uint) (user principal))
  (match (map-get? tasks { task-id: task-id })
    task (is-eq (get owner task) user)
    false
  )
)

(define-private (get-user-system-count (user principal))
  (match (map-get? user-stats { user: user })
    stats (get total-systems stats)
    u0
  )
)

(define-private (increment-user-systems (user principal))
  (let
    (
      (current-stats (default-to 
        { total-systems: u0, total-migrations: u0, active-system: none }
        (map-get? user-stats { user: user })))
    )
    (map-set user-stats
      { user: user }
      (merge current-stats {
        total-systems: (+ (get total-systems current-stats) u1)
      })
    )
  )
)

;; Public Functions

;; Register a new productivity system
(define-public (register-system (name (string-ascii 50)) (description (string-utf8 200)))
  (let
    (
      (new-system-id (+ (var-get system-counter) u1))
      (user-system-count (get-user-system-count tx-sender))
    )
    (asserts! (< user-system-count max-systems-per-user) err-max-systems-reached)
    
    (map-set systems
      { system-id: new-system-id }
      {
        name: name,
        description: description,
        owner: tx-sender,
        created-at: stacks-block-height,
        active: true,
        task-count: u0,
        migration-count: u0
      }
    )
    
    (map-set user-systems
      { user: tx-sender, system-id: new-system-id }
      { active: true, last-used: stacks-block-height }
    )
    
    (increment-user-systems tx-sender)
    (var-set system-counter new-system-id)
    
    (ok new-system-id)
  )
)

;; Create a task in a system
(define-public (create-task 
  (system-id uint)
  (title (string-ascii 100))
  (description (string-utf8 500))
  (status (string-ascii 20)))
  (let
    (
      (new-task-id (+ (var-get task-counter) u1))
      (system-data (unwrap! (map-get? systems { system-id: system-id }) err-not-found))
    )
    (asserts! (is-system-owner system-id tx-sender) err-unauthorized)
    (asserts! (get active system-data) err-system-not-active)
    
    (map-set tasks
      { task-id: new-task-id }
      {
        system-id: system-id,
        title: title,
        description: description,
        status: status,
        owner: tx-sender,
        created-at: stacks-block-height,
        completed-at: none,
        migrated-from: none
      }
    )
    
    (map-set systems
      { system-id: system-id }
      (merge system-data {
        task-count: (+ (get task-count system-data) u1)
      })
    )
    
    (var-set task-counter new-task-id)
    (ok new-task-id)
  )
)

;; Migrate tasks from one system to another
(define-public (migrate-tasks 
  (from-system uint)
  (to-system uint)
  (task-ids (list 20 uint))
  (reason (string-utf8 200)))
  (let
    (
      (new-migration-id (+ (var-get migration-counter) u1))
      (from-system-data (unwrap! (map-get? systems { system-id: from-system }) err-not-found))
      (to-system-data (unwrap! (map-get? systems { system-id: to-system }) err-not-found))
      (task-count (len task-ids))
    )
    (asserts! (is-system-owner from-system tx-sender) err-unauthorized)
    (asserts! (is-system-owner to-system tx-sender) err-unauthorized)
    (asserts! (get active to-system-data) err-system-not-active)
    (asserts! (not (is-eq from-system to-system)) err-invalid-migration)
    
    ;; Record migration
    (map-set migrations
      { migration-id: new-migration-id }
      {
        from-system: from-system,
        to-system: to-system,
        user: tx-sender,
        task-count: task-count,
        migrated-at: stacks-block-height,
        reason: reason
      }
    )
    
    ;; Update system statistics
    (map-set systems
      { system-id: to-system }
      (merge to-system-data {
        task-count: (+ (get task-count to-system-data) task-count),
        migration-count: (+ (get migration-count to-system-data) u1)
      })
    )
    
    ;; Update user stats
    (let
      (
        (current-stats (default-to 
          { total-systems: u0, total-migrations: u0, active-system: none }
          (map-get? user-stats { user: tx-sender })))
      )
      (map-set user-stats
        { user: tx-sender }
        (merge current-stats {
          total-migrations: (+ (get total-migrations current-stats) u1),
          active-system: (some to-system)
        })
      )
    )
    
    (var-set migration-counter new-migration-id)
    (var-set total-migrations (+ (var-get total-migrations) u1))
    
    (ok new-migration-id)
  )
)

;; Deactivate a productivity system
(define-public (deactivate-system (system-id uint))
  (let
    (
      (system-data (unwrap! (map-get? systems { system-id: system-id }) err-not-found))
    )
    (asserts! (is-system-owner system-id tx-sender) err-unauthorized)
    
    (map-set systems
      { system-id: system-id }
      (merge system-data { active: false })
    )
    
    (map-set user-systems
      { user: tx-sender, system-id: system-id }
      { active: false, last-used: stacks-block-height }
    )
    
    (ok true)
  )
)

;; Reactivate a productivity system
(define-public (reactivate-system (system-id uint))
  (let
    (
      (system-data (unwrap! (map-get? systems { system-id: system-id }) err-not-found))
    )
    (asserts! (is-system-owner system-id tx-sender) err-unauthorized)
    
    (map-set systems
      { system-id: system-id }
      (merge system-data { active: true })
    )
    
    (map-set user-systems
      { user: tx-sender, system-id: system-id }
      { active: true, last-used: stacks-block-height }
    )
    
    (ok true)
  )
)

;; Update task status
(define-public (update-task-status (task-id uint) (new-status (string-ascii 20)))
  (let
    (
      (task-data (unwrap! (map-get? tasks { task-id: task-id }) err-not-found))
      (completed-time (if (is-eq new-status "completed") (some stacks-block-height) none))
    )
    (asserts! (is-task-owner task-id tx-sender) err-unauthorized)
    
    (map-set tasks
      { task-id: task-id }
      (merge task-data {
        status: new-status,
        completed-at: completed-time
      })
    )
    
    (ok true)
  )
)

;; Set system preferences
(define-public (set-preferences 
  (system-id uint)
  (auto-migrate bool)
  (keep-completed bool)
  (notification-enabled bool))
  (begin
    (asserts! (is-system-owner system-id tx-sender) err-unauthorized)
    
    (map-set system-preferences
      { user: tx-sender, system-id: system-id }
      {
        auto-migrate: auto-migrate,
        keep-completed: keep-completed,
        notification-enabled: notification-enabled
      }
    )
    
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-system (system-id uint))
  (map-get? systems { system-id: system-id })
)

(define-read-only (get-task (task-id uint))
  (map-get? tasks { task-id: task-id })
)

(define-read-only (get-migration (migration-id uint))
  (map-get? migrations { migration-id: migration-id })
)

(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

(define-read-only (get-system-preferences (user principal) (system-id uint))
  (map-get? system-preferences { user: user, system-id: system-id })
)

(define-read-only (get-total-systems)
  (ok (var-get system-counter))
)

(define-read-only (get-total-migrations)
  (ok (var-get total-migrations))
)

(define-read-only (get-total-tasks)
  (ok (var-get task-counter))
)

(define-read-only (is-system-active (system-id uint))
  (match (map-get? systems { system-id: system-id })
    system (ok (get active system))
    err-not-found
  )
)

;; title: todo-migration-assistant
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

