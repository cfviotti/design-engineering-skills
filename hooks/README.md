# Daily review reminder

At 24 eligible suggestions across design, engineering and writing, the first eligible session that day emits a single notification. The answer and any message drafted by the assistant stay separate. Both clients use the same local date and an exclusive file in `.learn-state`. This records emission, not whether you read it.

Claude Code calls this from the optional SessionStart script enabled by `./install.sh --learning`. For Codex run `python3 tools/codex_reminder.py add` from the installed checkout. Review the exact command in the Codex app’s hook settings. Use `python3 tools/codex_reminder.py remove` before moving or uninstalling the checkout. The command never grants itself trust.

The counter uses the installed ready-count helper when available. Older installations count waiting files instead. Writing suggestions come from the ignored inbox in the sibling communication-skills checkout. The reminder displays counts only. It never modifies suggestions or accepts a rule.

Run `python3 -m unittest tools.test_review` to check eligibility, concurrent sessions, registration and rollover without consuming a live notification.
