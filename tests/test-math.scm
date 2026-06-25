(import (scheme base) (scheme write) (scheme inexact)
        (kaappi math))

(define pass 0)
(define fail 0)

(define-syntax check
  (syntax-rules (=>)
    ((_ expr => expected)
     (let ((result expr) (exp expected))
       (if (equal? result exp)
           (set! pass (+ pass 1))
           (begin
             (set! fail (+ fail 1))
             (display "FAIL: ") (write 'expr)
             (display " => ") (write result)
             (display ", expected ") (write exp)
             (newline)))))))

(define-syntax check-approx
  (syntax-rules (=>)
    ((_ expr => expected)
     (let ((result expr) (exp expected))
       (if (< (abs (- result exp)) 0.0001)
           (set! pass (+ pass 1))
           (begin
             (set! fail (+ fail 1))
             (display "FAIL: ") (write 'expr)
             (display " => ") (write result)
             (display ", expected ~") (write exp)
             (newline)))))))

;; --- lerp ---
(display "--- lerp ---") (newline)
(check-approx (lerp 0 10 0.0) => 0.0)
(check-approx (lerp 0 10 1.0) => 10.0)
(check-approx (lerp 0 10 0.5) => 5.0)
(check-approx (lerp -1 1 0.5) => 0.0)
(check-approx (lerp 100 200 0.25) => 125.0)

;; --- clamp ---
(display "--- clamp ---") (newline)
(check-approx (clamp 5 0 10) => 5.0)
(check-approx (clamp -3 0 10) => 0.0)
(check-approx (clamp 15 0 10) => 10.0)
(check-approx (clamp 0 0 10) => 0.0)
(check-approx (clamp 10 0 10) => 10.0)

;; --- angle conversion ---
(display "--- angle conversion ---") (newline)
(check-approx (deg->rad 0) => 0.0)
(check-approx (deg->rad 180) => 3.14159265)
(check-approx (deg->rad 90) => 1.5707963)
(check-approx (rad->deg 0) => 0.0)
(check-approx (rad->deg 3.14159265) => 180.0)

;; --- vec-dot ---
(display "--- vec-dot ---") (newline)
(check-approx (vec-dot '(1 0) '(0 1)) => 0.0)
(check-approx (vec-dot '(1 2 3) '(4 5 6)) => 32.0)
(check-approx (vec-dot '(3 4) '(3 4)) => 25.0)
(check-approx (vec-dot '() '()) => 0.0)

;; --- vec-magnitude ---
(display "--- vec-magnitude ---") (newline)
(check-approx (vec-magnitude '(3 4)) => 5.0)
(check-approx (vec-magnitude '(1 0)) => 1.0)
(check-approx (vec-magnitude '(0 0)) => 0.0)
(check-approx (vec-magnitude '(1 1 1 1)) => 2.0)

;; --- vec-distance ---
(display "--- vec-distance ---") (newline)
(check-approx (vec-distance '(0 0) '(3 4)) => 5.0)
(check-approx (vec-distance '(1 1) '(1 1)) => 0.0)
(check-approx (vec-distance '(0 0 0) '(1 1 1)) => 1.7320)

;; --- vec-normalize ---
(display "--- vec-normalize ---") (newline)
(let ((n (vec-normalize '(3 4))))
  (check-approx (car n) => 0.6)
  (check-approx (cadr n) => 0.8)
  (check-approx (vec-magnitude n) => 1.0))
(let ((n (vec-normalize '(0 0))))
  (check-approx (car n) => 0.0)
  (check-approx (cadr n) => 0.0))

;; --- mean ---
(display "--- mean ---") (newline)
(check-approx (mean '(1 2 3 4 5)) => 3.0)
(check-approx (mean '(10)) => 10.0)
(check-approx (mean '(-1 0 1)) => 0.0)
(check-approx (mean '(2.5 3.5)) => 3.0)

;; --- std-dev ---
(display "--- std-dev ---") (newline)
(check-approx (std-dev '(1 1 1 1)) => 0.0)
(check-approx (std-dev '(2 4 4 4 5 5 7 9)) => 2.0)

;; --- variance ---
(display "--- variance ---") (newline)
(check-approx (variance '(2 4 4 4 5 5 7 9)) => 4.0)
(check-approx (variance '(1 1 1)) => 0.0)

;; --- statistics ---
(display "--- statistics ---") (newline)
(let ((s (statistics '(1 2 3 4 5))))
  (check (cdr (assq 'count s)) => 5)
  (check-approx (cdr (assq 'mean s)) => 3.0)
  (check-approx (cdr (assq 'min s)) => 1.0)
  (check-approx (cdr (assq 'max s)) => 5.0)
  (check-approx (cdr (assq 'sum s)) => 15.0))

;; --- Results ---
(newline)
(display "=== Results ===") (newline)
(display "Passed: ") (display pass) (newline)
(display "Failed: ") (display fail) (newline)

(when (> fail 0)
  (display "TESTS FAILED") (newline)
  (exit 1))

(display "All tests pass.") (newline)
