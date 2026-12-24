;;; funcs.el --- buck layer functions file for Spacemacs.  -*- lexical-binding: t; -*-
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

;; Thin command wrappers, the transient dispatch menu, and optional LSP
;; integration for the buck layer.

;;; Code:

(require 'transient)

(defvar buck-enable-lsp)
(defvar buck-executable)
(defvar lsp-language-id-configuration)

(declare-function buck-build "buck-commands" (&optional arg))
(declare-function buck-test "buck-commands" (&optional arg))
(declare-function buck-run "buck-commands" (&optional arg))
(declare-function buck-query "buck-commands" (&optional arg))
(declare-function buck-targets "buck-commands" (&optional arg))
(declare-function buck-clean "buck-commands" (&optional arg))
(declare-function buck-kill "buck-commands" (&optional arg))
(declare-function buck-last-command "buck-commands" (&optional arg))
(declare-function lsp-register-client "lsp-mode" (client))
(declare-function make-lsp-client "lsp-mode" (&rest args))
(declare-function lsp-stdio-connection "lsp-mode" (command &rest args))
(declare-function lsp-deferred "lsp-mode" (&optional no-wait))

(defvar buck--prompt-extra-flags)

(defconst buck--prompt-prefix '(4)
  "Raw prefix argument equivalent to one \\[universal-argument].
Prompt variants use this to force package-target prompting; extra-flag
prompting is controlled separately via `buck--prompt-extra-flags'.")

(defun buck/build-prompt (&optional prefix)
  "Prompt for package build targets; with PREFIX also prompt for extra flags."
  (interactive "P")
  (let ((buck--prompt-extra-flags prefix))
    (buck-build buck--prompt-prefix)))

(defun buck/test-prompt (&optional prefix)
  "Prompt for test targets; with PREFIX also prompt for extra flags."
  (interactive "P")
  (let ((buck--prompt-extra-flags prefix))
    (buck-test buck--prompt-prefix)))

(defun buck/run-prompt (&optional prefix)
  "Prompt for a binary target and program args; with PREFIX also prompt for flags."
  (interactive "P")
  (let ((buck--prompt-extra-flags prefix))
    (buck-run buck--prompt-prefix)))

(defun buck/query-with-flags (&optional prefix)
  "Prompt for a query expression; with PREFIX also prompt for extra flags."
  (interactive "P")
  (let ((buck--prompt-extra-flags prefix))
    (buck-query buck--prompt-prefix)))

(defun buck/targets-prompt ()
  "List Buck2 targets, prompting for a package or target pattern."
  (interactive)
  (buck-targets buck--prompt-prefix))

(transient-define-prefix buck-dispatch ()
  "Dispatch Buck2 commands."
  ["Build and test"
   ("b" "Build (DWIM/region; C-u prompts)" buck-build)
   ("B" "Build (prompt package targets; C-u flags)" buck/build-prompt)
   ("t" "Test (DWIM/region; C-u prompts)" buck-test)
   ("T" "Test (prompt test targets; C-u flags)" buck/test-prompt)]
  ["Run and query"
   ("r" "Run (DWIM/region; C-u prompts args)" buck-run)
   ("R" "Run (prompt binary targets/args; C-u flags)" buck/run-prompt)
   ("q" "Query (prompt expression)" buck-query)
   ("Q" "Query (prompt expression; C-u flags)" buck/query-with-flags)]
  ["Targets and maintenance"
   ("d" "List targets" buck-targets)
   ("D" "List targets (prompt pattern)" buck/targets-prompt)
   ("c" "Clean" buck-clean)
   ("k" "Kill daemon" buck-kill)
   ("l" "Last command" buck-last-command)])

(defun buck//buck-executable ()
  "Return the resolved Buck2 executable, or nil."
  (let ((executable (if (and (boundp 'buck-executable)
                             (stringp buck-executable))
                        buck-executable
                      "buck2")))
    (executable-find executable)))

(defun buck//register-lsp-client ()
  "Register the Buck2 LSP client with lsp-mode."
  (add-to-list 'lsp-language-id-configuration
               '(buck-starlark-mode . "starlark"))
  (lsp-register-client
   (make-lsp-client
    :new-connection
    (lsp-stdio-connection
     (lambda ()
       (let ((executable (buck//buck-executable)))
         (unless executable
           (error "Cannot find Buck2 executable %S"
                  (if (and (boundp 'buck-executable)
                           (stringp buck-executable))
                      buck-executable
                    "buck2")))
         (list executable "lsp"))))
    :activation-fn (lambda (_file-name mode)
                     (and (eq mode 'buck-starlark-mode)
                          (buck//buck-executable)
                          t))
    :server-id 'buck-lsp)))

(defun buck//maybe-start-lsp ()
  "Start LSP for the current Buck2 buffer when enabled."
  (when (and buck-enable-lsp
             (buck//buck-executable)
             (fboundp 'lsp-deferred))
    (lsp-deferred)))
