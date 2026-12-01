# Post Analytics SDK for Elixir

CredVault Post Analytics is a hosted analytics service for developers and businesses. This Elixir client sends server-side events to your Post project.

## Install

Add the public Hex package to `deps/0` in `mix.exs`:

```elixir
{:credvault_post_analytics, "~> 0.1.0"}
```

Then run `mix deps.get`.

## Send an event

Set `POST_PROJECT_API_KEY` and `POST_ANALYTICS_HOST` in the server environment.

```elixir
{:ok, post} = PostAnalytics.new()
{:ok, _} = PostAnalytics.capture(post, "invoice_paid", customer.id, %{amount: invoice.amount})
```

Events go to `/i/v0/e/`; feature flags use `/flags/?v=2`. HTTP uses Erlang `:httpc` and JSON encoding uses Jason. See the included `LICENSE` for package terms.
