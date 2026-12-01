defmodule TakehomePay do
  @moduledoc """
  Side-hustle math with plain functions: the true hourly rate of a gig once
  unpaid hours and costs are counted, a churn rotation calendar, and what a
  deactivation costs in lost pay.

  These are the methods behind the side-hustle and gig-app breakdowns on
  [Extra Hustles](https://extrahustles.com/).
  """

  @doc """
  True hourly rate: gross pay for the gig minus the direct costs, divided by
  every hour the gig actually takes, including the unpaid ones.

  Returns the rate rounded to the nearest cent. A rate near zero means the
  costs ate the pay.

      iex> TakehomePay.true_hourly(600, 12, 8.0)
      73.5
      iex> TakehomePay.true_hourly(600, 12, 8.0, unpaid_hours: 2)
      58.8
      iex> TakehomePay.true_hourly(40, 25, 9.5)
      1.58

  """
  def true_hourly(gross_pay, costs, hours, opts \\ []) do
    unpaid = Keyword.get(opts, :unpaid_hours, 0.0)
    total_hours = hours + unpaid

    if total_hours <= 0 do
      0.0
    else
      Float.round((gross_pay - costs) / total_hours, 2)
    end
  end

  @doc """
  Churn rotation calendar: which bank or app account to run in each month of
  a 12-month rotation, so a promotion that pays once per account keeps
  paying. `offers` is a list of `%{name: ..., months: n}` entries; each
  account rests `months - 1` months after its payout month before it runs
  again.

  Returns a list of 12 two-element tuples, `{month, account}`, month 1 first.
  The rotation wraps: after the last window ends it starts over, so a
  12-month calendar works for any offer lengths.

      iex> calendar = TakehomePay.calendar([%{name: "A", months: 6}, %{name: "B", months: 6}])
      iex> Enum.take(calendar, 3)
      [{1, "A"}, {2, "A"}, {3, "A"}]
      iex> length(TakehomePay.calendar([%{name: "A", months: 12}]))
      12

  """
  def calendar(offers) when is_list(offers) and offers != [] do
    slots =
      offers
      |> Enum.map(fn offer ->
        months = max(offer.months, 1)
        List.duplicate(offer.name, months)
      end)
      |> List.flatten()

    for month <- 1..12 do
      {month, Enum.at(slots, rem(month - 1, length(slots)))}
    end
  end

  @doc """
  What a deactivation costs: the hourly rate times the unpaid hours of
  downtime while the account is suspended. The 72-hour response plan on the
  site exists because multi-app stacks keep earning during those weeks.

      iex> TakehomePay.deactivation_cost(28.0, 14, :days)
      3136.0
      iex> TakehomePay.deactivation_cost(28.0, 6, :weeks)
      6720.0
      iex> TakehomePay.deactivation_cost(28.0, 1, :months)
      4872.0

  """
  @hourly_to_daily 8.0
  @hourly_to_weekly 40.0
  @hourly_to_monthly 174.0
  def deactivation_cost(hourly_rate, duration, unit)

  def deactivation_cost(hourly_rate, duration, :days) when duration >= 0 do
    hourly_rate * @hourly_to_daily * duration
  end

  def deactivation_cost(hourly_rate, duration, :weeks) when duration >= 0 do
    hourly_rate * @hourly_to_weekly * duration
  end

  def deactivation_cost(hourly_rate, duration, :months) when duration >= 0 do
    hourly_rate * @hourly_to_monthly * duration
  end

  def deactivation_cost(_rate, _duration, unit) do
    raise ArgumentError, "invalid unit: #{inspect(unit)}"
  end
end
