(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_INVALID_AMOUNT (err u301))
(define-constant ERR_DEPOSIT_EXISTS (err u302))
(define-constant ERR_NO_DEPOSIT (err u303))
(define-constant ERR_ALREADY_REFUNDED (err u304))
(define-constant ERR_WINNER_CANNOT_REFUND (err u305))

(define-constant DEPOSIT_PERCENTAGE u5)

(define-map bid-deposits
  {tender-id: uint, bidder: principal}
  {
    amount: uint,
    deposited-at: uint,
    refunded: bool
  }
)

(define-map tender-deposit-total
  uint
  uint
)

(define-public (deposit-for-bid (tender-id uint) (bid-amount uint))
  (let
    (
      (deposit-amount (/ (* bid-amount DEPOSIT_PERCENTAGE) u100))
      (current-total (default-to u0 (map-get? tender-deposit-total tender-id)))
    )
    (asserts! (> deposit-amount u0) ERR_INVALID_AMOUNT)
    (asserts! (is-none (map-get? bid-deposits {tender-id: tender-id, bidder: tx-sender})) ERR_DEPOSIT_EXISTS)
    
    (try! (stx-transfer? deposit-amount tx-sender (as-contract tx-sender)))
    
    (map-set bid-deposits
      {tender-id: tender-id, bidder: tx-sender}
      {
        amount: deposit-amount,
        deposited-at: stacks-block-height,
        refunded: false
      }
    )
    
    (map-set tender-deposit-total tender-id (+ current-total deposit-amount))
    (ok deposit-amount)
  )
)

(define-public (refund-deposit (tender-id uint) (bidder principal))
  (let
    (
      (deposit (unwrap! (map-get? bid-deposits {tender-id: tender-id, bidder: bidder}) ERR_NO_DEPOSIT))
      (current-total (default-to u0 (map-get? tender-deposit-total tender-id)))
    )
    (asserts! (is-eq (get refunded deposit) false) ERR_ALREADY_REFUNDED)
    
    (map-set bid-deposits
      {tender-id: tender-id, bidder: bidder}
      (merge deposit {refunded: true})
    )
    
    (map-set tender-deposit-total tender-id (- current-total (get amount deposit)))
    
    (as-contract (stx-transfer? (get amount deposit) tx-sender bidder))
  )
)

(define-read-only (get-deposit (tender-id uint) (bidder principal))
  (map-get? bid-deposits {tender-id: tender-id, bidder: bidder})
)

(define-read-only (get-tender-total-deposits (tender-id uint))
  (default-to u0 (map-get? tender-deposit-total tender-id))
)

(define-read-only (calculate-required-deposit (bid-amount uint))
  (/ (* bid-amount DEPOSIT_PERCENTAGE) u100)
)
