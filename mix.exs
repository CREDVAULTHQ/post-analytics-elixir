defmodule PostAnalytics.MixProject do
  use Mix.Project

  def project do
    [
      app: :credvault_post_analytics,
      version: "0.1.0",
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: "CredVault Post Analytics SDK for Elixir",
      package: [
        name: "credvault_post_analytics",
        files: ["lib", "mix.exs", "README.md", "LICENSE"],
        licenses: ["LicenseRef-CredVault-Post-Analytics-SDK"],
        links: %{"Post" => "https://post.credvault.net/"}
      ]
    ]
  end

  def application, do: [extra_applications: [:logger, :inets, :ssl]]
  defp deps, do: [{:jason, "~> 1.4"}]
end
