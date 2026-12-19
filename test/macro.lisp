(in-package #:binstruct+.test)

(defbinalias (integer-alias (:type (unsigned-byte 16))) () (unsigned-byte 16))

(define-test macro :parent suite
  (is-rw-equalp (integer-alias)
    (#(#x34 #x12) #x1234)))
