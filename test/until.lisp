(in-package #:binstruct+.test)

(defbinstruct until-packet ()
  (payload #() :type (vector/until (unsigned-byte 8) #'zerop))
  (tail 0 :type (unsigned-byte 8)))

(defbinio until-packet (simple-array (unsigned-byte 8) (*)))

(defbinalias (until-words (:type simple-vector)) ()
  (simple-vector/until (unsigned-byte 16) #'zerop))

(defbinio until-words (simple-array (unsigned-byte 8) (*)))

(define-test until :parent suite
  (is-rw-equalp (until-packet)
    (#(7 0 8) (make-until-packet :payload #(7 0) :tail 8))
    (#(0 8) (make-until-packet :payload #(0) :tail 8)))
  (let ((words (read-until-words (make-array 6 :element-type '(unsigned-byte 8)
                                            :initial-contents '(1 0 0 0 2 0)))))
    (true (typep words 'simple-vector))
    (is equalp #(1 0) words)
    (is equalp #(1 0 0 0) (write-until-words nil words))))
