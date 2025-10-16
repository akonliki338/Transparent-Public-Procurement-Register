(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_INVALID_RATING (err u201))
(define-constant ERR_ALREADY_RATED (err u202))
(define-constant ERR_NOT_FOUND (err u203))

(define-map contractor-ratings
  {tender-id: uint, contractor: principal}
  {
    rating: uint,
    rated-by: principal,
    rated-at: uint
  }
)

(define-map contractor-reputation
  principal
  {
    total-rating: uint,
    rating-count: uint,
    completed-tenders: uint
  }
)

(define-public (rate-contractor (tender-id uint) (contractor principal) (rating uint) (tender-creator principal))
  (begin
    (asserts! (is-eq tx-sender tender-creator) ERR_UNAUTHORIZED)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR_INVALID_RATING)
    (asserts! (is-none (map-get? contractor-ratings {tender-id: tender-id, contractor: contractor})) ERR_ALREADY_RATED)
    
    (map-set contractor-ratings
      {tender-id: tender-id, contractor: contractor}
      {
        rating: rating,
        rated-by: tx-sender,
        rated-at: stacks-block-height
      }
    )
    
    (let ((current-rep (default-to {total-rating: u0, rating-count: u0, completed-tenders: u0}
                                   (map-get? contractor-reputation contractor))))
      (map-set contractor-reputation contractor
        {
          total-rating: (+ (get total-rating current-rep) rating),
          rating-count: (+ (get rating-count current-rep) u1),
          completed-tenders: (+ (get completed-tenders current-rep) u1)
        }
      )
    )
    (ok true)
  )
)

(define-read-only (get-contractor-reputation (contractor principal))
  (map-get? contractor-reputation contractor)
)

(define-read-only (get-average-rating (contractor principal))
  (match (map-get? contractor-reputation contractor)
    rep (if (> (get rating-count rep) u0)
            (some (/ (* (get total-rating rep) u100) (get rating-count rep)))
            none)
    none
  )
)

(define-read-only (get-tender-rating (tender-id uint) (contractor principal))
  (map-get? contractor-ratings {tender-id: tender-id, contractor: contractor})
)

(define-read-only (is-highly-rated (contractor principal))
  (match (get-average-rating contractor)
    avg-rating (>= avg-rating u400)
    false
  )
)
