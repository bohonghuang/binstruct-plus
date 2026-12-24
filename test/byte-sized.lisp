(in-package #:binstruct+.test)

(define-test byte-sized :parent suite)

(defbinstruct vector/byte-sized-struct (size)
  (prefix 0 :type (unsigned-byte 8))
  (entries #() :type (vector/byte-sized (unsigned-byte 16) size))
  (suffix 0 :type (unsigned-byte 8)))

(define-test vector/byte-sized :parent byte-sized
  (is-rw-equalp (vector/byte-sized-struct 2)
    (#(#xaa #x34 #x12 #xbb) (make-vector/byte-sized-struct :prefix #xaa :entries #(#x1234) :suffix #xbb))))

(defbinalias (simple-vector/byte-sized-struct (:type simple-vector)) (size)
  (simple-vector/byte-sized (vlq) size))

(define-test simple-vector/byte-sized :parent byte-sized
  (is-rw-equalp (simple-vector/byte-sized-struct 0)
    (#() #()))
  (is-rw-equalp (simple-vector/byte-sized-struct 3)
    (#(1 #x81 0) #(1 128))))

(defbinalias (simple-string/byte-sized-alias (:type simple-string)) (size)
  (simple-string/byte-sized size))

(defbinstruct simple-string/byte-sized-struct (size)
  (text "" :type (simple-string/byte-sized size))
  (tail 0 :type (unsigned-byte 8)))

(defbinstruct string-right-trim-struct (size)
  (text "" :type (string-right-trim (simple-string/byte-sized size) "é"))
  (tail 0 :type (unsigned-byte 8)))

(define-test simple-string/byte-sized :parent byte-sized
  (is-rw-equalp (simple-string/byte-sized-alias 0)
    (#() ""))
  (is-rw-equalp (simple-string/byte-sized-alias 9)
    (#(#x41 #xe4 #xb8 #xad 0 #xf0 #x9f #x98 #x80)
      (coerce (list #\A #\中 #\Null #\😀) 'simple-string)))
  (is-rw-equalp (string-right-trim-struct 7)
    (#(#xe4 #xb8 #x96 #xc3 #xa9 #xc3 #xa9 #xff)
      (make-string-right-trim-struct :text "世" :tail #xff)))
  (is-rw-equalp (simple-string/byte-sized-struct 2)
    (#(#xc3 #xa9 #xff) (make-simple-string/byte-sized-struct :text "é" :tail #xff))))
