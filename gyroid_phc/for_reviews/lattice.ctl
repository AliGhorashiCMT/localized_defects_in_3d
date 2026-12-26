(define-param epsin 16.0)
(define-param epsout 1.0)
(define-param defectr 0.5)
(define-param supercell 1)
(define-param epssphere 1.0)
(define-param res 12)
(define-param prefix "supercell")

(define-param isoval 1.1)

(define twopi 6.28318530718)
(set! num-bands 10)
(set! resolution res)
(define a (/ 1 2))
(define basissize (/ (sqrt 3) 2))
(define gamma (vector3 0 0 0))
;(define H (vector3 -0.5 0.5 0.5))
;I think the paper has a different definition of H, not sure it matters...
(define H (vector3 0.5 -0.5 0.5))
;Also has a different convention for N
(define N (vector3 0.5 0 -0.5))

;(define N (vector3 0 0.5 0))
(define P (vector3 0.25 0.25 0.25))
(set! filename-prefix prefix)
(set! geometry-lattice (make lattice (size supercell supercell supercell)
            (basis1 (vector3 (* a -1) a a)) (basis2 (vector3 a (* a -1)  a)) (basis3 (vector3 a a (* a -1)))
            (basis-size basissize basissize basissize)))

(define (epsxyz x y z)
     (+ (* (sin x) (cos y))  (* (sin y) (cos z)) (* (sin z) (cos x)))
)

(define (doublegyroid v)
        (cond ((> (abs (epsxyz (* twopi (vector3-x v)) (* twopi (vector3-y v))  (* twopi (vector3-z v)))) isoval) epsin)
        (else epsout))
)

(define (doublegyroid-primitive v)
	(doublegyroid (vector3 (* (+ (* (vector3-x v) -1) (vector3-y v) (vector3-z v)) a) 
	(* (+ (* (vector3-y v) -1) (vector3-x v) (vector3-z v)) a)
	(* (+ (* (vector3-z v) -1) (vector3-y v) (vector3-x v)) a))) 
)

(set! default-material (make material-function (epsilon-func doublegyroid-primitive)))

(define diel (make dielectric (epsilon epssphere)))
(define defect (make dielectric (epsilon epsin)))


(set! geometry (append geometry 
                      (list (make sphere (center 0 0 0) 
                                  (radius defectr)
                                  (material defect)))))

(set! k-points (list gamma))
;(set! k-points (list N gamma H P N))
;(set! k-points (interpolate 100 k-points))


(set! num-bands (* (* (* supercell supercell) supercell) 5) )
(init-params NO-PARITY false)
(output-epsilon)
(run)


