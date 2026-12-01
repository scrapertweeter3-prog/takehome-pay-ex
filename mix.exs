defmodule TakehomePay.MixProject do
  use Mix.Project

  @version "1.0.0"
  @source_url "https://github.com/scrapertweeter3-prog/takehome-pay-ex"

  def project do
    [
      app: :takehome_pay,
      version: @version,
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      package: package(),
      description: description()
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp deps do
    [{:ex_doc, ">= 0.0.0", only: :dev, runtime: false}]
  end

  defp description do
    "Side-hustle take-home math in plain Elixir: the true hourly rate of a " <>
      "gig after unpaid hours and costs, a month-by-month churn rotation " <>
      "calendar, and the pay a deactivation actually costs. Pure functions, " <>
      "zero deps."
  end

  defp package do
    [
      name: "takehome_pay",
      licenses: ["MIT"],
      links: %{
        "Website" => "https://extrahustles.com",
        "GitHub" => @source_url
      }
    ]
  end
end
