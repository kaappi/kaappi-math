(define-library (kaappi math)
  (import (scheme base)
          (kaappi math ffi))
  (export lerp clamp deg->rad rad->deg
          vec-dot vec-magnitude vec-distance vec-normalize
          mean std-dev variance statistics)
  (begin

    ;; Scalar operations
    (define (lerp a b t) (%lerp (exact->inexact a) (exact->inexact b) (exact->inexact t)))
    (define (clamp x lo hi) (%clamp (exact->inexact x) (exact->inexact lo) (exact->inexact hi)))
    (define (deg->rad d) (%deg->rad (exact->inexact d)))
    (define (rad->deg r) (%rad->deg (exact->inexact r)))

    ;; Vector operations (lists of numbers)
    (define (vec-dot a b)
      (if (or (null? a) (null? b))
          0.0
          (let ((la (length a)) (lb (length b)))
            (if (not (= la lb))
                (error "vec-dot: vectors must have same length" la lb)
                (let loop ((xs a) (ys b) (acc 0.0))
                  (if (null? xs)
                      acc
                      (loop (cdr xs) (cdr ys)
                            (+ acc (* (car xs) (car ys))))))))))

    (define (vec-magnitude v)
      (sqrt (vec-dot v v)))

    (define (vec-distance a b)
      (if (not (= (length a) (length b)))
          (error "vec-distance: vectors must have same length")
          (let ((diff (map - a b)))
            (vec-magnitude diff))))

    (define (vec-normalize v)
      (let ((mag (vec-magnitude v)))
        (if (zero? mag)
            v
            (map (lambda (x) (/ x mag)) v))))

    ;; Statistics (uses Zig accumulator for numerical stability)
    (define (statistics lst)
      (%stats-reset)
      (for-each (lambda (x) (%stats-push (exact->inexact x))) lst)
      (list (cons 'count (%stats-count))
            (cons 'mean (%stats-mean))
            (cons 'std-dev (%stats-std-dev))
            (cons 'variance (%stats-variance))
            (cons 'min (%stats-min))
            (cons 'max (%stats-max))
            (cons 'sum (%stats-sum))))

    (define (mean lst)
      (%stats-reset)
      (for-each (lambda (x) (%stats-push (exact->inexact x))) lst)
      (%stats-mean))

    (define (variance lst)
      (%stats-reset)
      (for-each (lambda (x) (%stats-push (exact->inexact x))) lst)
      (%stats-variance))

    (define (std-dev lst)
      (%stats-reset)
      (for-each (lambda (x) (%stats-push (exact->inexact x))) lst)
      (%stats-std-dev))))
