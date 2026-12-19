(defpackage binstruct+.test
  (:use #:cl #:parachute #:parsonic #:binstruct #:binstruct+)
  (:import-from #:binstruct.test #:is-rw-equalp))

(in-package #:binstruct+.test)

(define-test suite)
