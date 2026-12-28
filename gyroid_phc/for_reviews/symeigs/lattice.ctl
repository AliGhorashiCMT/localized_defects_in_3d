(define-param epsin 16.0)
(define-param epsout 1.0)
(define-param defectr 0.5)
(define-param supercell 1)
(define-param epssphere 1.0)
(define-param res 12)
(define-param prefix "supercell")
(define-param Ws (list (matrix3x3 (vector3 -1.0 0.0 0.0) (vector3 0.0 -1.0 0.0) (vector3 0.0 0.0 -1.0))))
(define-param ws (list (vector3 0.0 0.0 0.0)))
(define-param opidxs (list (list 1)))
(define-param isoval 1.1)
(define-param kvecs (list (vector3 0.0 0.0 0.0))) 
(define twopi 6.28318530718)
(include "aux-functionality.scm")
(include "print-symeigs.scm")

(set! num-bands 10)
(set! resolution res)
(define a (/ 1 2))
(define basissize (/ (sqrt 3) 2))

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

(set! k-points kvecs)

(set! num-bands (* (* (* supercell supercell) supercell) 5) )
(init-params NO-PARITY false)

(cond ((not (null? Ws)) ; run only if some {W|w} operations were provided
    (do ((i 0 (+ i 1))) ((= i (length kvecs)))
        (let ( (opidxs-i (list-ref opidxs i)) )
            ; solve for eigenmodes at current k-point
            (solve-kpoint (list-ref kvecs i))

            ; loop over each {W|w} operation referenced by opidxs[i] at kvecs[i]
            (do ((j 0 (+ j 1))) ((= j (length opidxs-i)))
                (let* ( (idx (list-ref opidxs-i j))
                        (W   (list-ref Ws       (- idx 1)))
                        (w   (list-ref ws       (- idx 1))) )
                    ; compute & print {W|w}[opidxs[i][j]] sym-eigs at k[i]
                    (print-symeigs (+ i 1) W w (compute-symmetries W w))
                )
            )
        )
    )
))
(do ((band 1 (+ band 1)))
    ((> band num-bands))
    (output-dpwr band))

(do ((band 1 (+ band 1)))
    ((> band num-bands))
    (output-efield band))

(quit)


