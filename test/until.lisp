(in-package #:binstruct+.test)

(defbinstruct vector/until-struct ()
  (payload #() :type (vector/until (unsigned-byte 8) #'zerop))
  (tail 0 :type (unsigned-byte 8)))

(defbinalias (simple-vector/until-struct (:type simple-vector)) ()
  (simple-vector/until (unsigned-byte 16) #'zerop))

(define-test until :parent suite)

(define-test vector/until :parent until
  (is-rw-equalp (vector/until-struct)
    (#(7 0 8) (make-vector/until-struct :payload #(7 0) :tail 8))
    (#(0 8) (make-vector/until-struct :payload #(0) :tail 8))))

(define-test simple-vector/until :parent until
  (is-rw-equalp (simple-vector/until-struct)
    (#(1 0 0 0 2 0) #(1 0))))
