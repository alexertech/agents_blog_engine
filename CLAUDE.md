# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A deliberately minimal Rails 8.1 blog: admin-authored Markdown posts + public, anonymous, flat plain-text comments. SQLite, Hotwire, Importmap, Tailwind v4. Built as a worked example — scope and trade-offs are recorded in `docs/adr/0001-minimal-blog-engine.md`, which is the **authoritative spec**. Read it before changing models, routes, or the security stance.

## Common commands

```bash
bin/setup                       # install gems + db:prepare + start dev server
bin/dev                         # Procfile.dev: rails server + tailwindcss:watch
bin/rails db:seed               # seed admin@example.com / password123 + 2 sample posts

bin/rails test                  # unit (models, controllers, helpers, mailers)
bin/rails test:system           # Capybara + Selenium
bin/rails test test/models/post_test.rb               # single file
bin/rails test test/models/post_test.rb:28            # single test by line

bin/rubocop                     # rails-omakase style
bin/brakeman                    # static security scan
bin/bundler-audit check         # gem CVE check
```

`bin/dev` requires the `css` line in `Procfile.dev` because Tailwind v4 must be rebuilt on file changes; running `bin/rails server` alone will leave stylesheets stale after edits to ERB.

## Architecture — the non-obvious bits

**Auth is opt-out, not opt-in.** `ApplicationController` includes the `Authentication` concern, which sets `before_action :require_authentication` globally. Every public-facing controller (`PostsController`, `CommentsController`) must call `allow_unauthenticated_access` (typically `allow_unauthenticated_access only: :all`). Forgetting this is the most common foot-gun — the controller will silently redirect to `/session/new`. Admin controllers inherit the default and need nothing.

**Route param duality.** `Post#to_param` returns `slug`, so public path helpers work positionally (`post_path(@post)`). The admin namespace uses default `:id`, so admin helpers must pass `id:` explicitly: `admin_post_path(id: post.id)`. Mixing these silently produces 404s. See `app/views/admin/posts/index.html.erb` for the pattern.

**Slug generation lives in `Post#generate_slug`** (a `before_validation :on: :create` callback) and handles collisions by suffixing `-2`, `-3`, … There is no `friendly_id` gem; do not add one.

**Markdown safety pipeline is double-layered.** `MarkdownHelper#render_markdown` calls `Commonmarker.to_html(unsafe: false)` *and* pipes through Rails' `sanitize` (`SafeListSanitizer`). Both layers are load-bearing — tests in `test/helpers/markdown_helper_test.rb` cover `<script>` and `javascript:` href neutralization. Do not call `.html_safe` on `sanitize`'s output; `sanitize` already returns an `ActiveSupport::SafeBuffer`.

**Comment bodies are plain text.** Render with `h()` or `simple_format`. Never run them through `render_markdown` — that would re-introduce an XSS surface that is currently impossible by construction.

**Solid stack is partial.** `solid_cache` and `solid_queue` are active; `solid_cable` was deliberately removed (the example has no Action Cable usage). `config/cable.yml` uses the `async` adapter in all environments. If you add real-time features, re-add the gem and re-configure cable.yml.

**Trimmed gems are intentional.** `jbuilder`, `image_processing`, `kamal`, and `thruster` are absent. Re-adding them requires updating ADR-0001 — this is not bureaucracy; the ADR amendment log is how scope changes get tracked.

**Testing pattern for authenticated controllers** uses `sign_in_as(user)` from `test/test_helpers/session_test_helper.rb`. Fixtures (`test/fixtures/posts.yml`) include `published`, `draft`, and `future` posts so scope tests don't need conditional setup.

## When changing the design

The ADR has an **Amendment Log** at the bottom. Material changes (new models, gem additions/removals, route surface changes, security stance changes) should be recorded there with a date and rationale. Implementation-only refactors do not need an entry.
