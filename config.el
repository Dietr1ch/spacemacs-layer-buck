;;; config.el --- buck layer config file for Spacemacs.  -*- lexical-binding: t; -*-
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

;; Layer variables and optional LSP wiring for the buck layer.

;;; Code:

(declare-function buck//maybe-start-lsp "funcs" ())
(declare-function buck//register-lsp-client "funcs" ())
(declare-function configuration-layer/layer-used-p
                  "core-configuration-layer" (name))

(defvar buck-enable-local-keys t
  "When non-nil, install Buck2 leader keys in Buck2 Starlark buffers.")

(defvar buck-enable-global-keys t
  "When non-nil, install the global Buck2 leader prefix.")

(defvar buck-global-prefix "SPC B"
  "Global leader prefix for Buck2 commands.
The default binds commands under the Spacemacs leader; the prefix may also
be set to another key sequence, in which case it is installed as a global
prefix.")

(defvar buck-enable-lsp t
  "When non-nil, start `buck2 lsp' when the Spacemacs lsp layer is enabled.")

;; Auto-mode associations for BUCK/Starlark files are provided by the
;; buck2-mode package.  Keep the minor mode enabled after the major mode.
(add-hook 'buck2-starlark-mode-hook #'buck2-mode)

(when (and buck-enable-lsp
           (fboundp 'configuration-layer/layer-used-p)
           (configuration-layer/layer-used-p 'lsp))
  (add-hook 'buck2-starlark-mode-hook #'buck//maybe-start-lsp 90)
  (with-eval-after-load 'lsp-mode
    (buck//register-lsp-client)))
