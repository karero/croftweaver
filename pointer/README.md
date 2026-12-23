# Croftweaver

[Croftweaver](https://github.com/karero/croftweaver) is a free, open-source kit of skills (MIT
licence) that builds a small-business website with your AI coding assistant: Claude Code, OpenAI
Codex or Google Antigravity. The site is an Astro project in your own GitHub account, published
on Cloudflare.

This plugin only points the way. It holds one skill, which explains Croftweaver and tells you
where its install steps are. It installs nothing and runs nothing, and it sends and stores
nothing ([what it sends](https://github.com/karero/croftweaver#what-the-directory-plugin-sends)).

To install Croftweaver, follow https://croftweaver.com/start or the README at
https://github.com/karero/croftweaver#the-easiest-way-to-start. The newest croftweaver.zip is at
https://github.com/karero/croftweaver/releases/latest.

## Example prompts

- "What is Croftweaver?"
- "What do I need before I install Croftweaver?"
- "Where are the install steps for Croftweaver?"

## Troubleshooting

- This plugin can't build a website. Install Croftweaver from the steps above, then restart your
  assistant in the folder where you keep your websites and say "new website".
- Every Croftweaver skill is listed twice: Croftweaver is installed by two routes, such as the
  plugin and a copy in `~/.claude/skills`. Keep one.
- Once Croftweaver works, remove this plugin under `/plugin`.

MIT licence: https://github.com/karero/croftweaver/blob/main/LICENSE
