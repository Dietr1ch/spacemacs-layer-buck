;;; keybindings.el --- buck layer key bindings file for Spacemacs.  -*- lexical-binding: t; -*-
;;
;; Copyright (C) 2026  Dietrich Daroch
;;
;; Author: Dietrich Daroch <Dietrich@Daroch.me>
;; URL: https://github.com/Dietr1ch/spacemacs-layer-buck
;; Keywords: tools, build, starlark
;;
;; This file is not part of GNU Emacs.
;;
;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.
;;
;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <http://www.gnu.org/licenses/>.

;;; Commentary:

;; Local and global leader bindings for the buck layer.

;;; Code:

(require 'seq)
(require 'which-key)

(defvar buck-enable-global-keys)
(defvar buck-enable-local-keys)
(defvar buck-global-prefix)
(defvar dotspacemacs-emacs-leader-key)
(defvar dotspacemacs-leader-key)
(defvar spacemacs-default-map)

(declare-function buck/build-prompt "funcs" ())
(declare-function buck/query-with-flags "funcs" ())
(declare-function buck/run-prompt "funcs" ())
(declare-function buck/targets-prompt "funcs" ())
(declare-function buck/test-prompt "funcs" ())
(declare-function buck-dispatch "funcs" ())
(declare-function evil-global-set-key "evil" (state key def))
(declare-function spacemacs/set-leader-keys-for-major-mode
                  "core-keybindings" (mode key def &rest bindings))

(defconst buck--key-bindings
  '(("b" . buck-build)
    ("B" . buck/build-prompt)
    ("t" . buck-test)
    ("T" . buck/test-prompt)
    ("r" . buck-run)
    ("R" . buck/run-prompt)
    ("q" . buck-query)
    ("d" . buck-targets)
    ("c" . buck-clean)
    ("k" . buck-kill)
    ("l" . buck-last-command)
    ("?" . buck-dispatch))
  "Bindings for Buck2 commands under the local and global prefixes.")

(defconst buck--key-labels
  '(("b" . "buck-build (DWIM/region; C-u prompts)")
    ("B" . "buck-build (prompt package targets; C-u flags)")
    ("t" . "buck-test (DWIM/region; C-u prompts)")
    ("T" . "buck-test (prompt test targets; C-u flags)")
    ("r" . "buck-run (DWIM/region; C-u prompts args)")
    ("R" . "buck-run (prompt binary targets/args; C-u flags)")
    ("q" . "buck-query (prompt expression; C-u flags)")
    ("d" . "buck-targets (list targets)")
    ("c" . "buck-clean")
    ("k" . "buck-kill")
    ("l" . "buck-last-command")
    ("?" . "buck-dispatch (menu)"))
  "Which-key labels for Buck2 commands.")

(defvar buck--command-map
  (let ((map (make-sparse-keymap)))
    (dolist (binding buck--key-bindings)
      (define-key map (kbd (car binding)) (cdr binding)))
    map)
  "Keymap for Buck2 commands under the global prefix.")

(defun buck//key-label-args ()
  "Return `buck--key-labels' flattened for which-key."
  (mapcan (lambda (label) (list (car label) (cdr label)))
          buck--key-labels))

(defun buck//install-local-keys ()
  "Install Buck2 leader keys for `buck-starlark-mode'."
  (dolist (binding buck--key-bindings)
    (spacemacs/set-leader-keys-for-major-mode
     'buck-starlark-mode (car binding) (cdr binding)))
  (apply #'which-key-add-major-mode-key-based-replacements
         'buck-starlark-mode
         (buck//key-label-args)))

(defun buck//key-prefix-p (prefix keys)
  "Return non-nil if key vector PREFIX is a prefix of key vector KEYS."
  (and prefix keys
       (<= (length prefix) (length keys))
       (equal (seq-take keys (length prefix)) prefix)))

(defun buck//install-global-keys ()
  "Install Buck2 commands under `buck-global-prefix'."
  (when (and (stringp buck-global-prefix)
             (not (equal buck-global-prefix "")))
    (let* ((prefix (ignore-errors (kbd buck-global-prefix)))
           (leader (and (boundp 'dotspacemacs-leader-key)
                        (stringp dotspacemacs-leader-key)
                        (ignore-errors (kbd dotspacemacs-leader-key))))
           (emacs-leader
            (and (boundp 'dotspacemacs-emacs-leader-key)
                 (stringp dotspacemacs-emacs-leader-key)
                 (ignore-errors (kbd dotspacemacs-emacs-leader-key)))))
      (when (and prefix (> (length prefix) 0))
        (cond
         ((and leader
               (> (length prefix) (length leader))
               (buck//key-prefix-p leader prefix))
          (let ((suffix (seq-drop prefix (length leader))))
            (define-key spacemacs-default-map suffix buck--command-map)
            (which-key-add-keymap-based-replacements
              spacemacs-default-map (key-description suffix) "buck")))
         ((and emacs-leader
               (> (length prefix) (length emacs-leader))
               (buck//key-prefix-p emacs-leader prefix))
          (let ((suffix (seq-drop prefix (length emacs-leader))))
            (define-key spacemacs-default-map suffix buck--command-map)
            (which-key-add-keymap-based-replacements
              spacemacs-default-map (key-description suffix) "buck")))
         ((or (and leader (equal prefix leader))
              (and emacs-leader (equal prefix emacs-leader)))
          (display-warning
           'buck
           "`buck-global-prefix' must include at least one key after the leader."
           :warning))
         (t
          (global-set-key prefix buck--command-map)
          (with-eval-after-load 'evil
            (dolist (state '(normal motion visual evilified))
              (evil-global-set-key state prefix buck--command-map)))
          (which-key-add-key-based-replacements
            (key-description prefix) "buck")))))))

(when buck-enable-local-keys
  (with-eval-after-load 'buck-starlark-mode
    (buck//install-local-keys)))

(when buck-enable-global-keys
  (apply #'which-key-add-keymap-based-replacements
         buck--command-map
         (buck//key-label-args))
  (buck//install-global-keys))
