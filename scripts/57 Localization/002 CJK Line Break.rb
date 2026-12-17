# PSDK only breaks lines on spaces: a Chinese sentence (no spaces) would run out of the box.
# Korean has spaces: its lines still break between words, but go through the same code so that each
# line is measured as a whole (Localization.wrapped_text?).
# When a text contains CJK characters, a line may also break between two of them
# (punctuation such as ，。！？」 never starts a line). Texts without CJK characters keep the PSDK code.

module PFM
  module Message
    class Instructions
      # Message boxes (and battle messages)
      module CJKLineBreak
        private

        # Same as PSDK, with the pieces of Localization.line_break_pieces instead of the words.
        # The buffer is measured as a whole: text_width of a piece alone is its ink box, not its advance.
        # A Chinese character is 12 px either way, but full-width punctuation measures 5-6 px alone for
        # 12 px in a line (，。？), so adding up the pieces made long lines go out of the box.
        # @param text [String]
        def parse_text_that_break_in_several_lines(text)
          return super unless Localization.wrapped_text?(text)

          sub_texts = Localization.line_break_pieces(text).reverse
          buffer = ''.dup
          line_start = @total_width # width of what precedes this text on the line (other instructions)
          while (sub_text = sub_texts.pop)
            if line_start + width_of(buffer + sub_text) > @width && (!buffer.empty? || line_start > 0)
              @current_line << Instructions::Text.new(buffer.dup, width_of(buffer)) unless buffer.empty?
              buffer.clear
              push_line
              line_start = 0
              next if sub_text == ' ' # Don't push space when at end of line
            end
            buffer << sub_text
            @total_width = line_start + width_of(buffer)
          end
          @current_line << Instructions::Text.new(buffer, width_of(buffer)) unless buffer.empty?
        end
      end
      prepend CJKLineBreak
    end
  end
end

module LiteRGSS
  class Text
    # Descriptions shown with multiline_text= (Pokédex, items, quests, summary memo…)
    module CJKMultilineText
      # @param value [String]
      def multiline_text=(value)
        return super unless Localization.wrapped_text?(value)

        max_width = width
        wrapped = Localization.utf8(value).split("\n", -1).map do |paragraph|
          lines = []
          line = +''
          # The whole line is measured (see CJKLineBreak: a glyph alone is narrower than its advance)
          Localization.line_break_pieces(paragraph).each do |piece|
            if !line.empty? && text_width(line + piece) > max_width
              lines << line.rstrip
              line = +''
              next if piece == ' '
            end
            line << piece
          end
          lines << line
          lines.join("\n")
        end.join("\n")
        self.text = ' ' if wrapped == text # force the refresh, like PSDK
        self.text = wrapped
      end
    end
    prepend CJKMultilineText
  end
end
