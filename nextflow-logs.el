;;; nextflow-logs.el --- Interact with nextflow logs  -*- lexical-binding: t; -*-

;; Copyright (C) 2025  Samuel Crawford

;; Author: Samuel Crawford <sam@crawf.uk>
;; Keywords: c

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;;

;;; Code:


;; TODO: Finish when I'm not drowning in work
;; ;; Nextflow logs
;; ;;
(defcustom nextflow-logs-format
  [("Timestamp" 10 nil)
   ("Duration" 9 nil)
   ("Run Name" 15 nil)
   ("Status" 3 nil)
   ("Revision ID" 10 nil)
   ("Session ID" 10 nil)
   ("Command" 10 nil)]
  "Vector defining columns and widths for nextflow log list.
Following `tabulated-list-format' conventions.")

;; Just for reference here currently...
(defconst nextflow--logs-available-fields
  '(attempt complete container cpu_model cpus disk duration env error_action
	    exit hash hostname inv_ctxt log memory module name native_id pcpu
	    peak_rss peak_vmem pmem process queue rchar read_bytes realtime rss
	    scratch script start status stderr stdout submit syscr syscw tag
	    task_id time vmem vol_ctxt wchar workdir write_bytes))

(let ((default-directory "~/projects/myllia/"))
  (make-process
   :name "nextflow logs"
   :buffer "*nextflow-logs*"
   :command '("nextflow"
	      "log"
	      "-f" "process,exit")
   :connection-type 'pty))

(defun nextflow--get-log-info ()
  (with-temp-buffer
  ;; (with-current-buffer "*nextflow-logs*"
    (let ((process (make-process
		    :name "nextflow logs"
		    :buffer (current-buffer)
		    :command '("nextflow"
			       "log")
		    :connection-type 'pty)))
      (while (accept-process-output process)))
    (goto-char (point-min))
    (search-forward "\t")
    (forward-line 1)
    (seq-filter (lambda (row) (> (length row) 0))
		(mapcar (lambda (line)
			  (let ((fields (mapcar #'string-clean-whitespace (split-string line "\t"))))
			    (list (nth 2 fields) (vconcat fields))))
			(string-lines (buffer-substring (point) (point-max)))))))

(defun nextflow-list-logs ()
  (interactive)
  (with-current-buffer (get-buffer-create "*nextflow-logs*")
    (nextflow-logs-mode)
    (setq-local tabulated-list-entries
		(nextflow--get-log-info))))

(define-derived-mode nextflow-logs-mode tabulated-list-mode
  "Nextflow"
  "Mode for viewing logs from nextflow"
  (setq-local tabulated-list-format)
  (setq-local tabulated-list-revert-hook '(nextflow-list-logs))
  (tabulated-list-init-header))


(provide 'nextflow-logs)
;;; nextflow-logs.el ends here
