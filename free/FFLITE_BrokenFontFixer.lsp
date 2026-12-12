;; ============================================================================
;; Free AutoCAD Broken Font Fixer Lite (FFLITE) v1.2 (Universal Pure AutoLISP)
;; Works in AutoCAD (all versions), AutoCAD LT 2024+, Core Console & ZWCAD/BricsCAD
;; Open-source sample from AutoCAD Pro LISP Toolkit (24 Commands)
;; Global (EN): https://1057036401665.gumroad.com/l/sblstd
;; Korea  (KR): https://kmong.com/gig/900171
;; ============================================================================

(defun c:FFLITE (/ tbl styName ent ed flags fFile fUpper isProtected targetFont cnt skipped)
  (setq cnt 0
        skipped 0
        ;; Pick Malgun Gothic TTF if available on Windows, else Arial TTF, else romans.shx
        targetFont (cond
                     ((findfile "malgun.ttf") "malgun.ttf")
                     ((findfile "C:/Windows/Fonts/malgun.ttf") "malgun.ttf")
                     ((findfile "arial.ttf") "arial.ttf")
                     ((findfile "C:/Windows/Fonts/arial.ttf") "arial.ttf")
                     (T "romans.shx")
                   )
  )
  (command "_.UNDO" "_BEGIN")
  (setq tbl (tblnext "STYLE" T))
  (while tbl
    (setq styName (cdr (assoc 2 tbl))
          flags   (cdr (assoc 70 tbl))
          fFile   (cdr (assoc 3 tbl))
          fUpper  (strcase (if fFile fFile ""))
          isProtected (or (not styName)
                          (= styName "")
                          (wcmatch styName "*|*")
                          (= (logand (if flags flags 0) 1) 1) ;; Shape file
                          (wcmatch fUpper "*LTYPESHP*")
                          (wcmatch fUpper "*AMGDT*")
                          (wcmatch fUpper "*GDT*")
                          (wcmatch fUpper "*SYMB*"))
    )
    (if isProtected
      (setq skipped (1+ skipped))
      (progn
        (setq ent (tblobjname "STYLE" styName))
        (if ent
          (progn
            (setq ed (entget ent))
            ;; Update DXF 3 (primary font) and clear DXF 4 (bigfont) to prevent SHX/TTF conflict
            (setq ed (subst (cons 3 targetFont) (assoc 3 ed) ed))
            (if (assoc 4 ed)
              (setq ed (subst (cons 4 "") (assoc 4 ed) ed))
            )
            (if (entmod ed)
              (setq cnt (1+ cnt))
            )
          )
        )
      )
    )
    (setq tbl (tblnext "STYLE"))
  )
  (command "_.REGENALL")
  (command "_.UNDO" "_END")
  (princ (strcat "\n[FFLITE] Fixed " (itoa cnt) " text style(s) -> " targetFont
                 " (protected " (itoa skipped) " symbol/shape style(s)) & regenerated."))
  (princ "\n[FFLITE] Tip: Press Ctrl+Z anytime to undo all changes in one step.")
  (princ "\n[PRO TOOLKIT] Want 24 pro commands (MPDF Batch PDF, EXT/IXT Excel Sync, PPU Deep Purge, LDEL)?")
  (princ "\n  -> Global: https://1057036401665.gumroad.com/l/sblstd")
  (princ "\n  -> Korea : https://kmong.com/gig/900171")
  (princ)
)

(princ "\n[FFLITE v1.2] Loaded. Type FFLITE to fix broken/missing fonts safely in one click.\n")
(princ)
