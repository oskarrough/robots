# Delegate in herdr

A worker is a pane. `herdr-delegate` spawns, briefs, waits for the worker to settle and prints one JSON envelope.

    herdr-delegate count-files 'Count the files in this repo, excluding .jj and node_modules. No edits, no commits. Report the number and the command you ran.' \
      --kind pi --timeout 30000 --new-tab workers \
      -- --provider openai-codex --model gpt-6-luna --thinking high

The route goes in the tail: `--kind pi -- --provider <p> --model <m> --thinking <level>`, or `--kind claude -- --model opus --effort high` for Claude. The name is the worker's address: unique, `[a-z][a-z0-9_-]{0,31}`; `herdr agent list` shows who's taken and who's still running. The first worker gets `--new-tab workers`, later ones `--tab <id>` with the tab ID it returned.

    herdr-delegate prompt NAME 'TEXT' --timeout <ms>     # answer, steer, or "step 2"
    herdr-delegate wait NAME --timeout 35000             # when you need the result now
    herdr pane close <pane_id>                           # when done; never the pane it reports to, that's yours

The worker sends `[worker <name>] DONE: <report>` or `BLOCKED: <question>` to your pane, so the result arrives as a prompt.

- Always pass `--timeout`. Hitting it is fine: follow with `wait`, never re-prompt.
- Trust `classification` and `last_message` over the screen. `never_ran` means the prompt didn't land: read `terminal_text` and resend once, or replace a worker that's gone.
- A worker at a permission dialog: ask the user before answering it.

The envelope and its failure stages are in the robots README; raw pane commands in `herdr --skill`.
