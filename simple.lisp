(in-package #:binstruct+)

(defmacro defbinalias (name-and-options lambda-list parser)
  (destructuring-bind (name &rest options) (ensure-list name-and-options)
    (destructuring-bind (&key (type name typep)) (mappend #'identity options)
      (unless typep
        (let ((inferred-type (binstruct::lisp-type parser)))
          (unless (eq inferred-type t)
            (setf type inferred-type))))
      `(defbinstruct (,name (:type ,type) (:constructor progn) (:conc-name nil))
         ,lambda-list
         (values nil :type ,parser)))))

(defbinstruct (rw (:type t) (:constructor progn) (:conc-name nil)) (reader writer)
  (%readp nil :type (map (null) (constantly t) (constantly nil)))
  (values nil :type (ecase %readp
                      ((t) (inline reader))
                      ((nil) (inline writer)))))
