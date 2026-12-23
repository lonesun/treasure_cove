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
      button("Select File") do
        on_clicked { handle_file_selection }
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
