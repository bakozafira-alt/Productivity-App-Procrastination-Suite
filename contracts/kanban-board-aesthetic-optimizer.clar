;; Kanban Board Aesthetic Optimizer
;; A smart contract for managing color-coded task cards with visual satisfaction optimization

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-color (err u103))
(define-constant err-invalid-priority (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-invalid-position (err u106))

;; Data Variables
(define-data-var card-counter uint u0)
(define-data-var board-counter uint u0)
(define-data-var global-satisfaction-score uint u0)

;; Valid color schemes for aesthetic optimization
(define-constant valid-colors (list 
  "red" "blue" "green" "yellow" "purple" "orange"
))

;; Data Maps
(define-map cards
  { card-id: uint }
  {
    board-id: uint,
    title: (string-ascii 100),
    description: (string-utf8 500),
    color: (string-ascii 20),
    priority: uint,
    position: uint,
    owner: principal,
    created-at: uint,
    satisfaction-points: uint
  }
)

(define-map boards
  { board-id: uint }
  {
    name: (string-ascii 50),
    owner: principal,
    card-count: uint,
    total-satisfaction: uint,
    created-at: uint
  }
)

(define-map user-boards
  { user: principal, board-id: uint }
  { active: bool }
)

(define-map color-preferences
  { user: principal }
  { favorite-colors: (list 5 (string-ascii 20)) }
)

;; Private Functions

(define-private (is-valid-color (color (string-ascii 20)))
  (or
    (is-eq color "red")
    (or (is-eq color "blue")
    (or (is-eq color "green")
    (or (is-eq color "yellow")
    (or (is-eq color "purple")
    (or (is-eq color "orange")
    (or (is-eq color "pink")
    (or (is-eq color "teal")
    (or (is-eq color "lavender")
    (is-eq color "coral"))))))))))
)

(define-private (calculate-satisfaction-score (color (string-ascii 20)) (priority uint) (position uint))
  (let
    (
      (color-score (if (is-valid-color color) u50 u0))
      (priority-score (* priority u10))
      (position-score (/ u100 (+ position u1)))
    )
    (+ color-score (+ priority-score position-score))
  )
)

(define-private (is-board-owner (board-id uint) (user principal))
  (match (map-get? boards { board-id: board-id })
    board (is-eq (get owner board) user)
    false
  )
)

(define-private (is-card-owner (card-id uint) (user principal))
  (match (map-get? cards { card-id: card-id })
    card (is-eq (get owner card) user)
    false
  )
)

;; Public Functions

;; Create a new aesthetic board
(define-public (create-board (name (string-ascii 50)))
  (let
    (
      (new-board-id (+ (var-get board-counter) u1))
    )
    (map-set boards
      { board-id: new-board-id }
      {
        name: name,
        owner: tx-sender,
        card-count: u0,
        total-satisfaction: u0,
        created-at: stacks-block-height
      }
    )
    (map-set user-boards
      { user: tx-sender, board-id: new-board-id }
      { active: true }
    )
    (var-set board-counter new-board-id)
    (ok new-board-id)
  )
)

;; Create a color-coded card
(define-public (create-card 
  (board-id uint) 
  (title (string-ascii 100))
  (description (string-utf8 500))
  (color (string-ascii 20))
  (priority uint))
  (let
    (
      (new-card-id (+ (var-get card-counter) u1))
      (board-data (unwrap! (map-get? boards { board-id: board-id }) err-not-found))
      (new-position (get card-count board-data))
      (satisfaction (calculate-satisfaction-score color priority new-position))
    )
    (asserts! (is-board-owner board-id tx-sender) err-unauthorized)
    (asserts! (is-valid-color color) err-invalid-color)
    (asserts! (and (>= priority u1) (<= priority u10)) err-invalid-priority)
    
    (map-set cards
      { card-id: new-card-id }
      {
        board-id: board-id,
        title: title,
        description: description,
        color: color,
        priority: priority,
        position: new-position,
        owner: tx-sender,
        created-at: stacks-block-height,
        satisfaction-points: satisfaction
      }
    )
    
    (map-set boards
      { board-id: board-id }
      (merge board-data {
        card-count: (+ (get card-count board-data) u1),
        total-satisfaction: (+ (get total-satisfaction board-data) satisfaction)
      })
    )
    
    (var-set card-counter new-card-id)
    (var-set global-satisfaction-score 
      (+ (var-get global-satisfaction-score) satisfaction))
    
    (ok new-card-id)
  )
)

;; Rearrange card position for aesthetic optimization
(define-public (rearrange-card (card-id uint) (new-position uint))
  (let
    (
      (card-data (unwrap! (map-get? cards { card-id: card-id }) err-not-found))
      (board-data (unwrap! (map-get? boards { board-id: (get board-id card-data) }) err-not-found))
      (old-satisfaction (get satisfaction-points card-data))
      (new-satisfaction (calculate-satisfaction-score 
        (get color card-data) 
        (get priority card-data) 
        new-position))
    )
    (asserts! (is-card-owner card-id tx-sender) err-unauthorized)
    (asserts! (< new-position (get card-count board-data)) err-invalid-position)
    
    (map-set cards
      { card-id: card-id }
      (merge card-data {
        position: new-position,
        satisfaction-points: new-satisfaction
      })
    )
    
    (map-set boards
      { board-id: (get board-id card-data) }
      (merge board-data {
        total-satisfaction: (+ 
          (- (get total-satisfaction board-data) old-satisfaction)
          new-satisfaction)
      })
    )
    
    (ok new-satisfaction)
  )
)

;; Update card color for aesthetic improvement
(define-public (update-card-color (card-id uint) (new-color (string-ascii 20)))
  (let
    (
      (card-data (unwrap! (map-get? cards { card-id: card-id }) err-not-found))
      (old-satisfaction (get satisfaction-points card-data))
      (new-satisfaction (calculate-satisfaction-score 
        new-color 
        (get priority card-data) 
        (get position card-data)))
    )
    (asserts! (is-card-owner card-id tx-sender) err-unauthorized)
    (asserts! (is-valid-color new-color) err-invalid-color)
    
    (map-set cards
      { card-id: card-id }
      (merge card-data {
        color: new-color,
        satisfaction-points: new-satisfaction
      })
    )
    
    (ok new-satisfaction)
  )
)

;; Set user's favorite color preferences
(define-public (set-color-preferences (colors (list 5 (string-ascii 20))))
  (begin
    (map-set color-preferences
      { user: tx-sender }
      { favorite-colors: colors }
    )
    (ok true)
  )
)

;; Delete a card
(define-public (delete-card (card-id uint))
  (let
    (
      (card-data (unwrap! (map-get? cards { card-id: card-id }) err-not-found))
      (board-data (unwrap! (map-get? boards { board-id: (get board-id card-data) }) err-not-found))
    )
    (asserts! (is-card-owner card-id tx-sender) err-unauthorized)
    
    (map-delete cards { card-id: card-id })
    
    (map-set boards
      { board-id: (get board-id card-data) }
      (merge board-data {
        card-count: (- (get card-count board-data) u1),
        total-satisfaction: (- (get total-satisfaction board-data) 
          (get satisfaction-points card-data))
      })
    )
    
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-card (card-id uint))
  (map-get? cards { card-id: card-id })
)

(define-read-only (get-board (board-id uint))
  (map-get? boards { board-id: board-id })
)

(define-read-only (get-board-satisfaction (board-id uint))
  (match (map-get? boards { board-id: board-id })
    board (ok (get total-satisfaction board))
    err-not-found
  )
)

(define-read-only (get-global-satisfaction)
  (ok (var-get global-satisfaction-score))
)

(define-read-only (get-user-color-preferences (user principal))
  (map-get? color-preferences { user: user })
)

(define-read-only (get-card-count)
  (ok (var-get card-counter))
)

(define-read-only (get-board-count)
  (ok (var-get board-counter))
)

(define-read-only (is-valid-color-check (color (string-ascii 20)))
  (ok (is-valid-color color))
)

;; title: kanban-board-aesthetic-optimizer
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

