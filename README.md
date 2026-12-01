# takehome_pay

Side-hustle take-home math in plain Elixir: the true hourly rate of a gig
once unpaid hours and costs are counted, a churn rotation calendar for
bank and app promotions, and the pay a deactivation actually costs.

## The functions

- `TakehomePay.true_hourly/4` - gross pay minus costs, divided by every
  hour the gig takes, unpaid ones included. Returns the hourly rate. A
  thin rate means the costs ate the pay.
- `TakehomePay.calendar/1` - which account to run each month in a 12-month
  churn rotation, given each offer's cooldown in months.
- `TakehomePay.deactivation_cost/3` - the earnings a suspended account
  gives up over days, weeks, or months at a given hourly rate.

## Example

```elixir
# $600 pallet flip, $12 in supplies, 8 hours of work plus 2 listing hours
iex> TakehomePay.true_hourly(600, 12, 8.0, unpaid_hours: 2)
60.0

# run account A one month in six
iex> TakehomePay.calendar([%{name: "A", months: 6}, %{name: "B", months: 6}]) |> Enum.take(3)
[{1, "A"}, {2, "B"}, {3, "A"}]

# six weeks of deactivation at $28/hr, 40-hour weeks
iex> TakehomePay.deactivation_cost(28.0, 6, :weeks)
6720.0
```

## Installation

```elixir
def deps do
  [
    {:takehome_pay, "~> 1.0"}
  ]
end
```

Published and maintained by [Extra Hustles](https://extrahustles.com/).
Documentation at https://hexdocs.pm/takehome_pay.
