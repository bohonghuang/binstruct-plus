(in-package #:binstruct+.test)

(defbinalias (vlq/u8vector (:type (unsigned-byte 64))) () (vlq))

(defbinio vlq/u8vector (simple-array (unsigned-byte 8) (*)))

(define-test vlq :parent suite
  (is-rw-equalp (vlq/u8vector)
    (#(0) 0)
    (#(127) 127)
    (#(#x81 0) 128)
    (#(#x81 #x80 0) #x4000)
    (#(#x80 0) 0))
  (is equalp #(0) (write-vlq/u8vector nil 0))
  (fail (read-vlq/u8vector #.(coerce #(#x81) '(simple-array (unsigned-byte 8) (*)))) parse-error))
