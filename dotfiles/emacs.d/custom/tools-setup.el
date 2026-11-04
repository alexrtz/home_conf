;;; tools-setup --- Conf for some tools  -*- lexical-binding: t; -*-

;;; Commentary:

;;; Code:

(defcustom my/inline-completion-backend 'copilot
  "Backend for inline (ghost text) code completion in `prog-mode' buffers."
  :type '(choice (const :tag "GitHub Copilot" copilot)
                 (const :tag "Claude (minuet)" claude)
                 (const :tag "None" nil))
  :group 'convenience
  :set (lambda (sym val)
         (set-default sym val)
         ;; Apply to already open buffers when changed through Customize
         (when (fboundp 'my/inline-completion-setup)
           (dolist (buf (buffer-list))
             (with-current-buffer buf
               (when (derived-mode-p 'prog-mode)
                 (my/inline-completion-setup)))))))

(defun my/inline-completion-setup ()
  "Turn on the inline completion backend chosen by `my/inline-completion-backend'."
  (when (bound-and-true-p copilot-mode) (copilot-mode -1))
  (when (bound-and-true-p minuet-auto-suggestion-mode)
    (minuet-auto-suggestion-mode -1))
  (pcase my/inline-completion-backend
    ('copilot (copilot-mode 1))
    ('claude  (minuet-auto-suggestion-mode 1))))

;; The value is read when each buffer opens, so it can be set in custom.el,
;; which is loaded after this file
(add-hook 'prog-mode-hook #'my/inline-completion-setup)

(use-package copilot
  :ensure t
  :defer t
  :commands copilot-mode
  :config
  (setq copilot-max-char-warning-disable t)
  (unless (file-exists-p
           (expand-file-name
            "lib/node_modules/@github/copilot-language-server/dist/language-server.js"
            copilot-install-dir))
    (copilot-install-server))
  (defun my/copilot-accept ()
    (interactive)
    (copilot-accept-completion))
  (setq copilot-indent-offset-warning-disable t)
  (global-set-key (kbd "C-S-<tab>")       #'my/copilot-accept)
  (global-set-key (kbd "C-<iso-lefttab>") #'my/copilot-accept)
  )

;; Claude inline completion (ghost text, like copilot) through minuet.
;; Needs the ANTHROPIC_API_KEY environment variable.
(use-package minuet
  :ensure t
  :defer t
  :commands (minuet-auto-suggestion-mode minuet-show-suggestion)
  :bind (("M-i" . minuet-show-suggestion)
         :map minuet-active-mode-map
         ;; Same accept keys as copilot; this map wins while a suggestion is shown
         ("C-S-<tab>"       . minuet-accept-suggestion)
         ("C-<iso-lefttab>" . minuet-accept-suggestion)
         ("M-a"             . minuet-accept-suggestion-line)
         ("M-p"             . minuet-previous-suggestion)
         ("M-n"             . minuet-next-suggestion)
         ("M-e"             . minuet-dismiss-suggestion))
  :config
  (setq minuet-provider 'claude)
  (plist-put minuet-claude-options :model "claude-haiku-5-5")
  (plist-put minuet-claude-options :max_tokens 256)
  (setq minuet-request-timeout 3)
  (setq minuet-n-completions 1))

; ANTHROPIC_API_KEY must be set in the environment for minuet to work.
(defun my/claude-inline-mode (&optional arg)
  "Toggle Claude inline completion in the current buffer.
Copilot is turned off while Claude is on, and the backend chosen in
`my/inline-completion-backend' comes back afterwards.  With a positive
ARG, turn it on; with zero or a negative ARG, turn it off."
  (interactive "P")
  (require 'minuet)
  (let ((enable (if arg
                    (> (prefix-numeric-value arg) 0)
                  (not (bound-and-true-p minuet-auto-suggestion-mode)))))
    (if enable
        (progn
          (when (bound-and-true-p copilot-mode) (copilot-mode -1))
          (minuet-auto-suggestion-mode 1)
          (message "Claude inline completion enabled"))
      (minuet-auto-suggestion-mode -1)
      (when (and (derived-mode-p 'prog-mode)
                 (eq my/inline-completion-backend 'copilot))
        (copilot-mode 1))
      (message "Claude inline completion disabled"))))

(global-set-key (kbd "C-c C-S-c") #'my/claude-inline-mode)

; Use Claude inline completion by default, but allow switching to Copilot in custom.el
'(my/inline-completion-backend 'claude)

(provide 'tools-setup)
;;; tools-setup.el ends here
