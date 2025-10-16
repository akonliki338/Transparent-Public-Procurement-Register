(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_ALREADY_EXISTS (err u103))
(define-constant ERR_TENDER_CLOSED (err u104))
(define-constant ERR_BID_EXISTS (err u105))
(define-constant ERR_INVALID_STATUS (err u106))

(define-data-var next-tender-id uint u1)
(define-data-var next-bid-id uint u1)
(define-data-var next-payment-id uint u1)

(define-map tenders 
  uint 
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    budget: uint,
    deadline: uint,
    status: (string-ascii 20),
    winner: (optional principal),
    created-by: principal,
    created-at: uint
  }
)

(define-map bids
  uint
  {
    tender-id: uint,
    bidder: principal,
    amount: uint,
    proposal: (string-ascii 500),
    submitted-at: uint
  }
)

(define-map payments
  uint
  {
    tender-id: uint,
    recipient: principal,
    amount: uint,
    description: (string-ascii 200),
    paid-at: uint,
    paid-by: principal
  }
)

(define-map tender-bids
  {tender-id: uint, bidder: principal}
  uint
)

(define-public (create-tender (title (string-ascii 100)) (description (string-ascii 500)) (budget uint) (deadline uint))
  (let ((tender-id (var-get next-tender-id)))
    (asserts! (> budget u0) ERR_INVALID_AMOUNT)
    (asserts! (> deadline (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1)))) ERR_INVALID_AMOUNT)
    (map-set tenders tender-id
      {
        title: title,
        description: description,
        budget: budget,
        deadline: deadline,
        status: "open",
        winner: none,
        created-by: tx-sender,
        created-at: stacks-block-height
      }
    )
    (var-set next-tender-id (+ tender-id u1))
    (ok tender-id)
  )
)

(define-public (submit-bid (tender-id uint) (amount uint) (proposal (string-ascii 500)))
  (let 
    (
      (tender (unwrap! (map-get? tenders tender-id) ERR_NOT_FOUND))
      (bid-id (var-get next-bid-id))
    )
    (asserts! (is-eq (get status tender) "open") ERR_TENDER_CLOSED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (<= amount (get budget tender)) ERR_INVALID_AMOUNT)
    (asserts! (< (unwrap-panic (get-stacks-block-info? time (- stacks-block-height u1))) (get deadline tender)) ERR_TENDER_CLOSED)
    (asserts! (is-none (map-get? tender-bids {tender-id: tender-id, bidder: tx-sender})) ERR_BID_EXISTS)
    
    (map-set bids bid-id
      {
        tender-id: tender-id,
        bidder: tx-sender,
        amount: amount,
        proposal: proposal,
        submitted-at: stacks-block-height
      }
    )
    (map-set tender-bids {tender-id: tender-id, bidder: tx-sender} bid-id)
    (var-set next-bid-id (+ bid-id u1))
    (ok bid-id)
  )
)

(define-public (award-tender (tender-id uint) (winner principal))
  (let ((tender (unwrap! (map-get? tenders tender-id) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get created-by tender)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status tender) "open") ERR_INVALID_STATUS)
    (asserts! (is-some (map-get? tender-bids {tender-id: tender-id, bidder: winner})) ERR_NOT_FOUND)
    
    (map-set tenders tender-id
      (merge tender {status: "awarded", winner: (some winner)})
    )
    (ok true)
  )
)

(define-public (record-payment (tender-id uint) (recipient principal) (amount uint) (description (string-ascii 200)))
  (let 
    (
      (tender (unwrap! (map-get? tenders tender-id) ERR_NOT_FOUND))
      (payment-id (var-get next-payment-id))
    )
    (asserts! (is-eq tx-sender (get created-by tender)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status tender) "awarded") ERR_INVALID_STATUS)
    (asserts! (is-eq (some recipient) (get winner tender)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    (map-set payments payment-id
      {
        tender-id: tender-id,
        recipient: recipient,
        amount: amount,
        description: description,
        paid-at: stacks-block-height,
        paid-by: tx-sender
      }
    )
    (var-set next-payment-id (+ payment-id u1))
    (ok payment-id)
  )
)

(define-public (close-tender (tender-id uint))
  (let ((tender (unwrap! (map-get? tenders tender-id) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get created-by tender)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status tender) "open") ERR_INVALID_STATUS)
    
    (map-set tenders tender-id
      (merge tender {status: "closed"})
    )
    (ok true)
  )
)

(define-read-only (get-tender (tender-id uint))
  (map-get? tenders tender-id)
)

(define-read-only (get-bid (bid-id uint))
  (map-get? bids bid-id)
)

(define-read-only (get-payment (payment-id uint))
  (map-get? payments payment-id)
)

(define-read-only (get-tender-bid (tender-id uint) (bidder principal))
  (match (map-get? tender-bids {tender-id: tender-id, bidder: bidder})
    bid-id (map-get? bids bid-id)
    none
  )
)

(define-read-only (get-next-tender-id)
  (var-get next-tender-id)
)

(define-read-only (get-next-bid-id)
  (var-get next-bid-id)
)

(define-read-only (get-next-payment-id)
  (var-get next-payment-id)
)
