(defsystem binstruct+
  :description "Reusable binary types for binstruct."
  :depends-on (#:alexandria #:binstruct)
  :components ((:file "package")
               (:file "macro" :depends-on ("package"))
               (:file "babel" :depends-on ("package" "macro"))
               (:file "vlq" :depends-on ("package" "macro"))
               (:file "byte-sized" :depends-on ("package" "macro")))
  :in-order-to ((test-op (test-op #:binstruct+/test))))

(defsystem binstruct+/test
  :depends-on (#:binstruct+ #:binstruct/test #:babel)
  :pathname "test/"
  :components ((:file "package")
               (:file "macro" :depends-on ("package"))
               (:file "byte-sized" :depends-on ("package"))
               (:file "babel" :depends-on ("package"))
               (:file "vlq" :depends-on ("package")))
  :perform (test-op (op c) (symbol-call '#:parachute '#:test (find-symbol (symbol-name '#:suite) '#:binstruct+.test))))
