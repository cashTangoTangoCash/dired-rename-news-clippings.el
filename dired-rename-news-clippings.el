;;; dired-rename-news-clippings.el --- Rename SingleFile news clippings

;;; Commentary:
;; This utility renames news clippings saved with SingleFile extension
;; from format: "Title (M_D_YYYY H：MM：SS AM).html"
;; to format: "YYYYMMDD-title-in-kebab-case.html"

;;; Code:

(defun my/extract-date-from-clipping (filename)
  "Extract date from FILENAME and return as YYYYMMDD string.
Expects format like '(2_3_2026 11：46：16 AM)' at end of filename."
  (when (string-match "(\\([0-9]+\\)_\\([0-9]+\\)_\\([0-9]+\\)" filename)
    (let ((month (match-string 1 filename))
          (day (match-string 2 filename))
          (year (match-string 3 filename)))
      (format "%s%02d%02d"
              year
              (string-to-number month)
              (string-to-number day)))))

(defun my/extract-title-from-clipping (filename)
  "Extract title portion from FILENAME, removing the timestamp part."
  (if (string-match "^\\(.+?\\) ([0-9]+_[0-9]+_[0-9]+" filename)
      (match-string 1 filename)
    (file-name-sans-extension filename)))

(defun my/title-to-slug (title)
  "Convert TITLE to URL-friendly slug (lowercase, hyphens, alphanumeric).
Removes special characters and converts spaces to hyphens."
  (let ((slug title))
    ;; Convert to lowercase
    (setq slug (downcase slug))
    ;; Replace various unicode/special punctuation with regular ones or spaces
    (setq slug (replace-regexp-in-string "['']" "" slug))
    (setq slug (replace-regexp-in-string "[、：？｜—–]" " " slug))
    ;; Replace multiple spaces with single space
    (setq slug (replace-regexp-in-string " +" " " slug))
    ;; Replace spaces and underscores with hyphens
    (setq slug (replace-regexp-in-string "[ _]+" "-" slug))
    ;; Remove all non-alphanumeric characters except hyphens
    (setq slug (replace-regexp-in-string "[^a-z0-9-]" "" slug))
    ;; Remove multiple consecutive hyphens
    (setq slug (replace-regexp-in-string "-+" "-" slug))
    ;; Remove leading/trailing hyphens
    (setq slug (replace-regexp-in-string "^-+\\|-+$" "" slug))
    ;; Limit length to something reasonable (80 chars)
    (if (> (length slug) 80)
        (substring slug 0 80)
      slug)))

(defun my/generate-new-clipping-name (old-filename)
  "Generate new filename for OLD-FILENAME in format YYYYMMDD-slug.html"
  (let* ((date-str (my/extract-date-from-clipping old-filename))
         (title (my/extract-title-from-clipping old-filename))
         (slug (my/title-to-slug title))
         (extension (file-name-extension old-filename)))
    (if date-str
        (format "%s-%s.%s" date-str slug extension)
      ;; Fallback if date extraction fails
      (format "%s.%s" slug extension))))

;;;###autoload
(defun my/dired-rename-news-clippings ()
  "Rename marked files in dired from SingleFile format to YYYYMMDD-slug.html format.
If no files are marked, operates on file at point."
  (interactive)
  (let* ((files (dired-get-marked-files))
         (count 0)
         (errors '()))
    (if (null files)
        (message "No files marked!")
      (dolist (file files)
        (let* ((old-name (file-name-nondirectory file))
               (directory (file-name-directory file))
               (new-name (my/generate-new-clipping-name old-name))
               (new-path (expand-file-name new-name directory)))
          (condition-case err
              (progn
                ;; Check if target already exists
                (when (file-exists-p new-path)
                  (error "Target file already exists: %s" new-name))
                ;; Perform the rename
                (rename-file file new-path)
                (setq count (1+ count))
                (message "Renamed: %s -> %s" old-name new-name))
            (error
             (push (format "%s: %s" old-name (error-message-string err)) errors)))))
      ;; Report results
      (if errors
          (message "Renamed %d file(s). Errors: %s"
                   count (string-join (reverse errors) "; "))
        (message "Successfully renamed %d file(s)" count))
      ;; Refresh dired buffer
      (revert-buffer))))

;;;###autoload
(defun my/dired-preview-rename-news-clippings ()
  "Preview how marked files would be renamed without actually renaming them."
  (interactive)
  (let ((files (dired-get-marked-files))
        (preview-buffer "*News Clipping Rename Preview*"))
    (if (null files)
        (message "No files marked!")
      (with-output-to-temp-buffer preview-buffer
        (princ "Rename Preview:\n")
        (princ "===============\n\n")
        (dolist (file files)
          (let* ((old-name (file-name-nondirectory file))
                 (new-name (my/generate-new-clipping-name old-name)))
            (princ (format "%-80s\n  -> %s\n\n" old-name new-name))))))))

(provide 'dired-rename-news-clippings)
;;; dired-rename-news-clippings.el ends here
