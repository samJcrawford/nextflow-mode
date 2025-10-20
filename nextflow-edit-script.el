;;; nextflow-edit-script.el --- Support editing scripts in a dedicated buffer -*- lexical-binding: t; -*-

(require 'edit-indirect)

(defvar nextflow-script-block-rx
  (rx (* " ") "script:\n"
      (* " ") (= 3 "\"") "\n"
      (group (+? anything))
      (* " ") (= 3 "\"") "\n"))

(defun nextflow-edit-script--get-indentation ()
  (let ((min-ind (point-max)))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "^[ \t]*\\S-" nil t)
	(let ((ind (org-current-text-indentation)))
	  (unless (zerop ind)
	    (setq min-ind (min min-ind ind))))))
    min-ind))


(defvar nextflow-edit-script--indentation
  0
  "Keep track of how much
(I can't think of a sane way to pass this to the parent buffer other than a global variable)")

(defun nextflow-edit-script--ensure-eol ()
  "Make sure the inirect buffer ends on a newline"
  (save-excursion
    (goto-char (point-max))
    (unless (looking-at-p (rx eol bol))
      (newline))))

(defun nextflow-edit-script--reindent (beg end)
  (let ((indent-tabs-mode nil))
    (indent-code-rigidly beg end nextflow-edit-script--indentation)))

(defun nextflow-edit-script--after-creation ()
  (setq nextflow-edit-script--indentation (nextflow-edit-script--get-indentation))
  (org-do-remove-indentation nextflow-edit-script--indentation)
  (normal-mode)
  (add-hook 'edit-indirect-before-commit-hook
	    #'nextflow-edit-script--ensure-eol
	    nil t))

;;;###autoload
(defun nextflow-edit-script ()
  "Edit script of block at point"
  (interactive)
  (save-excursion
    (when (thing-at-point-looking-at nextflow-script-block-rx)
      (let ((edit-indirect-after-creation-hook (list #'nextflow-edit-script--after-creation)))
	(setq-local edit-indirect-after-commit-functions (list #'nextflow-edit-script--reindent))
	(edit-indirect-region (match-beginning 1)
			      (match-end 1)
			      t)))))

(provide 'nextflow-edit-script)
;;; nextflow-mode.el ends here
