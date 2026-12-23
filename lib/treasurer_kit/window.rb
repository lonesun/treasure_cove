# frozen_string_literal: true

require "glimmer-dsl-libui"

# Main window class for the Treasurer Kit application.
# Provides the user interface for interacting with the Treasurer Kit application.
module AppKit
  # Represents the main window of the Treasurer Kit application.
  #
  # ---
  # @return [void]
  class Window
    include Glimmer

    # Initialises the main window.
    def initialize
      @status = "Ready"
    end

    def show
      window("Placeholder App Title", 480, 300) {
        margined true

        vertical_box {
          label("Label")

          button("Select File") {
            on_clicked {
              path = open_file
              msg_box("Selected", path) if path
            }
          }
        }
      }.show
    end
  end
end
