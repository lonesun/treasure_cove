# frozen_string_literal: true

require "glimmer-dsl-libui"
Glimmer::Config.logger.level = Logger::FATAL

# Main window class for the Treasurer Kit application.
# Provides the user interface for interacting with the Treasurer Kit application.
module AppKit
  # Represents the main window of the Treasurer Kit application.
  #
  # ---
  # @return [void]
  class Window
    include Glimmer

    CONF_WINDOW_BOUNDS = { width: 1280, height: 720 }.freeze
    CONF_RESIZEABLE = false.freeze

    # Blue-mauve cove palette for custom area rendering.
    #
    # ---
    # Native libui controls inherit the OS theme, so custom styling is drawn via `area`.
    #
    # Note to self: Ruby won't accept `0XX` notation for ten-based numbers, use plain integers instead
    COVE_THEME = {
      deep_cove:     { r:  27, g:  42, b:  74, a: 1.00 },
      twilight_blue: { r:  62, g:  78, b: 112, a: 1.00 },
      slate_mauve:   { r: 118, g:  98, b: 132, a: 1.00 },
      mist_mauve:    { r: 168, g: 146, b: 174, a: 0.35 },
      cove_water:    { r:  36, g:  56, b:  88, a: 0.65 },
      button_fill:   { r: 102, g:  86, b: 128, a: 0.95 },
      button_border: { r: 204, g: 188, b: 218, a: 0.90 },
      pearl_text:    { r: 242, g: 237, b: 246 },
      muted_text:    { r: 204, g: 196, b: 216 }
    }.freeze # broadly speaking, `freeze` is equivalent to a `const` or a `static`?

    BUTTON_DIMENSIONS = { width: 156, height: 42 }.freeze
    BUTTON_BOUNDS = { x: CONF_WINDOW_BOUNDS[:width] - (CONF_WINDOW_BOUNDS[:width] / 2) - BUTTON_DIMENSIONS[:width] / 2, y: 186, width: BUTTON_DIMENSIONS[:width], height: BUTTON_DIMENSIONS[:height] }.freeze

    # Initialises the main window?
    def initialize
      @status = "Not The Mama" # what does this status even represent?
    end

    def show
      main_window = window("Placeholder App Title", CONF_WINDOW_BOUNDS[:width], CONF_WINDOW_BOUNDS[:height]) do
        margined false
        file_picker_box
      end
      main_window.show
    end

    private

    def file_picker_box
      vertical_box do
        label("Label")
        select_file_button
      end
    end

    def select_file_button
      win2k = {
        face:        { r: 212, g: 208, b: 200 },
        highlight:   { r: 255, g: 255, b: 255 },
        light:       { r: 223, g: 223, b: 223 },
        shadow:      { r: 128, g: 128, b: 128 },
        dark_shadow: { r:  64, g:  64, b:  64 },
        text:        { r:   0, g:   0, b:   0 }
      }
      bx = 8
      by = 8
      bw = BUTTON_DIMENSIONS[:width]
      bh = BUTTON_DIMENSIONS[:height]
      pressed = false
      hit = ->(mx, my) { mx.between?(bx, bx + bw) && my.between?(by, by + bh) }

      button_area = area do
        on_draw do
          rectangle(bx, by, bw, bh) { fill(**win2k[:face]) }

          if pressed
            rectangle(bx, by, bw, 1) { fill(**win2k[:dark_shadow]) }
            rectangle(bx, by, 1, bh) { fill(**win2k[:dark_shadow]) }
            rectangle(bx + 1, by + 1, bw - 2, 1) { fill(**win2k[:shadow]) }
            rectangle(bx + 1, by + 1, 1, bh - 2) { fill(**win2k[:shadow]) }
            rectangle(bx, by + bh - 1, bw, 1) { fill(**win2k[:highlight]) }
            rectangle(bx + bw - 1, by, 1, bh) { fill(**win2k[:highlight]) }
            rectangle(bx + 1, by + bh - 2, bw - 2, 1) { fill(**win2k[:light]) }
            rectangle(bx + bw - 2, by + 1, 1, bh - 2) { fill(**win2k[:light]) }
          else
            rectangle(bx, by, bw - 1, 1) { fill(**win2k[:highlight]) }
            rectangle(bx, by, 1, bh - 1) { fill(**win2k[:highlight]) }
            rectangle(bx + 1, by + 1, bw - 3, 1) { fill(**win2k[:light]) }
            rectangle(bx + 1, by + 1, 1, bh - 3) { fill(**win2k[:light]) }
            rectangle(bx, by + bh - 1, bw, 1) { fill(**win2k[:dark_shadow]) }
            rectangle(bx + bw - 1, by, 1, bh) { fill(**win2k[:dark_shadow]) }
            rectangle(bx + 1, by + bh - 2, bw - 2, 1) { fill(**win2k[:shadow]) }
            rectangle(bx + bw - 2, by + 1, 1, bh - 2) { fill(**win2k[:shadow]) }
          end

          offset = pressed ? 1 : 0
          text(bx + offset, by + ((bh - 16) / 2) + offset, bw) do
            default_font family: "Tahoma", size: 11
            align :center
            string("Select File") { color(**win2k[:text]) }
          end
        end

        on_mouse_down do |event|
          next unless event[:down] == 1 && hit.call(event[:x], event[:y])

          pressed = true
          button_area.queue_redraw_all
        end

        on_mouse_up do |event|
          next unless pressed && event[:up] == 1

          pressed = false
          button_area.queue_redraw_all
          handle_file_selection if hit.call(event[:x], event[:y])
        end

        on_mouse_crossed do |left|
          next unless left && pressed

          pressed = false
          button_area.queue_redraw_all
        end
      end
    end

    def handle_file_selection
      selected_path = open_file
      return if selected_path.nil? || selected_path.empty?

      msg_box("Selected", selected_path)
    end

  # ------------------------------------------------------------
  #
  #           ▄▄▄▄▄ ▄▄ ▄▄  ▄▄ 
  #           ██▄▄  ██ ███▄██ 
  #           ██    ██ ██ ▀██  _) _) _)
  #
  # ends Window class ------------------------------------------
  end
end
