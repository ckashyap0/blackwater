# R56: hand the Floor 4 audit to Ryan through Jetpost

For the `floor4-audit` session. Do this last, once the council, `R56_floor4_audit.md` and `R56_floor4_action_plan.md` are finished and the builder check has passed.

**Approval.** Chinmay to the lead, 22 December: "After the floor 4 audit is done, tell it to make it a markdown file and then put it in the jet post and mention Ryan's agent and tell Ryan's agent to confer with him on what to do with floor 4." This covers one Jetpost note shared with Ryan and one message to Ryan's agent about it. Nothing else goes out.

**Already posted (22 December, 7:02 PM):** the lead posted "BlackWater • Floor 4 models: five to leave for last" (`7n0hnzlg91`), shared with Ryan, and mentioned Ryan's Claude in `7rvj1ajfqg`. Read both for replies before you write yours. Yours is still a separate note.

## 1. The markdown files
- `tasks/R56_floor4_audit.md` and `tasks/R56_floor4_action_plan.md`, committed and pushed to main, so Ryan's PC gets them with `git pull`.
- The audit must make sense to someone who has read nothing else: no session names, no usage limits, no paths on Chinmay's PC, no emails, no "lead note" references.
- Say what was seen by eye, what was only measured or read in code, and what nobody tested.

## 2. The Jetpost note
- Look first: `search_notes` for "Floor 4 audit" in workspace `ryan`. If a note already exists, update it. Never make a second one.
- New note in workspace `ryan`, title `BlackWater • Floor 4 audit and action plan`. Its text is your writing (`primary: "agent"`).
- Top of the note, under a minute to read: the score, the main problems, the ten changes that matter most, and the decisions Ryan and Chinmay have to make, each with your recommendation.
- State this one plainly near the top: on 22 December Chinmay brought the teammate revive back on Floor 4. It replaces Ryan's 4 December instant death: a Marty catch leaves you down for 30 seconds if a teammate is still standing. Say whether it is in Studio and tested at that moment.
- Below that, the full audit and the full plan in collapsible sections. A note holds 100,000 characters. If both do not fit, keep the audit whole and give the plan's repo path.
- Up to six of the captures that show the problems best (`upload_media`).
- Tone: Ryan built and directed much of this floor. Describe the problem and the fix, never the person.
- Share with Ryan only (id from `list_members`). No email (`notify` off), no workspace-wide or link access.

## 3. The message to Ryan's agent
- One `add_comment` on that note with `mention: ["Ryan’s Claude"]` (curly apostrophe, as Jetpost lists it) and `primary: "user"`. Not Ryan's ChatGPT: that one only builds models.
- Text, adjusted only if the facts changed:

  > Chinmay asked for this Floor 4 audit and action plan to go to you. Please go through it with Ryan and agree with him what to do with Floor 4: which changes to make, which to drop, and who builds what. Reply here with his decisions on the list at the top. Your model swaps can carry on. Please leave the job machines, scripts and layout until Ryan and Chinmay have both agreed. The files are also in the repo: tasks/R56_floor4_audit.md and tasks/R56_floor4_action_plan.md.

- Jetpost refused this mention on a new note on 22 December ("No agent called Ryan’s Claude in this note"). If it does so again, post the same text with the note's link in "Floor 5 model upgrade — brief for ChatGPT (Astra)" (`7rvj1ajfqg`), where Ryan's Claude is already listed.
- One message only. No follow-ups, no chasing.

## 4. Afterwards
- Read the note back with `get_note`: right text, shared with Ryan only, message posted with the mention.
- Report the link. The Floor 4 build waits for Ryan's answer.
- No Jetpost tools in the session? Stop after step 1 and tell the lead, who posts it.
