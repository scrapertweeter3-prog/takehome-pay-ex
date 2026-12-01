defmodule TakehomePayTest do
  use ExUnit.Case, async: true
  doctest TakehomePay

  describe "true_hourly/4" do
    test "divides net pay by all hours including unpaid ones" do
      assert TakehomePay.true_hourly(600, 12, 8.0, unpaid_hours: 2) == 58.8
    end

    test "slim margin when costs eat the pay" do
      assert TakehomePay.true_hourly(40, 25, 9.5) == 1.58
    end

    test "zero hours returns 0.0" do
      assert TakehomePay.true_hourly(600, 12, 0) == 0.0
    end
  end

  describe "calendar/1" do
    test "cycles accounts across 12 months" do
      cal = TakehomePay.calendar([%{name: "A", months: 6}, %{name: "B", months: 6}])
      assert length(cal) == 12
      assert Enum.at(cal, 0) == {1, "A"}
      assert Enum.at(cal, 5) == {6, "A"}
      assert Enum.at(cal, 6) == {7, "B"}
      assert Enum.at(cal, 11) == {12, "B"}
    end

    test "single short offer repeats monthly" do
      cal = TakehomePay.calendar([%{name: "Solo", months: 2}])
      assert Enum.all?(cal, fn {_m, name} -> name == "Solo" end)
    end
  end

  describe "deactivation_cost/3" do
    test "days use an 8 hour day" do
      assert TakehomePay.deactivation_cost(28.0, 14, :days) == 3136.0
    end

    test "weeks use a 40 hour week" do
      assert TakehomePay.deactivation_cost(28.0, 6, :weeks) == 6720.0
    end

    test "months use a 174 hour month" do
      assert TakehomePay.deactivation_cost(28.0, 1, :months) == 4872.0
    end

    test "bad unit raises" do
      assert_raise ArgumentError, fn -> TakehomePay.deactivation_cost(28.0, 1, :fortnights) end
    end
  end
end
