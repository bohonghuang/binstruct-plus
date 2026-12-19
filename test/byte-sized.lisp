(in-package #:binstruct+.test)

(define-test byte-sized :parent suite)

(defbinstruct framed-vector (size)
  (prefix 0 :type (unsigned-byte 8))
  (entries #() :type (vector/byte-sized (unsigned-byte 16) size))
  (suffix 0 :type (unsigned-byte 8)))

(defbinio (framed-vector size) (simple-array (unsigned-byte 8) (*)))

(define-test vector/byte-sized :parent byte-sized
  (is-rw-equalp (framed-vector 2)
    (#(#xaa #x34 #x12 #xbb) (make-framed-vector :prefix #xaa :entries #(#x1234) :suffix #xbb)))
  (let* ((bytes #.(coerce #(#xaa #x34 #x12 #xbb) '(simple-array (unsigned-byte 8) (*))))
         (value (read-framed-vector bytes 2)))
    (fail (read-framed-vector bytes 1) parse-error)
    (fail (write-framed-vector nil value 1))
    (fail (write-framed-vector nil value 3))))

(defbinalias (numbers (:type simple-vector)) (size)
  (simple-vector/byte-sized (vlq) size))

(defbinio (numbers size) (simple-array (unsigned-byte 8) (*)))

(define-test simple-vector/byte-sized :parent byte-sized
  (is-rw-equalp (numbers 0)
    (#() #()))
  (is-rw-equalp (numbers 3)
    (#(1 #x81 0) #(1 128)))
  (true (typep (read-numbers #.(coerce #(1 #x81 0) '(simple-array (unsigned-byte 8) (*))) 3) 'simple-vector))
  (fail (read-numbers #.(coerce #(#x81) '(simple-array (unsigned-byte 8) (*))) 2) parse-error))

(defbinalias (zero-progress (:type simple-vector)) (size)
  (simple-vector/byte-sized null size))

(defbinio (zero-progress size))

(define-test zero-progress :parent byte-sized
  (fail (read-zero-progress #.(coerce #(0) '(simple-array (unsigned-byte 8) (*))) 1) parse-error))

(defbinalias (chars (:type simple-string)) (size) (simple-string/byte-sized size))

(defbinio (chars size) (simple-array (unsigned-byte 8) (*)))

(define-test simple-string/byte-sized :parent byte-sized
  (is-rw-equalp (chars 0)
    (#() ""))
  (let ((text (coerce (list #\A (code-char #x4e2d) #\Null (code-char #x1f600)) 'simple-string)))
    (is-rw-equalp (chars 9)
      (#(#x41 #xe4 #xb8 #xad 0 #xf0 #x9f #x98 #x80) text))
    (fail (read-chars #.(coerce #(#x41 #xe4 #xb8 #xad 0 #xf0 #x9f #x98 #x80) '(simple-array (unsigned-byte 8) (*))) 8) parse-error)
    (fail (write-chars nil text 8))))

(defbinstruct framed-chars (size)
  (text "" :type (simple-string/byte-sized size))
  (tail 0 :type (unsigned-byte 8)))

(defbinio (framed-chars size) stream)

(define-test framed-chars :parent byte-sized
  (is-rw-equalp (framed-chars 2)
    (#(#xc3 #xa9 #xff) (make-framed-chars :text (string (code-char #xe9)) :tail #xff)))
  (let* ((bytes #.(coerce #(#xc3 #xa9 #xff) '(simple-array (unsigned-byte 8) (*))))
         (value (read-framed-chars (flexi-streams:make-in-memory-input-stream bytes) 2))
         (output (flexi-streams:make-in-memory-output-stream)))
    (is equalp (make-framed-chars :text (string (code-char #xe9)) :tail #xff) value)
    (write-framed-chars output value 2)
    (is equalp bytes (flexi-streams:get-output-stream-sequence output))))
