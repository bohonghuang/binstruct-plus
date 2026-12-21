(in-package #:binstruct+.test)

(defbinalias (integer-alias (:type (unsigned-byte 16))) () (unsigned-byte 16))

(define-test simple :parent suite)

(define-test defbinalias :parent simple
  (is-rw-equalp (integer-alias)
    (#(#x34 #x12) #x1234)))

(defbinalias (directional-integer (:type (unsigned-byte 16))) ()
  (binstruct+::rw (unsigned-byte 16) (unsigned-byte 8)))

(defbinio directional-integer (simple-array (unsigned-byte 8) (*)))

(define-test rw :parent simple
  (is = #x1234 (read-directional-integer
                (make-array 2 :element-type '(unsigned-byte 8)
                              :initial-contents '(#x34 #x12))))
  (is equalp #(#x34) (write-directional-integer nil #x34)))
