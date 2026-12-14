;; ============================================================================
;; FFLITE - AutoCAD Broken Font Pinpoint Fixer (Free Lite Edition)
;; Author : Chang-gi Kim (GCC Automation)
;; Open-source sample from AutoCAD Pro LISP Toolkit (24 Commands)
;; Global (EN): https://1057036401665.gumroad.com/l/sblstd
;; Korea  (KR): https://kmong.com/gig/900171
;; ============================================================================

(defun FFLITE:IsProtectedToken (tok / up)
  (setq up (strcase (if tok tok "")))
  (or (wcmatch up "*LTYPESHP*")
      (wcmatch up "*AMGDT*")
      (wcmatch up "*AIGDT*")
      (wcmatch up "*GDT*")
      (wcmatch up "*SYM*")
      (wcmatch up "*GENISO*")
      (wcmatch up "*ISOCP*")
      (wcmatch up "*WINGDING*")
      (wcmatch up "*WEBDING*"))
)

(defun c:FFLITE (/ tbl styName ent ed flags fFile bFile fUpper bUpper isProtected targetFont targetBig cnt skipped fixed)
  (setq cnt 0
        skipped 0
        ;; Pick fallback primary font (romans.shx preferred for SHX compatibility)
        targetFont (cond
                     ((findfile "romans.shx") "romans.shx")
                     ((findfile "malgun.ttf") "malgun.ttf")
                     ((findfile "arial.ttf") "arial.ttf")
                     (T "romans.shx")
                   )
        targetBig  (if (findfile "whgtxt.shx") "whgtxt.shx" "")
  )
  (command "_.UNDO" "_BEGIN")
  (setq tbl (tblnext "STYLE" T))
  (while tbl
    (setq styName (cdr (assoc 2 tbl))
          flags   (cdr (assoc 70 tbl))
          fFile   (cdr (assoc 3 tbl))
          bFile   (cdr (assoc 4 tbl))
          fUpper  (strcase (if fFile fFile ""))
          bUpper  (strcase (if bFile bFile ""))
          fixed   nil
          isProtected (or (not styName)
                          (= styName "")
                          (wcmatch styName "*|*")
                          (= (logand (if flags flags 0) 1) 1) ;; Shape file
                          (wcmatch fUpper "*.TTF")
                          (wcmatch fUpper "*.TTC")
                          (FFLITE:IsProtectedToken fUpper)
                          (FFLITE:IsProtectedToken styName))
    )
    (if isProtected
      (setq skipped (1+ skipped))
      (progn
        (setq ent (tblobjname "STYLE" styName))
        (if ent
          (progn
            (setq ed (entget ent))
            ;; Pinpoint fix: only replace primary SHX if missing on this PC
            (if (or (= fUpper "") (and (wcmatch fUpper "*.SHX") (null (findfile fFile))))
              (progn
                (setq ed (subst (cons 3 targetFont) (assoc 3 ed) ed))
                (setq fixed T)
              )
            )
            ;; Pinpoint fix: only replace BigFont if missing on this PC
            (if (and (/= bUpper "") (null (findfile bFile)))
              (progn
                (if (assoc 4 ed)
                  (setq ed (subst (cons 4 targetBig) (assoc 4 ed) ed))
                )
                (setq fixed T)
              )
            )
            (if (and fixed (entmod ed))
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
  (princ (strcat "\n[FFLITE] Pinpoint-fixed " (itoa cnt) " missing font style(s) -> " targetFont
                 " (kept healthy fonts & protected " (itoa skipped) " symbol/TTF/shape style(s))."))
  (princ "\n[FFLITE] Tip: Press Ctrl+Z anytime to undo all changes in one step.")
  (princ "\n[PRO TOOLKIT] Want 24 pro commands (MTEXT FontFix, MPDF Batch PDF, EXT/IXT Excel Sync, PPU Deep Purge)?")
  (princ "\n  -> Global: https://1057036401665.gumroad.com/l/sblstd")
  (princ "\n  -> Korea : https://kmong.com/gig/900171")
  (princ)
)

(princ "\n[FFLITE] Broken Font Pinpoint Fixer loaded. Type FFLITE to run.")
(princ)
