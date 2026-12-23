# frozen_string_literal: true

require "json"

module AppKit
  # Agnostic 7-bar (or N-bar) frequency graph model.
  #
  # ---
  # Keeps all layout/rendering concerns out of Ruby: produces normalized bar
  # ratios (`0.0..1.0`), plain hashes, and JSON ready for `druid_tool` (or
  # terminal ASCII previewing) to consume.
  class BarGraph
    FOOD_GROUPS = [
      "Vegetables",
      "Fruits",
      "Grains",
      "Protein",
      "Dairy",
      "Fats & Oils",
      "Sweets"
    ].freeze

    Bar = Data.define(:label, :value, :ratio)

    attr_reader :title, :x_axis, :y_axis, :data

    def self.weekly_nutrition(counts = {}, title = "Weekly Nutrition")
      seeded = FOOD_GROUPS.to_h { |group| [group, 0] }
      counts.each { |group, n| seeded[group.to_s] = [n.to_i, 0].max if seeded.key?(group.to_s) }
      new(seeded, title: title, x_axis: "Food Group", y_axis: "Servings / Week")
    end

    def initialize(data = {}, title: "Bar Graph", x_axis: "Category", y_axis: "Count")
      @title  = title
      @x_axis = x_axis
      @y_axis = y_axis
      @data   = data.transform_keys(&:to_s).transform_values { |v| [v.to_i, 0].max }
    end

    def [](label)       = @data.fetch(label.to_s, 0)
    def []=(label, val) ; @data[label.to_s] = [val.to_i, 0].max end
    def total           = @data.values.sum
    def max_value       = @data.values.max || 0

    def record(label, times = 1)
      key = label.to_s
      @data[key] = [(@data[key] || 0) + times.to_i, 0].max
      self
    end

    # Normalised bars (`ratio` in `0.0..1.0`) so any renderer can scale to pixels.
    def bars
      peak = max_value
      @data.map { |label, value| Bar.new(label: label, value: value, ratio: peak.zero? ? 0.0 : value.to_f / peak) }
    end

    def to_h
      {
        title: @title, x_axis: @x_axis, y_axis: @y_axis,
        max_value: max_value, total: total,
        bars: bars.map(&:to_h)
      }
    end

    def to_json(*args) = JSON.pretty_generate(to_h, *args)

    def to_ascii(bar_width: 24)
      pad = @data.keys.map(&:length).max || 0
      lines = ["#{@title} (#{@y_axis} by #{@x_axis})", "-" * (pad + bar_width + 10)]
      bars.each do |b|
        filled = (b.ratio * bar_width).round
        lines << format("%-#{pad}s | %-#{bar_width}s %d", b.label, "█" * filled, b.value)
      end
      lines.join("\n")
    end
  end
end
