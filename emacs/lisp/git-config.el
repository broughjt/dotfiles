;;; -*- lexical-binding: t; -*-

(defun jackson/magit-soft-wrap ()
  "Wrap long lines in Magit buffers that show diff hunks.
`magit-section-mode' turns on `truncate-lines'; diffs of long lines are
then only reachable by scrolling horizontally."
  (setq-local truncate-lines nil))

(declare-function magit-toplevel "magit-git" (&optional directory))

(defun jackson/magit-running-commit ()
  "Return a live `git commit' process for the current worktree, or nil."
  (let ((toplevel (magit-toplevel)))
    (seq-find
     (lambda (process)
       (and (process-live-p process)
            (member "commit" (process-command process))
            (when-let* ((directory (process-get process 'default-dir)))
              (equal (let ((default-directory directory)) (magit-toplevel))
                     toplevel))))
     (process-list))))

(defun jackson/magit-refuse-concurrent-commit (_program &optional _input &rest args)
  "Refuse to start a commit while another is running in this worktree.
Both would share .git/COMMIT_EDITMSG, and only one can move HEAD. A slow
pre-commit hook leaves a wide window in which the first commit shows no
message buffer yet."
  (when (and (member "commit" (flatten-tree args))
             (jackson/magit-running-commit))
    (user-error "A commit is still running in this worktree (see `$')")))

(use-package magit
 :demand t
 :custom
 ;; Highlight the word-level differences between the removed and added
 ;; lines of a hunk.
 (magit-diff-refine-hunk 'all)
 :hook ((magit-status-mode . jackson/magit-soft-wrap)
        (magit-diff-mode . jackson/magit-soft-wrap)
        (magit-revision-mode . jackson/magit-soft-wrap))
 :config
 (advice-add 'magit-start-process :before
             #'jackson/magit-refuse-concurrent-commit))

(provide 'git-config)
