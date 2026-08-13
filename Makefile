.PHONY: help claude codex commit

help:
	@echo "Available commands:"
	@echo "  make claude       - Start Claude Code in this directory (skip permissions)"
	@echo "  make codex        - Start Codex CLI in this directory (bypass approvals + sandbox)"
	@echo "  make commit       - Stage all changes and commit with AI-generated message"

# Start Claude Code with dangerously-skip-permissions flag
claude:
	@claude --dangerously-skip-permissions --chrome

# Start Codex CLI with dangerously-bypass-approvals-and-sandbox flag
codex:
	@codex --dangerously-bypass-approvals-and-sandbox

# Stage all changes and commit with AI-generated message using orc
commit:
	@g=$$(git rev-parse --git-dir) || exit 1; \
	if [ -d "$$g/rebase-merge" ] || [ -d "$$g/rebase-apply" ]; then echo "x rebase in progress - resolve, then: git rebase --continue   (abort: git rebase --abort)"; exit 1; fi; \
	if [ -f "$$g/MERGE_HEAD" ]; then echo "x merge in progress - resolve, then: git merge --continue   (abort: git merge --abort)"; exit 1; fi; \
	if [ -f "$$g/CHERRY_PICK_HEAD" ]; then echo "x cherry-pick in progress - resolve, then: git cherry-pick --continue   (abort: git cherry-pick --abort)"; exit 1; fi; \
	if [ -f "$$g/REVERT_HEAD" ]; then echo "x revert in progress - resolve, then: git revert --continue   (abort: git revert --abort)"; exit 1; fi; \
	if [ -n "$$(git ls-files --unmerged)" ]; then echo "x unresolved conflicts:"; git diff --name-only --diff-filter=U | sed 's/^/    /'; echo "  resolve them, then: git add <file>"; exit 1; fi; \
	branch=$$(git symbolic-ref --quiet --short HEAD) || { echo "x detached HEAD at $$(git rev-parse --short HEAD) - commits made here get orphaned"; echo "  keep this work: git switch -c <branch>   |   discard it: git switch main"; exit 1; }; \
	[ "$$branch" = "main" ] || { echo "x on branch '$$branch', not main - push it explicitly yourself"; exit 1; }; \
	git add . ; \
	if ! git diff --cached --quiet; then orc commit -y || exit 1; fi ; \
	git fetch -q origin main ; \
	git merge-base --is-ancestor origin/main HEAD || git rebase origin/main || { echo "x rebase conflicts - resolve them, then: git push origin main"; exit 1; } ; \
	git push origin main
