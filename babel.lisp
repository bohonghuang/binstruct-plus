(in-package #:binstruct+)

(defun babel-string-to-octets (&rest args)
  (apply (find-symbol (string '#:string-to-octets) :babel) args))

(define-compiler-macro babel-string-to-octets (&whole form &rest args)
  (if (find-package :babel)
      `(,(find-symbol (string '#:string-to-octets) :babel) . ,args)
      form))

(defun babel-octets-to-string (&rest args)
  (apply (find-symbol (string '#:octets-to-string) :babel) args))

(define-compiler-macro babel-octets-to-string (&whole form &rest args)
  (if (find-package :babel)
      `(,(find-symbol (string '#:octets-to-string) :babel) . ,args)
      form))

(deftype babel-string (encoding &optional length (unit :character))
  (declare (ignore encoding))
  `(string ,(if (eq unit :character) (or length '*) '*)))

(deftype simple-babel-string (encoding &optional length (unit :character))
  (declare (ignore encoding))
  `(simple-array character (,(if (eq unit :character) (or length '*) '*))))

(deftype babel-character (encoding)
  (declare (ignore encoding))
  'character)

(defbinalias (babel-character/sized (:type t)) (encoding size)
  (satisfies
   (map (simple-array (unsigned-byte 8) (size))
        (lambda (octets)
          (ignore-errors (aref (babel-octets-to-string octets :encoding encoding :errorp t) 0)))
        (lambda (char)
          (babel-string-to-octets (string char) :encoding encoding :use-bom nil :errorp t)))
   #'identity))

(defbinalias (babel-character (:type character)) (encoding)
  (or (babel-character/sized encoding 1)
      (babel-character/sized encoding 2)
      (babel-character/sized encoding 3)
      (babel-character/sized encoding 4)))

(defbinstruct (babel-string/null-terminated (:type string) (:constructor progn) (:conc-name nil)) (encoding)
  (%data values :type (map (simple-array (satisfies (unsigned-byte 8) #'plusp) (*))
                           (rcurry #'babel-octets-to-string :encoding encoding :errorp t)
                           (rcurry #'babel-string-to-octets :encoding encoding :use-bom nil :errorp t)))
  (%terminator 0 :type (satisfies (unsigned-byte 8) #'zerop))
  (values "" :type (map null (constantly %data) (constantly nil))))

(defbinalias (babel-string/character-sized (:type string)) (encoding length)
  (array (babel-character encoding) (length)))

(defbinalias (babel-string/byte-sized (:type string)) (encoding length)
  (map (simple-array (unsigned-byte 8) (length))
       (rcurry #'babel-octets-to-string :encoding encoding :errorp t)
       (rcurry #'babel-string-to-octets :encoding encoding :use-bom nil :errorp t)))

(defbinalias (babel-string (:type string)) (encoding &optional length (unit :character))
  (ecase (null length)
    ((t) (babel-string/null-terminated encoding))
    ((nil) (ecase unit
             (:character (babel-string/character-sized encoding length))
             (:byte (babel-string/byte-sized encoding length))))))

(defbinalias (simple-babel-string (:type (simple-array character (*)))) (encoding &optional length (unit :character))
  (map (babel-string encoding length unit) (rcurry #'coerce '(simple-array character (*)))))
