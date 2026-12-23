(in-package #:binstruct+.test)

(defbinalias (u16-alias (:type (unsigned-byte 16))) () (unsigned-byte 16))

(define-test simple :parent suite)

(define-test defbinalias :parent simple
  (is-rw-equalp (u16-alias)
    (#(#x34 #x12) #x1234)))

(defbinalias (rw-u8 (:type (unsigned-byte 8))) ()
  (rw (map (unsigned-byte 8) (lambda (byte) (logxor byte 1)))
      (map (unsigned-byte 8) #'identity (lambda (byte) (logxor byte 1)))))

(define-test rw :parent simple
  (is-rw-equalp (rw-u8)
    (#(#x34) #x35)))
