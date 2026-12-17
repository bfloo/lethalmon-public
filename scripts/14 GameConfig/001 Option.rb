module GamePlay
  class GameConfig < BaseCleanUpdate::FrameBalanced
    # CSV text file ID for i18n (Data/Text/Dialogs/49.csv)
    TEXT_FILE_ID = 49
    # Order of options in the UI
    OPTION_ORDER = %i[difficulty lives auto_save starter_type]
    # Maximum number of buttons visible at once
    MAX_BUTTON_SHOWN = 4

    # Duck-type helper compatible with UI::Options::Button
    # Unlike GamePlay::Options::Helper, values are stored locally instead of in $options
    class Option
      # Option type (:choice)
      # @return [Symbol]
      attr_reader :type
      # Option values
      # @return [Array]
      attr_reader :values
      # Option value texts
      # @return [Array<String>]
      attr_reader :values_text
      # Option name
      # @return [String]
      attr_reader :name

      # Create a new Option
      # @param type [Symbol] type of option (:choice)
      # @param values [Array] possible values
      # @param values_text [Array<String>] display texts for each value
      # @param name [String] option name
      # @param description [String, Hash] single description or { value => description } map
      # @param default [Object] default value
      def initialize(type:, values:, values_text:, name:, description:, default:)
        @type = type
        @values = values
        @values_text = values_text
        @name = name
        @descriptions = description
        @current_value = default
      end

      # Return the description for the current value
      # @return [String]
      def description
        return @descriptions unless @descriptions.is_a?(Hash)

        return @descriptions[@current_value] || ''
      end

      # Retrieve the current value
      # @return [Object]
      def current_value
        return @current_value
      end

      # Retrieve the next value (wraps around)
      # @return [Object]
      def next_value
        value_index = @values.index(@current_value)
        new_value = @values[(value_index || 0) + 1]
        new_value = @values.first if new_value.nil?
        return new_value
      end

      # Retrieve the previous value (wraps around)
      # @return [Object]
      def prev_value
        value_index = @values.index(@current_value)
        return @values.last if value_index == 0

        new_value = @values[(value_index || 0) - 1]
        new_value = @values.first if new_value.nil?
        return new_value
      end

      # Update the current value
      # @param value [Object]
      def update_value(value)
        @current_value = value
      end
    end
  end
end
