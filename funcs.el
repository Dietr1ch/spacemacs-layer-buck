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
(defvar buck2-executable)
(defvar lsp-language-id-configuration)

(declare-function buck2-build "buck2-commands" (&optional arg))
(declare-function buck2-test "buck2-commands" (&optional arg))
(declare-function buck2-run "buck2-commands" (&optional arg))
(declare-function buck2-query "buck2-commands" (&optional arg))
(declare-function buck2-targets "buck2-commands" (&optional arg))
(declare-function buck2-clean "buck2-commands" (&optional arg))
(declare-function buck2-kill "buck2-commands" (&optional arg))
(declare-function buck2-last-command "buck2-commands" (&optional arg))
(declare-function lsp-register-client "lsp-mode" (client))
(declare-function make-lsp-client "lsp-mode" (&rest args))
(declare-function lsp-stdio-connection "lsp-mode" (command &rest args))
(declare-function lsp-deferred "lsp-mode" (&optional no-wait))

(defconst buck--prompt-prefix '(4)
  "Raw prefix argument equivalent to one \\[universal-argument].
The core commands treat any non-nil prefix argument as a request to prompt
for targets and flags instead of using DWIM/region behavior.")

(defun buck/build-prompt ()
  "Build Buck2 targets, always prompting for targets and extra flags."
  (interactive)
  (buck2-build buck--prompt-prefix))

(defun buck/test-prompt ()
  "Test Buck2 targets, always prompting for targets and extra flags."
  (interactive)
  (buck2-test buck--prompt-prefix))

(defun buck/run-prompt ()
  "Run a Buck2 target, always prompting for target, flags, and program args."
  (interactive)
  (buck2-run buck--prompt-prefix))

(defun buck/query-with-flags ()
  "Run a Buck2 query, prompting for the expression and extra flags."
  (interactive)
  (buck2-query buck--prompt-prefix))

(defun buck/targets-prompt ()
  "List Buck2 targets, prompting for a package or target pattern."
  (interactive)
  (buck2-targets buck--prompt-prefix))

(transient-define-prefix buck2-dispatch ()
  "Dispatch Buck2 commands."
  ["Build and test"
   ("b" "Build (DWIM/region; C-u prompts)" buck2-build)
   ("B" "Build (prompt targets/flags)" buck/build-prompt)
   ("t" "Test (DWIM/region; C-u prompts)" buck2-test)
   ("T" "Test (prompt targets/flags)" buck/test-prompt)]
  ["Run and query"
   ("r" "Run (DWIM; prompts program args)" buck2-run)
   ("R" "Run (prompt target/flags/args)" buck/run-prompt)
   ("q" "Query (prompt expression)" buck2-query)
   ("Q" "Query (prompt expression/flags)" buck/query-with-flags)]
  ["Targets and maintenance"
   ("d" "List targets" buck2-targets)
   ("D" "List targets (prompt pattern)" buck/targets-prompt)
   ("c" "Clean" buck2-clean)
   ("k" "Kill daemon" buck2-kill)
   ("l" "Last command" buck2-last-command)])

(defun buck//buck2-executable ()
  "Return the resolved Buck2 executable, or nil."
  (let ((executable (if (and (boundp 'buck2-executable)
                             (stringp buck2-executable))
                        buck2-executable
                      "buck2")))
    (executable-find executable)))

(defun buck//register-lsp-client ()
  "Register the Buck2 LSP client with lsp-mode."
  (add-to-list 'lsp-language-id-configuration
               '(buck2-starlark-mode . "starlark"))
  (lsp-register-client
   (make-lsp-client
    :new-connection
    (lsp-stdio-connection
     (lambda ()
       (let ((executable (buck//buck2-executable)))
         (unless executable
           (error "Cannot find Buck2 executable %S"
                  (if (and (boundp 'buck2-executable)
                           (stringp buck2-executable))
                      buck2-executable
                    "buck2")))
         (list executable "lsp"))))
    :activation-fn (lambda (_file-name mode)
                     (and (eq mode 'buck2-starlark-mode)
                          (buck//buck2-executable)
                          t))
    :server-id 'buck2-lsp)))

(defun buck//maybe-start-lsp ()
  "Start LSP for the current Buck2 buffer when enabled."
  (when (and buck-enable-lsp
             (buck//buck2-executable)
             (fboundp 'lsp-deferred))
    (lsp-deferred)))
