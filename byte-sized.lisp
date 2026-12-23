(in-package #:binstruct+)

(defbinstruct (byte-sized-entry (:type t) (:constructor progn) (:conc-name nil)) (element end)
  (%before 0 :type position)
  (nil nil :type (satisfies (map null (constantly %before)) (rcurry #'< end)))
  (values nil :type (inline element))
  (nil nil :type (satisfies position (lambda (after) (and (< %before after) (<= after end))))))

(defbinstruct (vector/byte-sized (:type vector) (:constructor progn) (:conc-name nil)) (element size)
  (%start 0 :type position)
  (%end 0 :type (map null (constantly (+ %start size))))
  (values #() :type (array (byte-sized-entry (inline element) %end) (*)))
  (nil 0 :type (satisfies position (curry #'= %end))))

(defbinalias (simple-vector/byte-sized (:type simple-vector)) (element size)
  (map (vector/byte-sized (inline element) size) (rcurry #'coerce 'simple-vector)))

(defbinalias (simple-string/byte-sized (:type simple-string)) (&optional size)
  (ecase (null size)
    ((t) simple-string)
    ((nil) (map (simple-vector/byte-sized character size) (rcurry #'coerce 'simple-string)))))

(defbinalias (string/byte-sized (:type string)) (&optional size)
  (simple-string/byte-sized size))
