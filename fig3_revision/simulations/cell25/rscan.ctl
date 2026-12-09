(define eps 11)
(define r 0.18) ;; Radius placeholder
(define r_defect .772)
(define h (/ (sqrt 3) 2))

; (define freq1 0.345)
(define freq1 (- 0.33122362869198413 (* 0.25 (- r_defect 0.79617))))

;; Define the cubic unit cell
(set! geometry-lattice (make lattice (size 25 25 25)
                         (basis1 1 0 0)
                         (basis2 0 1 0)
			             (basis3 0 0 1)))

(define (c->l . args) (cartesian->lattice (apply vector3 args)))

; Define the geometry list
(define geometry (list))

; Loop to create cylinders in a 2D array
(do ((i -12 (+ i 1))) ((= i 13) geometry)
  (do ((j -12 (+ j 1))) ((= j 13))
     (do ((k -12 (+ k 1))) ((= k 13))
        (set! geometry (cons (make cylinder
                                 (center (+ i 0.25) (+ j 0.25) (+ k 0.25))
                                 (height h)
                                 (radius r) ;; Use the radius placeholder
                                 (material (make dielectric (epsilon eps)))
                                 (axis 1 1 1))
                         geometry))
	(set! geometry (cons (make cylinder
                                 (center (- i 0.25) (- j 0.25) (+ k 0.25))
                                 (height h)
                                 (radius r) ;; Use the radius placeholder
                                 (material (make dielectric (epsilon eps)))
                                 (axis -1 -1 1))
                         geometry))
	(set! geometry (cons (make cylinder
                                 (center (- i 0.25) (+ j 0.25) (- k 0.25))
                                 (height h)
                                 (radius r) ;; Use the radius placeholder
                                 (material (make dielectric (epsilon eps)))
                                 (axis -1 1 -1))
                         geometry))
	(set! geometry (cons (make cylinder
                                 (center (+ i 0.25) (- j 0.25) (- k 0.25))
                                 (height h)
                                 (radius r) ;; Use the radius placeholder
                                 (material (make dielectric (epsilon eps)))
                                 (axis 1 -1 -1))
                         geometry))


)))



(set! geometry (cons (make sphere
                                 (center 0 0 0)
                                 (radius r_defect)
                                 (material (make dielectric (epsilon eps))))
                         geometry))


(set! pml-layers (list (make absorber (thickness 9)) ))
(set-param! resolution 16)
(define-param fcen 0.33)
(define-param df 0.03)

(set! sources (list
               (make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ex)
                (center 0.45 0.1 0))
		
		(make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ez)
                (center 0.1 -0.12 0.3))

		(make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ey)
                (center 0.4 0.1 0.2))

               ;; Additional sources
               (make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ex)
                (center 0.2 -0.04 -0.3))

               (make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ez)
                (center -0.5 0.7 0.1))

               (make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ey)
                (center 0.1 0.5 0.4))
                
                (make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ex)
                (center -0.6 0.15 0.3))
                
                (make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ey)
                (center 0.2 0.5 -0.8))
                
                (make source
                (src (make gaussian-src (frequency freq1) (fwidth df)))
                (component Ez)
                (center 0.6 0.15 0.2))))

(run-sources+ 800
              (at-beginning output-epsilon)
              (after-sources (harminv Ex (vector3 0.6 -0.1 0) freq1 df))
              (after-sources (harminv Ey (vector3 0.5 0.1 0.2) freq1 df))
              (after-sources (harminv Ez (vector3 0.45 0.1 0) freq1 df))
              (after-sources (harminv Ex (vector3 -0.2 -0.1 0.7) freq1 df))
              (after-sources (harminv Ey (vector3 0.1 0.3 0.5) freq1 df))
              (after-sources (harminv Ez (vector3 0.5 -0.1 0.2) freq1 df)))

(run-until (/ 2 freq1) (at-every (/ 1 freq1 20)
                              output-efield-x output-efield-y output-efield-z
                              output-bfield-x output-bfield-y output-bfield-z))
