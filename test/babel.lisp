(in-package #:binstruct+.test)

(defbinalias (encoded-character (:type character)) (encoding)
  (babel-character encoding))

(defbinalias (encoded-string (:type string)) (encoding &optional length (unit :character))
  (babel-string encoding length unit))

(defbinalias (simple-encoded-string (:type (simple-array character (*)))) (encoding &optional length (unit :character))
  (simple-babel-string encoding length unit))

(defbinstruct babel-string-right-trim-struct (encoding length size)
  (terminated "" :type (string-right-trim (babel-string encoding)))
  (characters "" :type (string-right-trim (babel-string encoding length)))
  (bytes "" :type (string-right-trim (babel-string encoding size :byte) "é")))

(define-test babel :parent suite)

(define-test babel-string :parent babel
  (is-rw-equalp (babel-string-right-trim-struct :utf-8 3 5)
    (#(#x41 0 #xc3 #xa9 0 0 #x42 #xc3 #xa9 #xc3 #xa9)
     (make-babel-string-right-trim-struct :terminated "A" :characters "é" :bytes "B")))
  (is-rw-equalp (encoded-string :cp1252)
    (#(#x80 #xa9 0 #xff) "€©")
    (#(0) ""))
  (is-rw-equalp (encoded-string :utf-8)
    (#(#xc3 #xa9 #x41 0 #xff) "éA"))
  (let ((text (coerce (list #\’ #\Null #\©) '(simple-array character (*)))))
    (is-rw-equalp (encoded-string :cp1252 3)
      (#(#x92 0 #xa9) text))
    (dolist (unit '(:character :byte))
      (is-rw-equalp (encoded-string :cp1252 3 unit)
        (#(#x92 0 #xa9) text))
      (is-rw-equalp (encoded-string :cp1252 0 unit)
        (#() "")))))

(define-test babel-character :parent babel
  (is-rw-equalp (encoded-character :cp1252)
    (#(#x80) #\€)
    (#(#xff) #\ÿ)))

(define-test simple-babel-string :parent babel
  (is-rw-equalp (simple-encoded-string :cp1252)
    (#(#x80 #xa9 0) "€©"))
  (let ((text (coerce (list #\’ #\Null #\©) '(simple-array character (*)))))
    (dolist (unit '(:character :byte))
      (is-rw-equalp (simple-encoded-string :cp1252 3 unit)
        (#(#x92 0 #xa9) text)))))
