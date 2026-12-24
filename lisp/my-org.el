;;; my-org.el --- Day-by-day todos with Org -*- lexical-binding: t -*-

(defvar my/org-daily-file "~/org/agenda/daily.org"
  "File holding daily todos.")

(setq org-directory "~/org"
      org-agenda-files (list my/org-daily-file)
      org-log-done 'time
      org-agenda-window-setup 'current-window)

(global-set-key (kbd "C-c a") #'org-agenda)
(global-set-key (kbd "C-c c") #'org-capture)

(setq org-capture-templates
      '(("t" "Today" entry (file+olp+datetree my/org-daily-file)
         "* TODO %?\nSCHEDULED: %t\n")
        ("s" "Someday" entry (file+headline my/org-daily-file "Someday")
         "* TODO %?\n")))

(setq org-agenda-custom-commands
      '(("d" "Today"
         ((agenda "" ((org-agenda-span 'day)))
          (alltodo "" ((org-agenda-overriding-header "Someday (no date)")
                       (org-agenda-skip-function
                        '(org-agenda-skip-entry-if 'scheduled 'deadline))))))))

(provide 'my-org)
;;; my-org.el ends here
