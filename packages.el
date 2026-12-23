;;; packages.el --- buck layer packages file for Spacemacs.  -*- lexical-binding: t; -*-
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

;; Spacemacs package declarations for Buck2/Starlark support.

;;; Code:

(defconst buck--package-recipe
  (if-let* ((local-repo (getenv "BUCK_MODE_LOCAL_REPO")))
      `(recipe :fetcher file
               :path ,(expand-file-name local-repo)
               :files ("*.el"))
    '(recipe :fetcher github
             :repo "Dietr1ch/buck-mode"
             :files ("*.el")))
  "Quelpa recipe for the buck2-mode package.
Set BUCK_MODE_LOCAL_REPO to a local buck-mode checkout for development.")

(defconst buck-packages
  `((buck2-mode :location ,buck--package-recipe)))

(defun buck/init-buck2-mode ()
  "Initialize the buck2-mode package."
  (use-package buck2-mode
    :defer t))
