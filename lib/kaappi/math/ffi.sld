(define-library (kaappi math ffi)
  (import (scheme base) (kaappi ffi))
  (export %lerp %clamp %deg->rad %rad->deg
          %dot2d %mag2d %mag3d %dist2d
          %stats-reset %stats-push %stats-count
          %stats-mean %stats-variance %stats-std-dev
          %stats-min %stats-max %stats-sum)
  (begin
    (define %lib (ffi-open "libkaappi_math"))

    ;; Scalar operations
    (define %lerp     (ffi-fn %lib "kmath_lerp"       '(double double double) 'double))
    (define %clamp    (ffi-fn %lib "kmath_clamp"      '(double double double) 'double))
    (define %deg->rad (ffi-fn %lib "kmath_deg_to_rad" '(double) 'double))
    (define %rad->deg (ffi-fn %lib "kmath_rad_to_deg" '(double) 'double))

    ;; Vector operations
    (define %dot2d  (ffi-fn %lib "kmath_dot2d"  '(double double double double) 'double))
    (define %mag2d  (ffi-fn %lib "kmath_mag2d"  '(double double) 'double))
    (define %mag3d  (ffi-fn %lib "kmath_mag3d"  '(double double double) 'double))
    (define %dist2d (ffi-fn %lib "kmath_dist2d" '(double double double double) 'double))

    ;; Statistics accumulator
    (define %stats-reset    (ffi-fn %lib "kmath_stats_reset"    '() 'void))
    (define %stats-push     (ffi-fn %lib "kmath_stats_push"     '(double) 'void))
    (define %stats-count    (ffi-fn %lib "kmath_stats_count"    '() 'long))
    (define %stats-mean     (ffi-fn %lib "kmath_stats_mean"     '() 'double))
    (define %stats-variance (ffi-fn %lib "kmath_stats_variance" '() 'double))
    (define %stats-std-dev  (ffi-fn %lib "kmath_stats_std_dev"  '() 'double))
    (define %stats-min      (ffi-fn %lib "kmath_stats_min"      '() 'double))
    (define %stats-max      (ffi-fn %lib "kmath_stats_max"      '() 'double))
    (define %stats-sum      (ffi-fn %lib "kmath_stats_sum"      '() 'double))))
