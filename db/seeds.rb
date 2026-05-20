# Idempotent seeds — safe to run multiple times.

# Admin user
User.find_or_create_by!(email_address: "admin@example.com") do |u|
  u.password = "password123"
  u.password_confirmation = "password123"
end

puts "Admin user ready: admin@example.com / password123"

# Sample posts
post1 = Post.find_or_initialize_by(title: "Getting Started with Rails 8") do |p|
  p.body = <<~MD
    # Getting Started with Rails 8

    Rails 8 ships with a refreshed omakase stack that makes building full-stack
    web applications feel effortless. Here is a quick overview of what is new.

    ## What is New

    - **Solid Cache** — database-backed fragment caching
    - **Solid Queue** — database-backed background jobs
    - **Authentication generator** — `bin/rails generate authentication`
    - **Propshaft** — a lean asset pipeline

    ## Hello, World

    ```ruby
    class WelcomeController < ApplicationController
      def index
        render plain: "Hello, world!"
      end
    end
    ```

    ## Try It Yourself

    Clone the repo and run:

    ```bash
    bin/setup
    bin/rails server
    ```

    Visit [localhost:3000](http://localhost:3000) and you are up and running.
  MD
  p.published_at = 1.day.ago
end
post1.save!

post2 = Post.find_or_initialize_by(title: "Writing in Markdown") do |p|
  p.body = <<~MD
    # Writing in Markdown

    Markdown is a lightweight markup language that converts plain text to HTML.
    This blog engine uses [Commonmarker](https://github.com/gjtorikian/commonmarker)
    to render GitHub Flavored Markdown safely.

    ## Formatting Cheat-Sheet

    | Element        | Syntax                |
    |----------------|-----------------------|
    | Heading        | `# Heading`           |
    | Bold           | `**bold**`            |
    | Italic         | `*italic*`            |
    | Link           | `[text](url)`         |
    | Code block     | ` ```lang … ``` `     |
    | Blockquote     | `> quote`             |

    ## Security

    XSS is neutralised at two layers:

    1. Commonmarker renders with `unsafe: false` — raw HTML in posts is stripped.
    2. `Rails::HTML5::SafeListSanitizer` provides defence-in-depth.

    > **Tip:** Never trust user input — sanitize, then sanitize again.
  MD
  p.published_at = 2.days.ago
end
post2.save!

puts "Sample posts ready."

# Sample comments
if post1.comments.empty?
  post1.comments.create!(author_name: "Alice", body: "Great introduction! Rails 8 really does feel lightweight compared to older versions.")
  post1.comments.create!(author_name: "Bob", body: "The Solid Queue integration is a game changer for me. No more Redis dependency!")
end

puts "Sample comments ready."
puts "Seeds complete."
