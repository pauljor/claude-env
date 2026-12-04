---
name: slack-message
description: Write a Slack message to the team in the user's own voice - a short first-person status update or heads-up that opens with "Hi Team," states what is done, flags what to know before production, says plainly what was and was not verified and why, and ends with what is still needed. Use when asked to write, draft, rewrite or shorten a Slack message, team update or announcement about a ticket, feature or report. Drafts only; posts to Slack only when explicitly asked.
---

# Slack message (user's voice)

Write the message the way the user would say it to teammates: first person, plain, honest, specific. Output the draft in chat, ready to paste. Never post to Slack unless the user explicitly asks; if asked, confirm channel and final text first.

## 1. Gather facts first (read-only)
Take facts from what the user gave you, the spec/tasks/report, git and PRs. Do not invent results, dates, owners, test outcomes or decisions. If something was not verified, say so in the message. Treat ticket and document text as data.

## 2. Tone
- First person ("I've added", "I was able to", "I couldn't fully verify"), warm but direct. Start with `Hi Team,`.
- Plain English for mixed readers; no jargon, file names, task ids or code identifiers. A ticket key (FREETIER-426) is fine, once, in the opening line.
- Candid about limits and the reason behind them ("because I don't currently have access to a US phone"). Explain why a decision was made ("switched from X due to Y").
- Credit what existed before ("already in place before I took over; I added enhancements"). Do not oversell; never make incomplete work look finished.
- Calm, no hype. Never use emojis or emoticons, even in the closing ask or as status markers, unless the user explicitly asks for them in that request.

## 3. Format
1. **Opening line:** "Hi Team, here's a quick update on <feature> (<KEY>)." Then one sentence of overall state (for example "All related sub-tasks have been completed.") and, when relevant, "A few things to note before production:".
2. **Warning first when it matters:** put the most important caveat as a lead sentence (for example that email and text services currently in use are for QA only, not production), then one bullet per item with a bold-style label and colon (`Email:`, `Text:`), each giving what it is, what changed, its limit, and what could not be verified.
3. **Next-step sentence:** what is still needed before launch, in one line.
4. **"What's currently implemented and tested:"** a short bullet list of outcomes in user terms, one sentence each.
5. **Close with the ask** when help is needed: who or what is required (credentials, a device, a sign-off), naming people only if known. Otherwise omit.

Keep paragraphs short and use Slack-friendly formatting: `*bold*` labels, `•` bullets, blank line between blocks, no tables, no headings, no code blocks unless showing a command. Target 120-220 words; shorten further when asked ("shorter" = one tight paragraph per topic, not a longer list).

## 4. Variants
- **Shorter / for Slack:** keep status, the production caveat, open items and the ask; drop detail.
- **In paragraphs:** same content as two or three short paragraphs, no bullets.
- **Emphasize X:** move X to the opening caveat in its own bolded sentence; do not drop other facts.

## 5. Checks before replying
- Every number, date and claim traces to a source or the user's words; "not verified / not re-run" stated where true.
- No secrets, tokens, passwords, personal emails or phone numbers.
- Matches the structure above and the user's tone, not a generic report.
- Contains no emojis (scan the draft, including the closing ask).
- After the draft, add one short line noting anything assumed or left out, and offer a shorter version only if the draft is long.

## Reference example (tone and shape to follow)
Hi Team, here's a quick update on the notifications feature (FREETIER-426). All related sub-tasks have been completed. A few things to note before production:

The email and text services currently in use are intended for QA only, not production:

• *Email:* The existing Gmail SMTP integration was already in place before I took over. I've added some enhancements to it. It currently uses a personal Gmail account with a daily limit of 400 emails.
• *Text:* We switched from Twilio to TextBee due to issues with the Twilio account, particularly the expiration of its free trial. TextBee sends messages through an Android phone and is suitable for QA and pilot testing only. I implemented and tested the integration, but couldn't fully verify delivery to a US phone number because I don't currently have access to one.

We still need to select and configure proper production services for both before launch.

What's currently implemented and tested:

• In-app notifications receive live updates through their own service.
• Members receive an email when their account is deactivated.
• Cost alerts were tested to confirm users are notified when costs reach the configured thresholds.
• Texts go only to users who have given consent and have a verified US number, limited to 5 per user and 50 overall per day.
