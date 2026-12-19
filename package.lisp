(defpackage binstruct+
  (:use #:cl #:alexandria #:parsonic #:binstruct)
  (:export
   #:defbinalias
   #:vector/byte-sized
   #:simple-vector/byte-sized
   #:string/byte-sized
   #:simple-string/byte-sized
   #:vlq))
