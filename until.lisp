(in-package #:binstruct+)

(defbinstruct (vector/until (:type vector) (:constructor progn) (:conc-name nil)) (element predicate)
  (values #() :type (array (satisfies (map (inline element) (the (function (t) (or t null)) #'values)) (complement predicate)) (*)))
  (nil nil :type (rw (map (satisfies (inline element) predicate) (lambda (element) (vector-push-extend element values))) null)))

(defbinalias (simple-vector/until (:type simple-vector)) (element predicate)
  (map (vector/until (inline element) predicate) (rcurry #'coerce 'simple-vector)))
