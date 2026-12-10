;; ============================================================================
;; Free AutoCAD Broken Font Fixer Lite (FFLITE)
;; Open-source sample from AutoCAD Pro LISP Toolkit (24 Commands)
;; Global (EN): https://1057036401665.gumroad.com/l/sblstd
;; Korea  (KR): https://kmong.com/gig/900171
;; ============================================================================

(defun c:FFLITE (/ tbl styName cnt)
  (setq cnt 0)
  (setq tbl (tblnext "STYLE" T))
  (while tbl
    (setq styName (cdr (assoc 2 tbl)))
    (if (and styName (/= styName "") (not (wcmatch styName "*|*")))
      (progn
        (command "_.-STYLE" styName "malgun.ttf" "" "" "" "" "")
        (setq cnt (1+ cnt))
      )
    )
    (setq tbl (tblnext "STYLE"))
  )
  (command "_.REGENALL")
  (princ (strcat "\n[FFLITE] Updated " (itoa cnt) " text style(s) to Malgun Gothic & regenerated."))
  (princ "\n[PRO TOOLKIT] Want 24 pro commands (MPDF Batch PDF, EXT/IXT Excel Sync, PPU Deep Purge, LDEL)?")
  (princ "\n  -> Global: https://1057036401665.gumroad.com/l/sblstd")
  (princ "\n  -> Korea : https://kmong.com/gig/900171")
  (princ)
)

(princ "\n[FFLITE] Loaded. Type FFLITE to fix broken/missing fonts in one click.\n")
(princ)
