# A truncated or corrupted archive of graphics/ (interrupted reinstall or repair, full disk,
# antivirus...) makes Yuki::VD raise a raw EOFError from Graphics.start, before any scene exists.
# Yuki::EXC.run only shows its error window `if $scene`, so the game window closes right after
# opening, without a word, and only the launcher can fix that file.
#
# Fix: name the damaged file in the error and tell the player how to repair the game. The error
# still goes through Yuki::EXC.run: it is written in Error.log and reported like any other crash.
module Yuki
  class VD
    # A Virtual Directory file exists but can't be read
    class DamagedFile < StandardError; end

    # Turns the errors raised while reading the header of a Virtual Directory into DamagedFile
    module DamagedFileDetection
      private

      # Initialize the Yuki::VD in read mode
      def initialize_read
        super
      rescue EOFError, ArgumentError, TypeError, NoMethodError => e
        raise DamagedFile, "#{filename} is damaged (#{e.class}: #{e.message})"
      end
    end
    prepend DamagedFileDetection
  end

  # Window telling the player the game files have to be repaired
  class DamagedInstallWindow < ErrorWindow
    # @param error_text [String] message of the error
    def run(error_text)
      show_window_and_wait(["#{TEXT}\n\n#{error_text}", ''], [])
    end

    TEXT = <<~TEXT.strip
      Some game files are damaged, the game can't start.
      Open the launcher, go to Settings and click "Repair the game" (your saves are safe).
      Without the launcher, install the game again.

      Des fichiers du jeu sont endommagés, le jeu ne peut pas démarrer.
      Ouvrez le launcher, allez dans les Paramètres et cliquez sur « Réparer le jeu » (vos sauvegardes ne risquent rien).
      Sans le launcher, réinstallez le jeu.
    TEXT

    private

    # Function that append the text to show with a message
    # @param input [String]
    # @return [String]
    def append_message(input)
      return input
    end
  end

  module EXC
    # Shows the repair instructions when a damaged file stops the game before any scene exists
    module DamagedInstallReport
      # @param e [Exception]
      # @param io [#<<, nil]
      def run(e, io = nil)
        super
        DamagedInstallWindow.new.run(e.message) if e.is_a?(VD::DamagedFile) && !$scene
      end
    end
    singleton_class.prepend DamagedInstallReport
  end
end
